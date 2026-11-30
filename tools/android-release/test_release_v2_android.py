import contextlib
import hashlib
import importlib.util
import io
import json
from pathlib import Path
import tempfile
from types import SimpleNamespace
import unittest
from unittest.mock import Mock, patch

module = Path(__file__).with_name("release_v2_android.py")
spec = importlib.util.spec_from_file_location("v2_android_release", module)
release = importlib.util.module_from_spec(spec)
spec.loader.exec_module(release)


class ReleaseSafetyTest(unittest.TestCase):
    def test_backend_uses_fixed_wrapper_and_preserves_locking(self):
        remote = object.__new__(release.Remote)
        remote.backend_command = ("sudo", "-n", "--", "/usr/local/libexec/product-release")
        remote.channel = "stable"
        with patch.object(remote, "invoke", return_value=b'{"revision": 0}') as invoke:
            self.assertEqual(remote.backend("plan"), {"revision": 0})
            self.assertEqual(remote.backend("stage", ("--version-code=1011804",)), {"revision": 0})

        prefix = ["-n", "--", "/usr/local/libexec/product-release", "app:release:upsert"]
        self.assertEqual(invoke.call_args_list[0].args,
                         ("sudo", [*prefix, "--action=plan", "--platform=android", "--channel=stable"]))
        self.assertEqual(invoke.call_args_list[0].kwargs, {"locked": False})
        self.assertEqual(invoke.call_args_list[1].args,
                         ("sudo", [*prefix, "--action=stage", "--platform=android", "--channel=stable",
                                   "--version-code=1011804"]))
        self.assertEqual(invoke.call_args_list[1].kwargs, {"locked": True})

    def test_backend_configuration_has_one_explicit_command(self):
        self.assertEqual(release.release_backend_command({"artisanPath": "/srv/backend/artisan"}),
                         ("php", "/srv/backend/artisan"))
        self.assertEqual(release.release_backend_command({"backendWrapperPath": "/usr/local/libexec/product-release"}),
                         ("sudo", "-n", "--", "/usr/local/libexec/product-release"))
        for settings in ({}, {"artisanPath": "/srv/artisan", "backendWrapperPath": "/usr/local/libexec/release"},
                         {"backendWrapperPath": "/usr/local/../release"}):
            with self.subTest(settings=settings), self.assertRaises(ValueError):
                release.release_backend_command(settings)

    def test_optimized_network_xml_is_resolved_from_the_manifest_resource(self):
        manifest = b"A: http://schemas.android.com/apk/res/android:networkSecurityConfig(0x01010527)=@0x7f120002"
        resources = (b"    resource 0x7f120001 xml/other\n        () (file) res/a.xml type=XML\n"
                     b"    resource 0x7f120002 xml/network_security_config\n        () (file) res/8G.xml type=XML\n"
                     b"    resource 0x7f120003 xml/another\n        () (file) res/b.xml type=XML\n")
        with patch.object(release, "cmd", side_effect=[manifest, resources, b"cleartextTrafficPermitted=false"]) as command:
            release.verify_network_policy(Path("aapt2"), Path("fixture.apk"))
        self.assertEqual([call.args[0][-1] for call in command.call_args_list],
                         ["AndroidManifest.xml", Path("fixture.apk"), "res/8G.xml"])
        with patch.object(release, "cmd", side_effect=[manifest, resources, b"cleartextTrafficPermitted=true"]):
            with self.assertRaisesRegex(ValueError, "disable cleartext"):
                release.verify_network_policy(Path("aapt2"), Path("fixture.apk"))

    def test_apk_check_distinguishes_transport_guard_literals_from_actual_local_urls(self):
        scan = release.FORBIDDEN_APK_CONTENT.search
        self.assertIsNone(scan(b"\x92127.0.0.1\x16\x9010.0.2.2\x05localhost\x00"))
        for literal in (b"https://127.0.0.1:18444/", b"https://10.0.2.2/", b"https://localhost/",
                        b"wss://[::1]/", b"ws://example.com/", b"ELITESYNC_V2_FUNCTION_BUILD=true"):
            with self.subTest(literal=literal):
                self.assertIsNotNone(scan(literal))

    def test_fresh_release_build_publishes_aar_before_assembling_host(self):
        with tempfile.TemporaryDirectory() as scratch:
            apps = Path(scratch) / "apps"
            publication = apps / ("flutter_elitesync_module/build/host/outputs/repo/"
                                  "com/elitesync/flutter_elitesync_module/flutter_release/1.0")
            env = {"ELITESYNC_RELEASE_KEY_PASSWORD": "fixture", "ANDROID_HOME": "sdk"}
            with patch.object(release, "cmd") as command:
                with self.assertRaisesRegex(ValueError, "AAR and POM"):
                    release.build_release_apk(apps, "flutter", env)
                self.assertNotIn(":app:assembleRelease", [call.args[0][-1] for call in command.call_args_list])
                command.reset_mock()
                publication.mkdir(parents=True)
                for suffix in ("aar", "pom"):
                    (publication / f"flutter_release-1.0.{suffix}").touch()
                self.assertEqual(release.build_release_apk(apps, "flutter", env),
                                 apps / "android/app/build/outputs/apk/release/app-release.apk")
                pub, aar, host = command.call_args_list
                self.assertIn("--enforce-lockfile", pub.args[0])
                self.assertEqual(pub.kwargs["env"], {"ANDROID_HOME": "sdk"})
                self.assertEqual([call.args[0][-1] for call in (aar, host)],
                                 [":app:syncFlutterAar", ":app:assembleRelease"])
                self.assertIn("--offline", host.args[0])

    def test_api_policy_accepts_only_shared_public_ipv4_vectors(self):
        cases = json.loads(Path(__file__).with_name("ipv4-policy-fixtures.json").read_text(encoding="utf-8"))
        for host in cases["public"]:
            self.assertEqual(release.origin(f"https://{host}/", "https", ipv4_only=True), host)
        for host in cases["blocked"] + cases["malformed"] + ["example.invalid"]:
            with self.subTest(host=host), self.assertRaises(ValueError):
                release.origin(f"https://{host}/", "https", ipv4_only=True)

    def test_tls_evidence_needs_exact_ip_address_san_and_system_validation(self):
        uri = "https://8.8.4.4/"
        receipt = {"origin": uri, "reference": "tls-fixture", "certificateSha256": "a" * 64,
                   "systemTrustVerified": True, "ipAddressSans": ["8.8.4.4"],
                   "notBefore": "2020-01-01T00:00:00Z", "notAfter": "2100-01-01T00:00:00Z"}
        self.assertEqual(release.require_tls(receipt, uri, "https"), "a" * 64)
        for change in ({"ipAddressSans": [], "dnsSans": ["8.8.4.4"]},
                       {"ipAddressSans": ["1.1.1.1"]}, {"systemTrustVerified": False},
                       {"certificateSha256": "mismatch"}, {"origin": "https://1.1.1.1/"},
                       {"notAfter": "2021-01-01T00:00:00Z"}):
            with self.subTest(change=change), self.assertRaises(ValueError):
                release.require_tls(receipt | change, uri, "https")

    def test_default_plan_does_not_use_process_network_or_filesystem_mutation(self):
        with patch.object(release, "cmd", side_effect=AssertionError), \
             patch.object(release, "Remote", side_effect=AssertionError), \
             patch.object(release, "build", side_effect=AssertionError), \
             patch.object(release, "verify_download", side_effect=AssertionError), \
             patch.object(Path, "open", side_effect=AssertionError), \
             contextlib.redirect_stdout(io.StringIO()) as output:
            self.assertEqual(release.main([]), 0)
        self.assertIn('"sideEffects": false', output.getvalue())

    def test_remote_actions_require_confirmation_before_loading_configuration(self):
        for action in release.REMOTE_ACTIONS:
            with patch.object(release, "checked_config", side_effect=AssertionError), \
                 contextlib.redirect_stderr(io.StringIO()), self.assertRaises(SystemExit) as result:
                release.main([action])
            self.assertEqual(result.exception.code, 1)

    def test_upload_does_not_stage_or_activate_any_metadata(self):
        sha = "a" * 64
        config = {"versionName": "10.2.0", "versionCode": 1020000,
                  "channel": "stable", "downloadOrigin": "https://safe.example.invalid/",
                  "endpointEvidence": {"downloadTls": {"certificateSha256": "c" * 64}}}
        name = release.apk_name(config, sha)
        config["downloadUrl"] = config["downloadOrigin"] + "downloads/" + name
        args = SimpleNamespace(operation="upload", confirm="upload:android:stable:1020000", apk=Path("fixture.apk"))
        remote = Mock()
        remote.hash.return_value = sha
        with patch.object(release, "verify", return_value={"sha256": sha}), \
             patch.object(release, "Remote", return_value=remote), \
             patch.object(release, "verify_download") as download:
            self.assertEqual(release.run_remote(args, config, None)["sha256"], sha)
        remote.upload.assert_called_once_with(args.apk, name, sha)
        remote.backend.assert_not_called()
        download.assert_called_once_with(config["downloadUrl"], sha, "c" * 64)

    def test_failed_remote_checksum_never_reaches_metadata_stage(self):
        config = {"versionName": "10.2.0", "versionCode": 1020000,
                  "channel": "stable", "downloadOrigin": "https://safe.example.invalid/",
                  "endpointEvidence": {"downloadTls": {"certificateSha256": "c" * 64}}}
        name = release.apk_name(config, "a" * 64)
        config["downloadUrl"] = config["downloadOrigin"] + "downloads/" + name
        args = SimpleNamespace(operation="stage", confirm="stage:android:stable:1020000", apk=Path("fixture.apk"))
        remote = Mock()
        remote.hash.return_value = "b" * 64
        with patch.object(release, "verify", return_value={"sha256": "a" * 64}), \
             patch.object(release, "Remote", return_value=remote), \
             patch.object(release, "verify_download", side_effect=AssertionError):
            with self.assertRaisesRegex(ValueError, "Remote APK SHA-256 mismatch"):
                release.run_remote(args, config, None)
        remote.backend.assert_not_called()

    def test_config_checks_same_ip_and_separately_qualified_endpoints(self):
        ip = "8.8.4.4"
        api, ws, download = f"https://{ip}/", f"wss://{ip}/", "https://example.invalid/"
        evidence = {"origin": api, "reference": "api-tls", "certificateSha256": "a" * 64,
                    "systemTrustVerified": True, "androidSystemTrustVerified": True,
                    "ipAddressSans": [ip], "notBefore": "2020-01-01T00:00:00Z", "notAfter": "2100-01-01T00:00:00Z"}
        receipts = {"status": "VERIFIED", "reference": "owner-endpoints", "apiTls": evidence,
                    "wsTls": evidence | {"origin": ws, "reference": "ws-tls", "authorizedUpgradeVerified": True},
                    "downloadTls": evidence | {"origin": download, "reference": "download-tls", "dnsSanVerified": True}}
        config = {"approvalReference": "owner", "endpointEvidence": receipts, "apiOrigin": api,
                  "wsOrigin": ws, "downloadOrigin": download, "sourceCommit": "a" * 40, "versionName": "10.1.18",
                  "versionCode": 1011804, "minSupportedVersionName": "0.08.04", "changelog": "Fixture",
                  "channel": "stable", "forceUpdate": False, "signerSha256": "b" * 64}
        path = Mock()
        with patch.object(release, "private_path", return_value=path):
            path.read_text.return_value = json.dumps(config)
            self.assertEqual(release.checked_config("fixture"), config)
            for change in ({"wsOrigin": "wss://1.1.1.1/"}, {"apiOrigin": "http://8.8.4.4/"},
                           {"apiOrigin": "https://8.8.4.4:443/"}, {"apiOrigin": "https://user@8.8.4.4/"},
                           {"apiOrigin": "https://8.8.4.4/?x=1"}, {"apiOrigin": "https://8.8.4.4/#tag"},
                           {"apiOrigin": "https://8.8.4.4/api"},
                           {"endpointEvidence": receipts | {"downloadTls": evidence}},
                           {"endpointEvidence": receipts | {"wsTls": evidence | {"origin": ws}}},
                           {"versionName": "10.1.18-dev"}):
                path.read_text.return_value = json.dumps(config | change)
                with self.subTest(change=change), self.assertRaises(ValueError):
                    release.checked_config("fixture")

    def test_download_checks_peer_fingerprint_before_request(self):
        tls = Mock()
        tls.sock.getpeercert.return_value = b"fixture-leaf"
        body = b"fixture apk"
        response = Mock()
        response.status = 200
        response.__enter__ = Mock(return_value=response)
        response.__exit__ = Mock(return_value=False)
        tls.getresponse.return_value = response
        with patch.object(release, "HTTPSConnection", return_value=tls), \
             patch.object(release.hashlib, "file_digest", return_value=hashlib.sha256(body)):
            url = "https://8.8.4.4/downloads/fixture.apk"
            with self.assertRaisesRegex(ValueError, "certificate SHA-256"):
                release.verify_download(url, hashlib.sha256(body).hexdigest(), "a" * 64)
            tls.request.assert_not_called()
            release.verify_download(url, hashlib.sha256(body).hexdigest(),
                                    hashlib.sha256(b"fixture-leaf").hexdigest())
            tls.request.assert_called_once_with("GET", "/downloads/fixture.apk")

    def test_first_activation_requires_explicit_approval_and_empty_history(self):
        digest = "a" * 64
        config = {"versionName": "10.1.18", "versionCode": 1011804, "channel": "stable",
                  "downloadOrigin": "https://8.8.4.4/", "minSupportedVersionName": "0.08.04",
                  "changelog": "Fixture", "forceUpdate": False, "expectedRevision": 1,
                  "expectedActiveCode": 0, "operationReason": "Operator fixture",
                  "firstReleaseApprovalReference": "owner-first", "firstReleaseRecoveryPlanReference": "recovery-plan",
                  "endpointEvidence": {"downloadTls": {"certificateSha256": "c" * 64}}}
        config["downloadUrl"] = config["downloadOrigin"] + "downloads/" + release.apk_name(config, digest)
        args = SimpleNamespace(operation="first-activate", confirm="first-activate:android:stable:1011804",
                               apk=Path("fixture.apk"))
        staged = {"version_name": config["versionName"], "version_code": config["versionCode"],
                  "min_supported_version_name": config["minSupportedVersionName"], "force_update": False,
                  "changelog_sha256": hashlib.sha256(b"Fixture").hexdigest(),
                  "download_url": config["downloadUrl"], "sha256": digest}
        plan = {"revision": 1, "active": None, "last_published": None,
                "first_activation_recorded": False, "staged_versions": [staged]}
        remote = Mock()
        remote.hash.return_value = digest
        remote.backend.side_effect = lambda action, *args: plan if action == "plan" else {"ok": True}
        with patch.object(release, "Remote", return_value=remote) as connect, \
             patch.object(release, "verify", return_value={"sha256": digest}), \
             patch.object(release, "verify_download"):
            with self.assertRaisesRegex(ValueError, "Owner approval"):
                release.run_remote(args, config | {"firstReleaseApprovalReference": ""}, None)
            connect.assert_not_called()
            for change in ({"revision": 2}, {"last_published": staged}, {"active": staged},
                           {"first_activation_recorded": True}):
                before = plan.copy()
                plan.update(change)
                remote.backend.reset_mock()
                with self.assertRaises(ValueError):
                    release.run_remote(args, config, None)
                remote.backend.assert_called_once_with("plan")
                plan.update(before)
            activate = SimpleNamespace(operation="activate", confirm="activate:android:stable:1011804", apk=args.apk)
            with self.assertRaisesRegex(ValueError, "same-signer active baseline"):
                release.run_remote(activate, config, None)
            self.assertEqual(release.run_remote(args, config, None), {"ok": True})
            action, options = remote.backend.call_args.args
            self.assertEqual(action, "first-activate")
            self.assertIn("--expected-active-code=0", options)
            self.assertIn("--first-release-approval=owner-first", options)
            self.assertIn("--recovery-plan=recovery-plan", options)

    def test_suspension_uses_exact_active_hash_without_downloading(self):
        digest = "a" * 64
        config = {"versionCode": 1011804, "channel": "stable", "expectedRevision": 3,
                  "expectedActiveCode": 1011804, "operationReason": "Suspend fixture", "apkSha256": digest}
        args = SimpleNamespace(operation="suspend", confirm="suspend:android:stable:1011804")
        plan = {"revision": 3, "active": {"version_code": 1011804, "sha256": digest}}
        remote = Mock()
        remote.backend.side_effect = lambda action, *args: plan if action == "plan" else {"suspended": True}
        with patch.object(release, "Remote", return_value=remote), \
             patch.object(release, "verify", side_effect=AssertionError), \
             patch.object(release, "verify_download", side_effect=AssertionError):
            with self.assertRaisesRegex(ValueError, "exact active"):
                release.run_remote(args, config | {"apkSha256": "b" * 64}, None)
            self.assertEqual(release.run_remote(args, config, None), {"suspended": True})
        remote.hash.assert_not_called()

    def test_recovery_requires_audited_baseline_and_newer_version(self):
        digest, old_digest = "a" * 64, "b" * 64
        signer = "d" * 64
        old_url = "https://8.8.4.4/downloads/elitesync-10.1.18.apk"
        config = {"versionName": "10.1.19", "versionCode": 1011900, "channel": "stable",
                  "downloadOrigin": "https://8.8.4.4/", "minSupportedVersionName": "0.08.04",
                  "changelog": "Fixture", "forceUpdate": False, "expectedRevision": 4, "signerSha256": signer,
                  "expectedActiveCode": 0, "operationReason": "Restore updates fixture",
                  "rollbackEvidence": {"reference": "verified-original", "downloadUrl": old_url,
                                       "sha256": old_digest, "certificateSha256": signer},
                  "endpointEvidence": {"downloadTls": {"certificateSha256": "c" * 64}}}
        name = release.apk_name(config, digest)
        config["downloadUrl"] = config["downloadOrigin"] + "downloads/" + name
        staged = {"version_name": "10.1.19", "version_code": 1011900,
                  "min_supported_version_name": "0.08.04", "force_update": False,
                  "changelog_sha256": hashlib.sha256(b"Fixture").hexdigest(),
                  "download_url": config["downloadUrl"], "sha256": digest}
        old = {"version_code": 1011804, "download_url": old_url, "sha256": old_digest}
        plan = {"revision": 4, "active": None, "last_published": old, "suspended": old, "staged_versions": [staged]}
        args = SimpleNamespace(operation="recover", confirm="recover:android:stable:1011900", apk=Path("fixture.apk"))
        remote = Mock()
        remote.hash.side_effect = lambda name: old_digest if name == "elitesync-10.1.18.apk" else digest
        remote.backend.side_effect = lambda action, *args: plan if action == "plan" else {"recovered": True}
        with patch.object(release, "Remote", return_value=remote), \
             patch.object(release, "verify", return_value={"sha256": digest}), \
             patch.object(release, "verify_download") as download:
            for change in ({"last_published": {"version_code": 1011900}}, {"suspended": None}):
                before = plan.copy()
                plan.update(change)
                with self.assertRaisesRegex(ValueError, "audited suspension"):
                    release.run_remote(args, config, None)
                plan.update(before)
            bad_receipt = config["rollbackEvidence"] | {"certificateSha256": "e" * 64}
            with self.assertRaisesRegex(ValueError, "independently verified"):
                release.run_remote(args, config | {"rollbackEvidence": bad_receipt}, None)
            self.assertEqual(release.run_remote(args, config, None), {"recovered": True})
            download.assert_called_with(old_url, old_digest, "c" * 64)

    def test_public_tool_cannot_publish_invitation_channels(self):
        with patch.object(release, "Remote", side_effect=AssertionError), self.assertRaisesRegex(ValueError, "stable only"):
            release.run_remote(SimpleNamespace(operation="upload"), {"channel": "internal"}, None)

    def test_origins_reject_cleartext_and_noncanonical_forms(self):
        for text in ("http://safe.example.invalid/", "https://127.0.0.1/", "https://site.internal/",
                     "https://safe.example.invalid:81/", "https://safe.example.invalid/path",
                     "https://person@safe.example.invalid/"):
            with self.subTest(text=text), self.assertRaises(ValueError):
                release.origin(text, "https")


if __name__ == "__main__":
    unittest.main()
