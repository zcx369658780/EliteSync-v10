#!/usr/bin/env python3
"""Prepare, verify and explicitly operate a V2 Android release."""

import argparse
import base64
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import re
import shlex
import shutil
import subprocess
import tarfile
import tempfile
from urllib.parse import urlsplit
from urllib.request import HTTPRedirectHandler, ProxyHandler, build_opener
import zipfile


ROOT = Path(__file__).resolve().parents[2]
OPERATIONS = ("plan", "build", "verify", "upload", "stage", "activate", "rollback", "cleanup")
REMOTE_ACTIONS = OPERATIONS[3:]
VERSION = re.compile(r"[0-9]+\.[0-9]+\.[0-9]+[a-z]*\Z")
HOST = re.compile(r"(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}\Z")
DIGEST = re.compile(r"[0-9a-fA-F]{64}\Z")
STATIC_APK_NAME = re.compile(r'elitesync-[A-Za-z0-9._-]+\.apk\Z')
APK_NAME = re.compile(r"elitesync-[0-9.]+[a-z]*-[1-9][0-9]*-[a-f0-9]{64}\.apk\Z")
REMOTE_PATH = re.compile(r"/(?:[A-Za-z0-9_.-]+/)*[A-Za-z0-9_.-]+\Z")


def need(condition, message):
    if not condition:
        raise ValueError(message)


def private_path(path, *, file):
    result = Path(path).resolve(strict=True)
    need(result.is_file() if file else result.is_dir(), "Expected a private file or directory.")
    need(not result.is_relative_to(ROOT) and not any(
        (parent / ".git").exists() for parent in [result, *result.parents]
    ), "Keys, owner configuration and output directories must be outside Git repositories.")
    return result


def get_env(name):
    value = os.environ.get(name)
    need(value, f"Missing private environment input {name}.")
    return value


def cmd(argv, *, cwd=None, env=None, payload=None):
    result = subprocess.run(
        [str(item) for item in argv], cwd=cwd, env=env, stdin=payload,
        stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=False,
    )
    need(result.returncode == 0, f"{Path(str(argv[0])).name} failed with exit code {result.returncode}.")
    return result.stdout


def require_program(name):
    executable = shutil.which(name)
    need(executable, f"Required local tool unavailable: {name}.")
    return executable


def origin(value, scheme):
    parsed = urlsplit(value)
    name = parsed.hostname or ""
    need(len(name) <= 253 and HOST.fullmatch(name)
         and not name.endswith((".localhost", ".local", ".internal"))
         and value == f"{scheme}://{name}/", f"{scheme.upper()} requires a canonical DNS origin.")
    return name


