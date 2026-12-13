#!/usr/bin/env python3
"""Structural verification for a GlassKit unsigned IPA.

This does not verify an Apple signature (the IPA is intentionally unsigned and
will be signed by the user in 爱思助手). It verifies the container layout, the
bundle identity, the version/build numbers, required resources, and that the
archive is healthy.

Exit code 0 = all required checks passed. 1 = at least one required check failed.
"""

from __future__ import annotations

import argparse
import hashlib
import plistlib
import sys
import zipfile
from pathlib import Path

REQUIRED_RESOURCES = [
    "Assets.car",
    "PrivacyInfo.xcprivacy",
]
EXPECTED_APP_DIR = "Payload/GlassKit.app"


class Report:
    def __init__(self) -> None:
        self.lines: list[str] = []
        self.failures: list[str] = []
        self.warnings: list[str] = []

    def info(self, message: str) -> None:
        self.lines.append(f"[ok]   {message}")

    def warn(self, message: str) -> None:
        self.warnings.append(message)
        self.lines.append(f"[warn] {message}")

    def fail(self, message: str) -> None:
        self.failures.append(message)
        self.lines.append(f"[fail] {message}")

    def check(self, condition: bool, ok: str, bad: str) -> None:
        if condition:
            self.info(ok)
        else:
            self.fail(bad)

    def render(self) -> str:
        status = "PASS" if not self.failures else "FAIL"
        head = [
            "GlassKit IPA verification",
            f"status: {status}",
            f"failures: {len(self.failures)}  warnings: {len(self.warnings)}",
            "",
        ]
        tail = [""]
        if self.failures:
            tail.append("Failures:")
            tail.extend(f"  - {item}" for item in self.failures)
        if self.warnings:
            tail.append("Warnings:")
            tail.extend(f"  - {item}" for item in self.warnings)
        return "\n".join(head + self.lines + tail) + "\n"


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Verify a GlassKit unsigned IPA")
    parser.add_argument("--ipa", required=True, type=Path)
    parser.add_argument("--expected-bundle-id", default="com.glasskit.app")
    parser.add_argument("--expected-version", required=True)
    parser.add_argument("--expected-build", default=None)
    parser.add_argument("--report", type=Path, default=None)
    parser.add_argument("--allow-signed", action="store_true",
                        help="do not warn when a code signature is present")
    return parser.parse_args()


def version_tuple(value: str) -> tuple[int, ...]:
    parts: list[int] = []
    for chunk in value.split("."):
        digits = "".join(ch for ch in chunk if ch.isdigit())
        parts.append(int(digits) if digits else 0)
    return tuple(parts)


