"""Inspect an exported (signed) IPA before it is uploaded to TestFlight.

Usage:
    python scripts/ci/inspect_ipa.py <path-to.ipa> <bundle-id> <report-path>

Checks (any failure makes the script exit with status 1):
  - the app and the keyboard extension (PlugIns/Keyboard.appex) are both in the IPA
  - bundle identifiers, extension point and version numbers are as expected
  - the code signature of the whole bundle verifies (codesign --verify --deep --strict)
  - the App Group entitlement is present in the signature AND in the embedded provisioning profile
  - the build is not a development build (get-task-allow is not true)

The report only contains PASS/FAIL lines. It never contains values such as the Team ID,
because the report is stored as a public build artifact.
"""

import os
import plistlib
import subprocess
import sys
import tempfile

EXTENSION_POINT = "com.apple.keyboard-service"
GROUPS_KEY = "com.apple.security.application-groups"

results: list[tuple[bool, str]] = []


def check(ok: bool, message: str) -> bool:
    results.append((ok, message))
    print(("PASS " if ok else "FAIL ") + message)
    return ok


def run(cmd: list[str]) -> subprocess.CompletedProcess:
    return subprocess.run(cmd, capture_output=True)


def read_plist(path: str) -> dict:
    with open(path, "rb") as f:
        return plistlib.load(f)


def signature_entitlements(target: str) -> dict:
    out = run(["codesign", "-d", "--entitlements", ":-", target])
    if out.returncode != 0 or not out.stdout.strip():
        return {}
    try:
        return plistlib.loads(out.stdout)
    except Exception:
        return {}


def profile_entitlements(target: str) -> dict:
    profile = os.path.join(target, "embedded.mobileprovision")
    if not os.path.isfile(profile):
        return {}
    out = run(["security", "cms", "-D", "-i", profile])
    if out.returncode != 0:
        return {}
    try:
        return plistlib.loads(out.stdout).get("Entitlements", {})
    except Exception:
        return {}


def inspect_target(label: str, target: str, expected_id: str, group: str) -> dict | None:
    info_path = os.path.join(target, "Info.plist")
    if not check(os.path.isdir(target) and os.path.isfile(info_path), f"{label}: bundle exists"):
        return None
    info = read_plist(info_path)
    check(info.get("CFBundleIdentifier") == expected_id, f"{label}: bundle identifier is the expected one")
    check(run(["codesign", "--verify", "--deep", "--strict", target]).returncode == 0, f"{label}: code signature verifies")
    sig = signature_entitlements(target)
    check(group in sig.get(GROUPS_KEY, []), f"{label}: App Group entitlement is in the signature")
    check(group in profile_entitlements(target).get(GROUPS_KEY, []), f"{label}: App Group is in the embedded provisioning profile")
    check(sig.get("get-task-allow") is not True, f"{label}: not a development build (get-task-allow)")
    return info


def main() -> None:
    if len(sys.argv) != 4:
        print(__doc__)
        sys.exit(2)
    ipa, bundle_id, report_path = sys.argv[1:4]
    group = f"group.{bundle_id}"

    with tempfile.TemporaryDirectory() as tmp:
        # "unzip" keeps symlinks and permissions, which the signature check needs.
        if not check(run(["unzip", "-q", ipa, "-d", tmp]).returncode == 0, "IPA can be unpacked"):
            finish(report_path)
        payload = os.path.join(tmp, "Payload")
        apps = [n for n in os.listdir(payload) if n.endswith(".app")] if os.path.isdir(payload) else []
        if not check(len(apps) == 1, "IPA contains exactly one .app"):
            finish(report_path)
        app = os.path.join(payload, apps[0])
        appex = os.path.join(app, "PlugIns", "Keyboard.appex")

        app_info = inspect_target("app", app, bundle_id, group)
        ext_info = inspect_target("keyboard extension", appex, bundle_id + ".keyboard", group)

        if ext_info is not None:
            point = ext_info.get("NSExtension", {}).get("NSExtensionPointIdentifier")
            check(point == EXTENSION_POINT, "keyboard extension: extension point is com.apple.keyboard-service")
        if app_info is not None and ext_info is not None:
            check(app_info.get("CFBundleVersion") == ext_info.get("CFBundleVersion"), "app and extension have the same build number")
            check(
                app_info.get("CFBundleShortVersionString") == ext_info.get("CFBundleShortVersionString"),
                "app and extension have the same version",
            )
    finish(report_path)


def finish(report_path: str) -> None:
    failed = [m for ok, m in results if not ok]
    os.makedirs(os.path.dirname(report_path) or ".", exist_ok=True)
    with open(report_path, "w", encoding="utf-8") as f:
        for ok, message in results:
            f.write(("PASS " if ok else "FAIL ") + message + "\n")
        f.write("RESULT: " + ("FAILED" if failed else "OK") + "\n")
    if failed:
        print(f"::error::IPA inspection failed ({len(failed)} check(s)); see the log and the ipa-report artifact")
        sys.exit(1)
    print("OK: IPA inspection passed")
    sys.exit(0)


if __name__ == "__main__":
    main()