def checked_config(path):
    need(path, "Provide an Owner-confirmed configuration outside Git with --config.")
    config = json.loads(private_path(path, file=True).read_text(encoding="utf-8-sig"))
    need(isinstance(config, dict), "Release configuration must be an object.")
    for key in ("approvalReference", "endpointEvidence", "sourceCommit", "versionName", "versionCode",
                "minSupportedVersionName", "changelog", "channel", "forceUpdate",
                "apiOrigin", "wsOrigin", "signerSha256", "downloadOrigin"):
        need(key in config, f"Missing approved field {key}.")
    need(isinstance(config["approvalReference"], str) and config["approvalReference"].strip(),
         "Approved release parameter reference is missing.")
    need(isinstance(config["endpointEvidence"], dict), "Missing endpoint verification record.")
    attested = config["endpointEvidence"]
    need(attested.get("status") == "VERIFIED" and attested.get("reference")
         and attested.get("apiOrigin") == config["apiOrigin"] and attested.get("wsOrigin") == config["wsOrigin"],
         "Need the approved current DNS, TLS and WSS evidence for these exact origins.")
    need(origin(config["apiOrigin"], "https") == origin(config["wsOrigin"], "wss"),
         "The WSS bearer must stay on the approved API host.")
    origin(config["downloadOrigin"], "https")
    need(re.fullmatch(r"[0-9a-f]{40}", config["sourceCommit"]), "An exact approved source commit is required.")
    for key in ("versionName", "minSupportedVersionName"):
        need(VERSION.fullmatch(config[key]) and len(config[key]) <= 32, f"Invalid {key}.")
    def order(value):
        fields = re.fullmatch(r"(\d+)\.(\d+)\.(\d+)([a-z]*)", value).groups()
        return tuple(map(int, fields[:3])) + (len(fields[3]), fields[3])
    need(order(config["minSupportedVersionName"]) <= order(config["versionName"]), "Minimum version exceeds target.")
    need(type(config["versionCode"]) is int and 0 < config["versionCode"] <= 2147483647, "Invalid Android versionCode.")
    need(re.fullmatch(r"[a-z][a-z0-9-]{0,31}", config["channel"]) and config["channel"] != "development",
         "Use a formal release channel.")
    need(type(config["forceUpdate"]) is bool, "ForceUpdate needs an explicit boolean.")
    need(isinstance(config["changelog"], str) and 0 < len(config["changelog"].strip()) <= 20000,
         "An approved changelog is required.")
    need(DIGEST.fullmatch(config["signerSha256"]), "Invalid expected signing certificate fingerprint.")
    return config


def sdk_root(value):
    path = value or os.environ.get("ANDROID_HOME") or os.environ.get("ANDROID_SDK_ROOT")
    if path is None and os.environ.get("LOCALAPPDATA"):
        path = Path(os.environ["LOCALAPPDATA"]) / "Android" / "Sdk"
    need(path and Path(path).is_dir(), "Provide --sdk-root or configure the Android SDK.")
    return Path(path).resolve()


def apk_name(config, digest):
    return f"elitesync-{config['versionName']}-{config['versionCode']}-{digest}.apk"


