#!/usr/bin/env python3
"""Print the identity of a GlassKit IPA as JSON."""

from __future__ import annotations

import json
import plistlib
import sys
import zipfile
from pathlib import Path

EXPECTED = "Payload/GlassKit.app/Info.plist"


def main() -> int:
    if len(sys.argv) != 2:
        print("usage: ipa_info.py <ipa>", file=sys.stderr)
        return 2

    ipa = Path(sys.argv[1])
    if not ipa.is_file():
        print(f"IPA not found: {ipa}", file=sys.stderr)
        return 1

    with zipfile.ZipFile(ipa) as archive:
        names = archive.namelist()
        info_path = EXPECTED if EXPECTED in names else next(
            (name for name in names if name.startswith("Payload/") and name.endswith(".app/Info.plist")),
            None,
        )
        if not info_path:
            print("Info.plist not found inside Payload", file=sys.stderr)
            return 1
        info = plistlib.loads(archive.read(info_path))

    print(json.dumps({
        "bundleId": info.get("CFBundleIdentifier"),
        "version": info.get("CFBundleShortVersionString"),
        "build": info.get("CFBundleVersion"),
        "executable": info.get("CFBundleExecutable"),
        "minimumOS": info.get("MinimumOSVersion"),
        "displayName": info.get("CFBundleDisplayName") or info.get("CFBundleName"),
    }, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
