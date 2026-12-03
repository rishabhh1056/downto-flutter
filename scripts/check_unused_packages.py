#!/usr/bin/env python3
"""CI check: every package in pubspec.yaml `dependencies` / `dev_dependencies`
must actually be used, so unused packages do not pile up.

A package counts as used when `package:<name>/` appears in lib/, test/ or
integration_test/. Packages that are used without an import are allowed below.
Exit code 1 (with a list) when something is unused.
"""

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent

# Used without a Dart import:
#  - flutter / flutter_test: SDK packages
#  - flutter_lints: referenced from analysis_options.yaml
#  - cupertino_icons: icon font bundled by the Flutter tool
ALWAYS_OK = {"flutter", "flutter_test", "flutter_lints", "cupertino_icons"}


def pubspec_packages(text: str) -> list[str]:
    names: list[str] = []
    section = None
    for line in text.splitlines():
        if re.match(r"^(dependencies|dev_dependencies):\s*$", line):
            section = line.split(":")[0]
            continue
        if re.match(r"^\S", line) and not line.startswith("#"):
            section = None  # another top-level key
            continue
        if section is None:
            continue
        m = re.match(r"^  ([a-zA-Z0-9_]+):", line)  # direct child (2 spaces)
        if m:
            names.append(m.group(1))
    return names


def main() -> int:
    packages = pubspec_packages((ROOT / "pubspec.yaml").read_text(encoding="utf-8"))
    sources = ""
    for folder in ("lib", "test", "integration_test"):
        for path in (ROOT / folder).rglob("*.dart"):
            sources += path.read_text(encoding="utf-8", errors="ignore") + "\n"

    unused = [
        p
        for p in packages
        if p not in ALWAYS_OK and f"package:{p}/" not in sources
    ]
    if unused:
        print("Unused packages in pubspec.yaml (remove them or use them):")
        for p in unused:
            print(f"  - {p}")
        return 1
    print(f"All {len(packages)} packages in pubspec.yaml are used.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