def verify(apk, config, sdk, *, require_approved_hash=False):
    need(apk and apk.is_file(), "Provide a candidate APK with --apk.")
    digest = sha256_file(apk)
    approved = config.get("apkSha256")
    need(not require_approved_hash or approved, "Owner must confirm the resulting APK SHA-256.")
    need(approved is None or DIGEST.fullmatch(approved) and digest == approved.lower(), "APK SHA-256 mismatch.")
    version = config.get("androidBuildTools", "36.1.0")
    need(re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", version), "Android build tools must be version-pinned.")
    tools = sdk / "build-tools" / version
    aapt = tools / ("aapt2.exe" if os.name == "nt" else "aapt2")
    badging = cmd([aapt, "dump", "badging", apk]).decode("utf-8", "replace")
    package = re.search(r"^package: name='([^']+)' versionCode='([^']+)' versionName='([^']+)'", badging, re.M)
    need(package and package.groups() == ("com.elitesync", str(config["versionCode"]), config["versionName"]),
         "APK package or version does not match the approved release.")
    need("application-debuggable" not in badging, "Debuggable APK rejected.")
    min_sdk = re.search(r"^(?:minSdkVersion|sdkVersion):'(\d+)'", badging, re.M)
    target_sdk = re.search(r"^targetSdkVersion:'(\d+)'", badging, re.M)
    abi = re.search(r"^native-code: (.+)$", badging, re.M)
    need(min_sdk and target_sdk and abi and (min_sdk[1], target_sdk[1]) == ("26", "35")
         and re.findall(r"'([^']+)'", abi[1]) == ["arm64-v8a"], "Unexpected minSdk, targetSdk or ABI.")
    signed = cmd([require_program("java"), "-jar", tools / "lib" / "apksigner.jar",
                  "verify", "--verbose", "--print-certs", apk]).decode("utf-8", "replace")
    signers = re.findall(r"certificate SHA-256 digest:\s*([a-f0-9]{64})", signed, re.I)
    need(len(signers) == 1 and signers[0].lower() == config["signerSha256"].lower()
         and "CN=Android Debug" not in signed and re.search(r"Verified using v[23] scheme.*: true", signed),
         "A single approved non-debug signer and APK signing scheme v2+ are required.")
    network = cmd([aapt, "dump", "xmltree", apk, "--file", "res/xml/network_security_config.xml"])
    need(re.search(rb"cleartextTrafficPermitted[^\r\n]*(?:=false|\b0x0\b)", network)
         and not re.search(rb"cleartextTrafficPermitted[^\r\n]*(?:=true|\b0xffffffff\b)", network)
         and b"debug-overrides" not in network and b"certificates" not in network,
         "Android network policy must disable cleartext and use system trust.")
    banned = re.compile(rb"(?:127\.0\.0\.1|10\.0\.2\.2|localhost:(?:80[0-9]{2}|1844[0-9])|"
                        rb"\bws://|ELITESYNC_(?:V2_FUNCTION|V2_REMOTE_STAGING|V2_STAGING_LOGIN|"
                        rb"V10[0-9]+_LOCAL|SYNTHETIC_DEMO|C2_LOCAL)_BUILD=true|"
                        rb"\bTEST_ONLY\b.{0,30}\bfixture[-_]token\b)", re.I)
    with zipfile.ZipFile(apk) as archive:
        entries = archive.namelist()
        code = [name for name in entries if re.fullmatch(r"classes\d*\.dex", name)]
        aot = [name for name in entries if name.endswith("/libapp.so")]
        need(code and aot == ["lib/arm64-v8a/libapp.so"], "Missing Android host or Flutter release AOT.")
        need(not any(re.search(r"(?i)(qa[-_]?cert|function[-_]?cert|debug\.keystore|libapp\.so\.sym)", name)
                     for name in entries), "Fixture certificate or debug artifact is packaged.")
        # Independent checks on the Android host DEX and each Flutter entry point.
        for files in (code, aot):
            binaries = [archive.read(name) for name in files]
            for endpoint in (config["apiOrigin"], config["wsOrigin"]):
                need(any(endpoint.encode() in value for value in binaries), "Approved API/WSS origin not found in host/AOT.")
            need(not any(banned.search(value) for value in binaries), "Local endpoint or test build marker in host/AOT.")
    return {
        "filename": apk.name, "sizeBytes": apk.stat().st_size, "sha256": digest,
        "applicationId": "com.elitesync", "versionName": config["versionName"],
        "versionCode": config["versionCode"], "minSdk": 26, "targetSdk": 35, "abi": ["arm64-v8a"],
        "debuggable": False, "certificateSha256": signers[0].lower(),
        "apiOrigin": config["apiOrigin"], "wsOrigin": config["wsOrigin"], "channel": config["channel"],
    }


def sha256_file(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def build(config, output, sdk):
    git = require_program("git")
    need(cmd([git, "--no-optional-locks", "status", "--porcelain"], cwd=ROOT).strip() == b"",
         "Build requires a clean source worktree.")
    head = cmd([git, "rev-parse", "HEAD"], cwd=ROOT).decode().strip()
    need(head == config["sourceCommit"], "Current HEAD is not the approved source.")
    need(output, "Provide an existing private --output-dir.")
    directory = private_path(output, file=False)
    env = os.environ.copy()
    env.update(
        ELITESYNC_RELEASE_API_ORIGIN=config["apiOrigin"], ELITESYNC_RELEASE_WS_ORIGIN=config["wsOrigin"],
        ELITESYNC_RELEASE_VERSION_NAME=config["versionName"], ELITESYNC_RELEASE_VERSION_CODE=str(config["versionCode"]),
        ELITESYNC_RELEASE_SIGNER_SHA256=config["signerSha256"], ELITESYNC_RELEASE_CHANNEL=config["channel"],
        ANDROID_HOME=str(sdk), ANDROID_SDK_ROOT=str(sdk),
    )
    env["ELITESYNC_RELEASE_APPROVAL_REFERENCE"] = config["approvalReference"]
    env["ELITESYNC_RELEASE_ENDPOINT_EVIDENCE_REFERENCE"] = config["endpointEvidence"]["reference"]
    env["ELITESYNC_RELEASE_KEYSTORE"] = str(private_path(get_env("ELITESYNC_RELEASE_KEYSTORE"), file=True))
    need(Path(env["ELITESYNC_RELEASE_KEYSTORE"]).name.lower() != "debug.keystore", "Debug keystore rejected.")
    for key in ("ELITESYNC_RELEASE_STORE_PASSWORD", "ELITESYNC_RELEASE_KEY_PASSWORD", "ELITESYNC_RELEASE_KEY_ALIAS"):
        get_env(key)
    flutter = require_program("flutter")
    env["FLUTTER_HOME"] = str(Path(flutter).resolve().parent.parent)
    with tempfile.TemporaryDirectory(prefix="elitesync-release-", dir=directory) as temporary:
        scratch = Path(temporary)
        archive = scratch / "source.tar"
        cmd([git, "archive", "--format=tar", "-o", archive, head], cwd=ROOT)
        source = scratch / "source"
        source.mkdir()
        with tarfile.open(archive) as bundle:
            bundle.extractall(source, filter="data")
        apps = source / "apps"
        cmd([flutter, "pub", "get", "--offline"], cwd=apps / "flutter_elitesync_module", env=env)
        wrapper = apps / "android" / ("gradlew.bat" if os.name == "nt" else "gradlew")
        cmd([wrapper, "--no-daemon", "--offline", "-PelitesyncV2ProductionRelease=true", ":app:assembleRelease"],
            cwd=apps / "android", env=env)
        apk = apps / "android/app/build/outputs/apk/release/app-release.apk"
        receipt = verify(apk, config, sdk)
        destination = directory / apk_name(config, receipt["sha256"])
        # Scratch and final APK share a filesystem. Publishing the local file
        # by hard link cannot leave a partially copied APK or overwrite one.
        os.link(apk, destination)
        receipt["filename"] = destination.name
        receipt["sourceCommit"] = head
        receipt["sourceTree"] = cmd([git, "rev-parse", "HEAD^{tree}"], cwd=ROOT).decode().strip()
        return receipt


def verified_remote_path(value):
    need(REMOTE_PATH.fullmatch(value) and not {".", ".."}.intersection(PurePosixPath(value).parts),
         "Remote paths must be canonical absolute paths.")
    return value


class Remote:
    def __init__(self, config):
        settings = config["remote"]
        need(settings.get("sshEvidenceReference"), "Independently verify the SSH server key before use.")
        host = settings["sshHost"]
        user = settings["sshUser"]
        need(re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9.-]{0,252}", host), "Invalid SSH server address.")
        need(re.fullmatch(r"[a-z_][a-z0-9_-]{0,30}", user) and user != "root", "Use a named non-root deploy account.")
        known = private_path(settings["knownHostsFile"], file=True)
        identity = private_path(get_env("ELITESYNC_RELEASE_SSH_IDENTITY"), file=True)
        records = cmd([require_program("ssh-keygen"), "-F", host, "-f", known]).decode().splitlines()
        keys = [line.split() for line in records if line and not line.startswith("#")]
        need(len(keys) == 1 and len(keys[0]) == 3 and keys[0][0] == host, "Use one independently verified key for the exact host.")
        kind = keys[0][1]
        need(kind in ("ssh-ed25519", "ecdsa-sha2-nistp256", "ssh-rsa"), "Unsupported pinned SSH host key type.")
        digest = hashlib.sha256(base64.b64decode(keys[0][2], validate=True)).digest()
        pinned = "SHA256:" + base64.b64encode(digest).decode().rstrip("=")
        need(pinned == settings["sshHostKeySha256"], "Known_hosts does not match the approved fingerprint.")
        algorithm = "rsa-sha2-512,rsa-sha2-256" if kind == "ssh-rsa" else kind
        self.args = [require_program("ssh"), "-F", "none", "-o", "StrictHostKeyChecking=yes",
                     "-o", f'UserKnownHostsFile="{known.as_posix()}"', "-o", "GlobalKnownHostsFile=none",
                     "-o", "UpdateHostKeys=no", "-o", f"HostKeyAlgorithms={algorithm}", "-o", "BatchMode=yes",
                     "-o", "IdentitiesOnly=yes", "-o", "ClearAllForwardings=yes", "-o", "ConnectTimeout=15",
                     "-o", "ServerAliveInterval=15", "-o", "ServerAliveCountMax=3", "-i",
                     identity, f"{user}@{host}"]
        self.downloads = PurePosixPath(verified_remote_path(settings["downloadDirectory"]))
        self.artisan = verified_remote_path(settings["artisanPath"])
        self.lock = verified_remote_path(settings["lockPath"])
        need(not PurePosixPath(self.lock).is_relative_to(self.downloads), "Release lock must be outside served files.")
        self.channel = config["channel"]

    def invoke(self, program, args, *, payload=None, locked=False):
        invocation = [program, *args]
        if locked:
            invocation = ["flock", "-x", self.lock, *invocation]
        return cmd([*self.args, shlex.join(invocation)], payload=payload)

    def backend(self, action, args=()):
        result = self.invoke("php", [self.artisan, "app:release:upsert", f"--action={action}",
                                    "--platform=android", f"--channel={self.channel}", *args],
                             locked=action != "plan")
        return json.loads(result)

    def hash(self, name):
        need(STATIC_APK_NAME.fullmatch(name), "Only named APK files under the download directory are supported.")
        path = str(self.downloads / name)
        output = self.invoke("sh", ["-c", 'set -eu; dir=$(dirname -- "$1"); test "$(realpath -e -- "$dir")" = "$dir"; test ! -L "$1"; sha256sum -- "$1"', "hash", path])
        return output.decode().split()[0].lower()

    def upload(self, apk, name, digest):
        script = """
set -eu
umask 077
dir=$1
name=$2
digest=$3
test "$(realpath -e -- "$dir")" = "$dir"
dest=$dir/$name
if test -L "$dest"; then exit 3; fi
if test -f "$dest"; then
    cat >/dev/null
    printf '%s  %s\n' "$digest" "$dest" | sha256sum -c --status
    exit
fi
tmp=$(mktemp "$dir/.release-upload.XXXXXXXX")
trap 'rm -f -- "$tmp"' EXIT
cat > "$tmp"
printf '%s  %s\n' "$digest" "$tmp" | sha256sum -c --status
chmod 0644 "$tmp"
ln -- "$tmp" "$dest"
"""
        with apk.open("rb") as stream:
            self.invoke("sh", ["-c", script, "upload", str(self.downloads), name, digest],
                        payload=stream, locked=True)


class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


def verify_download(url, digest):
    opener = build_opener(NoRedirect(), ProxyHandler({}))
    with opener.open(url, timeout=45) as response:
        need(response.status == 200, "Expected a direct HTTPS 200 for the immutable artifact.")
        checksum = hashlib.file_digest(response, "sha256").hexdigest()
    need(checksum == digest, "Public HTTPS artifact SHA-256 differs from the approved APK.")


def require_active(plan, config):
    active = (plan.get("active") or {}).get("version_code", 0)
    need(type(config.get("expectedRevision")) is int and config["expectedRevision"] == plan["revision"],
         "Release metadata revision changed. Obtain and approve a fresh plan.")
    need(type(config.get("expectedActiveCode")) is int and config["expectedActiveCode"] == active,
         "Active release changed. Obtain and approve a fresh plan.")


def artifact_url(config, name):
    url = config["downloadOrigin"] + "downloads/" + name
    need(config.get("downloadUrl") == url, "The approved download URL must match the immutable artifact path.")
    return url


def run_remote(args, config, sdk):
    action = args.operation
    need(args.confirm == f"{action}:android:{config['channel']}:{config['versionCode']}",
         "This remote phase requires its own explicit --confirm value.")
    if action == "cleanup":
        # Cleanup is deliberately a separate, separately approved implementation
        # against unreferenced files and a verified remaining rollback.
        return cleanup(args, config)
    receipt = verify(args.apk, config, sdk, require_approved_hash=True)
    digest = receipt["sha256"]
    name = apk_name(config, digest)
    if action == "rollback":
        url = config.get("downloadUrl", "")
        name = PurePosixPath(urlsplit(url).path).name
        need(STATIC_APK_NAME.fullmatch(name) and url == config["downloadOrigin"] + "downloads/" + name,
             "The approved previous APK must be an exact static HTTPS artifact.")
    else:
        url = artifact_url(config, name)
    remote = Remote(config)
    if action == "upload":
        remote.upload(args.apk, name, digest)
    need(remote.hash(name) == digest, "Remote APK SHA-256 mismatch.")
    verify_download(url, digest)
    if action == "upload":
        return {"phase": action, "downloadUrl": url, "sha256": digest}
    plan = remote.backend("plan")
    require_active(plan, config)
    reason = config.get("operationReason", "").strip()
    need(bool(reason) and len(reason) <= 500, "Provide an audit reason and operator reference.")
    if action != "stage":
        pool = plan["staged_versions"] if action == "activate" else plan["rollback_versions"]
        match = next((row for row in pool if row["version_code"] == config["versionCode"]), None)
        approved = {"version_name": config["versionName"],
                    "min_supported_version_name": config["minSupportedVersionName"],
                    "force_update": config["forceUpdate"],
                    "changelog_sha256": hashlib.sha256(config["changelog"].encode()).hexdigest(),
                    "download_url": url, "sha256": digest}
        need(match and all((str(match.get(key, "")).lower() if key == "sha256" else match.get(key)) == value
                           for key, value in approved.items()),
             "Target release record differs from the approved metadata or verified artifact.")
    if action == "activate":
        active = plan.get("active")
        need(active, "First stable activation needs an independently established recoverable baseline.")
        old_url = active["download_url"]
        old_sha = active["sha256"].lower()
        old_name = PurePosixPath(urlsplit(old_url).path).name
        baseline = config.get("rollbackEvidence") or {}
        need(baseline.get("reference") and baseline.get("downloadUrl") == old_url
             and str(baseline.get("sha256", "")).lower() == old_sha
             and str(baseline.get("certificateSha256", "")).lower() == config["signerSha256"].lower(),
             "Require an independently verified rollback receipt bound to the active APK and signing identity.")
        need(STATIC_APK_NAME.fullmatch(old_name) and old_url == config["downloadOrigin"] + "downloads/" + old_name
             and DIGEST.fullmatch(old_sha) and remote.hash(old_name) == old_sha,
             "Current active APK is not a verified rollback artifact.")
        verify_download(old_url, old_sha)
    common = [f"--version-code={config['versionCode']}", f"--sha256={digest}",
              f"--expected-revision={config['expectedRevision']}",
              f"--expected-active-code={config['expectedActiveCode']}", f"--reason={reason}",
              f"--confirm={args.confirm}"]
    if action == "stage":
        notes = base64.b64encode(config["changelog"].encode()).decode()
        common += [f"--version-name={config['versionName']}", f"--download-url={url}",
                   f"--min-supported-version-name={config['minSupportedVersionName']}",
                   f"--force-update={int(config['forceUpdate'])}", f"--changelog-b64={notes}"]
    return remote.backend(action, common)


def cleanup(args, config):
    need(args.cleanup_name and APK_NAME.fullmatch(args.cleanup_name)
         and args.cleanup_confirm == f"delete:{args.cleanup_name}",
         "Cleanup requires a separate explicit confirmation of exactly one immutable filename.")
    remote = Remote(config)
    # Recheck metadata while holding the same deployment lock used for mutations.
    # Only unlink an orphan. Published and staged records remain recoverable.
    script = """
set -eu
artisan=$1
channel=$2
dir=$3
name=$4
revision=$5
active=$6
plan=$(php "$artisan" app:release:upsert --action=plan --platform=android --channel="$channel")
printf '%s' "$plan" | php -r '
    $p=json_decode(stream_get_contents(STDIN),true,512,JSON_THROW_ON_ERROR);
    if ($p["revision"]!==(int)$argv[1] || ($p["active"]["version_code"]??0)!==(int)$argv[2]
        || !$argv[2] || in_array(strtolower($argv[3]),array_map("strtolower",$p["referenced_filenames"]),true)) exit(4);
' "$revision" "$active" "$name"
test "$(realpath -e -- "$dir")" = "$dir"
path=$dir/$name
test ! -L "$path"
digest=${name##*-}
digest=${digest%.apk}
printf '%s  %s\n' "$digest" "$path" | sha256sum -c --status
rm -- "$path"
"""
    plan = remote.backend("plan")
    require_active(plan, config)
    need(plan.get("active") and plan.get("rollback_versions"), "Keep the active file and at least one rollback.")
    for row in [plan["active"], plan["rollback_versions"][0]]:
        url = row["download_url"]
        name = PurePosixPath(urlsplit(url).path).name
        digest = row["sha256"].lower()
        need(url == config["downloadOrigin"] + "downloads/" + name and remote.hash(name) == digest,
             "Active or retained rollback file could not be verified.")
        verify_download(url, digest)
    remote.invoke("sh", ["-c", script, "cleanup", remote.artisan, remote.channel, str(remote.downloads),
                         args.cleanup_name, str(config["expectedRevision"]), str(config["expectedActiveCode"])],
                  locked=True)
    return {"phase": "cleanup", "removedOrphan": args.cleanup_name}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("operation", nargs="?", default="plan", choices=OPERATIONS)
    parser.add_argument("--config")
    parser.add_argument("--apk", type=Path)
    parser.add_argument("--sdk-root", type=Path)
    parser.add_argument("--output-dir", type=Path)
    parser.add_argument("--confirm")
    parser.add_argument("--cleanup-name")
    parser.add_argument("--cleanup-confirm")
    args = parser.parse_args(argv)
    try:
        if args.operation == "plan":
            result = {"phase": "plan", "sideEffects": False, "separateOperations": list(OPERATIONS[1:])}
            if args.config:
                config = checked_config(args.config)
                result["proposed"] = {key: config[key] for key in
                                      ("sourceCommit", "versionName", "versionCode", "channel", "forceUpdate")}
            print(json.dumps(result))
            return 0
        if args.operation in REMOTE_ACTIONS:
            need(args.confirm is not None, "Remote activity requires explicit per-phase authorization.")
        config = checked_config(args.config)
        sdk = None if args.operation == "cleanup" else sdk_root(args.sdk_root)
        if args.operation == "build":
            result = build(config, args.output_dir, sdk)
        elif args.operation == "verify":
            result = verify(args.apk, config, sdk)
        else:
            result = run_remote(args, config, sdk)
        print(json.dumps(result, indent=2))
        return 0
    except (ValueError, OSError, KeyError, TypeError, zipfile.BadZipFile, subprocess.SubprocessError) as error:
        parser.exit(1, f"Release gate failed ({type(error).__name__}). " +
                    (str(error) + "\n" if isinstance(error, ValueError) else "Check the local inputs or verified endpoint.\n"))


if __name__ == "__main__":
    raise SystemExit(main())
