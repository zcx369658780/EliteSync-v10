"""Run the Android Gradle validator against the shared fixtures with a cached Gradle."""
import json
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory


def main():
    gradle = Path(sys.argv[1]).resolve(strict=True)
    here = Path(__file__).resolve().parent
    app = here.parents[1] / "apps/android/app/build.gradle.kts"
    source = app.read_text(encoding="utf-8")
    validators = source[source.index("fun isReleasePublicIpv4("):source.index("val productionApi")]
    cases = json.loads((here / "ipv4-policy-fixtures.json").read_text(encoding="utf-8"))
    def kotlin_list(values):
        return ", ".join(json.dumps(value, ensure_ascii=False) for value in values)

    harness = """
import java.net.URI
val fixtures = mutableMapOf<String, String>()
fun releaseInput(key: String): String = fixtures.getValue(key)
""" + validators + f"""
val allowed = listOf({kotlin_list(cases['public'])})
val denied = listOf({kotlin_list(cases['blocked'] + cases['malformed'])})
fun accepts(value: String, scheme: String): Boolean {{
    fixtures["TEST_ORIGIN"] = value
    return runCatching {{ releaseOrigin("TEST_ORIGIN", scheme) }}.isSuccess
}}
allowed.forEach {{
    check(accepts("https://$it/", "https")) {{ it }}
    check(accepts("wss://$it/", "wss")) {{ it }}
}}
denied.forEach {{
    check(!accepts("https://$it/", "https")) {{ it }}
    check(!accepts("wss://$it/", "wss")) {{ it }}
}}
listOf("http://8.8.4.4/", "https://8.8.4.4:443/", "https://8.8.4.4:8443/",
       "https://user@8.8.4.4/", "https://8.8.4.4/path", "https://8.8.4.4/?x=1",
       "https://8.8.4.4/#x", "https://host.example.invalid/").forEach {{
    check(!accepts(it, "https")) {{ it }}
}}
check(!accepts("ws://8.8.4.4/", "wss"))
fixtures["ELITESYNC_RELEASE_API_TLS_REFERENCE"] = "fixture-tls"
fixtures["ELITESYNC_RELEASE_API_TLS_SHA256"] = "a".repeat(64)
fixtures["ELITESYNC_RELEASE_API_IP_SAN"] = "8.8.4.4"
requireReleaseIpTlsEvidence("API", "8.8.4.4")
check(runCatching {{ requireReleaseIpTlsEvidence("API", "1.1.1.1") }}.isFailure)
fixtures.remove("ELITESYNC_RELEASE_API_IP_SAN")
fixtures["ELITESYNC_RELEASE_API_DNS_SAN"] = "8.8.4.4"
check(runCatching {{ requireReleaseIpTlsEvidence("API", "8.8.4.4") }}.isFailure)
println("R2 Gradle fixture checks passed")
"""
    with TemporaryDirectory(prefix="elitesync-r2-gradle-policy-") as temp:
        project = Path(temp)
        (project / "settings.gradle.kts").write_text('rootProject.name = "release-policy-fixture"\n', encoding="utf-8")
        (project / "build.gradle.kts").write_text(harness, encoding="utf-8")
        run = subprocess.run([str(gradle), "--offline", "--console=plain", "help"], cwd=project,
                             env={**os.environ, "GRADLE_OPTS": ""}, check=False)
        return run.returncode


if __name__ == "__main__":
    raise SystemExit(main())
