import contextlib
import importlib.util
import io
from pathlib import Path
from types import SimpleNamespace
import unittest
from unittest.mock import Mock, patch

module = Path(__file__).with_name("release_v2_android.py")
spec = importlib.util.spec_from_file_location("v2_android_release", module)
release = importlib.util.module_from_spec(spec)
spec.loader.exec_module(release)


class ReleaseSafetyTest(unittest.TestCase):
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
                  "channel": "stable", "downloadOrigin": "https://safe.example.invalid/"}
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
        download.assert_called_once_with(config["downloadUrl"], sha)

    def test_failed_remote_checksum_never_reaches_metadata_stage(self):
        config = {"versionName": "10.2.0", "versionCode": 1020000,
                  "channel": "stable", "downloadOrigin": "https://safe.example.invalid/"}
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

    def test_urls_reject_cleartext_and_non_dns_origins(self):
        for text in ("http://safe.example.invalid/", "https://127.0.0.1/", "https://site.internal/",
                     "https://safe.example.invalid:81/", "https://safe.example.invalid/path",
                     "https://person@safe.example.invalid/"):
            with self.subTest(text=text), self.assertRaises(ValueError):
                release.origin(text, "https")


if __name__ == "__main__":
    unittest.main()