def main() -> int:
    args = parse_args()
    report = Report()
    ipa = args.ipa

    if not ipa.is_file():
        print(f"IPA not found: {ipa}", file=sys.stderr)
        return 1

    size = ipa.stat().st_size
    digest = hashlib.sha256(ipa.read_bytes()).hexdigest()
    report.info(f"file: {ipa.name}")
    report.info(f"size: {size} bytes ({size / 1024 / 1024:.2f} MB)")
    report.info(f"sha256: {digest}")

    try:
        archive = zipfile.ZipFile(ipa)
    except zipfile.BadZipFile as error:
        report.fail(f"not a valid zip archive: {error}")
        print(report.render())
        return 1

    with archive:
        names = archive.namelist()
        report.check(len(names) > 0, f"archive entries: {len(names)}", "archive is empty")

        bad_entry = archive.testzip()
        report.check(bad_entry is None, "zip CRC check passed", f"corrupt entry: {bad_entry}")

        unsafe = [
            name for name in names
            if name.startswith("/") or ".." in Path(name).parts
        ]
        report.check(not unsafe, "no absolute or parent-traversal paths", f"unsafe paths: {unsafe[:3]}")

        apps = sorted({
            name.split("/")[1] for name in names
            if name.startswith("Payload/") and len(name.split("/")) > 1 and name.split("/")[1].endswith(".app")
        })
        report.check(len(apps) == 1, f"single app bundle: {apps[0] if apps else 'none'}",
                     f"expected exactly one .app in Payload, found {apps}")

        app_dir = f"Payload/{apps[0]}" if apps else EXPECTED_APP_DIR
        report.check(app_dir == EXPECTED_APP_DIR, f"app directory: {app_dir}",
                     f"app directory is {app_dir}, expected {EXPECTED_APP_DIR}")

        info_path = f"{app_dir}/Info.plist"
        report.check(info_path in names, "Info.plist present", f"missing {info_path}")
        if info_path not in names:
            print(report.render())
            return 1

        try:
            info = plistlib.loads(archive.read(info_path))
        except Exception as error:  # noqa: BLE001 - report any plist problem
            report.fail(f"Info.plist unreadable: {error}")
            print(report.render())
            return 1

        bundle_id = info.get("CFBundleIdentifier")
        version = info.get("CFBundleShortVersionString")
        build = info.get("CFBundleVersion")
        executable = info.get("CFBundleExecutable")
        display_name = info.get("CFBundleDisplayName") or info.get("CFBundleName")
        minimum_os = info.get("MinimumOSVersion", "0")

        report.info(f"bundle id: {bundle_id}")
        report.info(f"version: {version} (build {build})")
        report.info(f"executable: {executable}")
        report.info(f"display name: {display_name}")
        report.info(f"minimum iOS: {minimum_os}")

        report.check(bundle_id == args.expected_bundle_id,
                     f"bundle id matches {args.expected_bundle_id}",
                     f"bundle id {bundle_id} != {args.expected_bundle_id}")
        report.check(version == args.expected_version,
                     f"marketing version matches {args.expected_version}",
                     f"version {version} != {args.expected_version}")
        if args.expected_build:
            report.check(str(build) == str(args.expected_build),
                         f"build number matches {args.expected_build}",
                         f"build {build} != {args.expected_build}")

        report.check(bool(display_name), "display name present", "CFBundleDisplayName / CFBundleName missing")
        report.check(version_tuple(str(minimum_os)) >= (17, 0),
                     f"minimum iOS {minimum_os} >= 17.0",
                     f"minimum iOS {minimum_os} < 17.0")

        exe_path = f"{app_dir}/{executable}" if executable else ""
        if exe_path and exe_path in names:
            exe_size = archive.getinfo(exe_path).file_size
            report.check(exe_size > 100_000, f"executable size: {exe_size} bytes",
                         f"executable is suspiciously small: {exe_size} bytes")
        else:
            report.fail(f"executable missing: {exe_path or '(CFBundleExecutable empty)'}")

        for resource in REQUIRED_RESOURCES:
            path = f"{app_dir}/{resource}"
            report.check(path in names, f"resource present: {resource}", f"missing resource: {resource}")

        icons = [name for name in names if Path(name).name.startswith("AppIcon") and name.endswith(".png")]
        report.check(bool(icons), f"app icon files: {len(icons)}", "no AppIcon*.png inside the bundle")

        signature_files = [
            name for name in names
            if "/_CodeSignature/" in name or Path(name).name == "embedded.mobileprovision"
        ]
        if signature_files and not args.allow_signed:
            report.warn(
                "bundle contains signature material "
                f"({signature_files[0]}); expected an unsigned IPA for 爱思 signing"
            )
        elif not signature_files:
            report.info("unsigned as expected (no _CodeSignature, no embedded profile)")

        unexpected_roots = sorted({
            name.split("/")[0] for name in names
            if name.strip("/") and name.split("/")[0] != "Payload"
        })
        report.check(not unexpected_roots, "all entries under Payload/",
                     f"unexpected top-level entries: {unexpected_roots}")

    text = report.render()
    print(text)
    if args.report:
        args.report.parent.mkdir(parents=True, exist_ok=True)
        args.report.write_text(text, encoding="utf-8")
    return 0 if not report.failures else 1


if __name__ == "__main__":
    sys.exit(main())
