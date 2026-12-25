"""Prints a macOS release's notes: the changelog's section for its version, or Unreleased for a dev build or a -mac.N release."""

import re
import sys

UPSTREAM = "https://github.com/mrmjstc/eve-maj-preview"


def section(changelog, name):
    match = re.search(rf"^## \[{re.escape(name)}\][^\n]*\n(.*?)(?=^## \[|\Z)", changelog, re.M | re.S)
    return match[1].strip() if match else ""


def main():
    version = sys.argv[1].removeprefix("v")
    with open("docs/CHANGELOG.md", encoding="utf-8") as file:
        changelog = file.read()
    parts = [
        "EVE-Maj Preview for macOS 14 or later, signed and notarized by ZanReal. "
        f"For Windows and Linux, see [mrmjstc/eve-maj-preview]({UPSTREAM}/releases).",
        "**Apple silicon:** the `arm64` disk image. **Intel:** the `x86_64` one. Open it and drag the app to Applications.",
        section(changelog, "Unreleased" if "-" in version else version),
    ]
    print("\n\n".join(part for part in parts if part))


main()
