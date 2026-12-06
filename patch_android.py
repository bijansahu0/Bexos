#!/usr/bin/env python3
"""Patch the generated Android project for Bexos (safe to run repeatedly)."""
import os
import re
import sys

MANIFEST = "android/app/src/main/AndroidManifest.xml"
GRADLES = ["android/app/build.gradle.kts", "android/app/build.gradle"]


def patch_manifest():
    if not os.path.exists(MANIFEST):
        sys.exit("ERROR: %s not found (did flutter create run?)" % MANIFEST)
    s = open(MANIFEST, encoding="utf-8").read()

    if "android.permission.INTERNET" not in s:
        s = re.sub(
            r"(<manifest[^>]*>)",
            r'\1\n    <uses-permission android:name="android.permission.INTERNET"/>',
            s, count=1)

    def fix_app(m):
        tag = m.group(0)
        tag = re.sub(r'\s+android:label="[^"]*"', "", tag)
        tag = re.sub(r'\s+android:usesCleartextTraffic="[^"]*"', "", tag)
        return tag.replace(
            "<application",
            '<application android:label="Bexos" '
            'android:usesCleartextTraffic="true"', 1)

    s = re.sub(r"<application[^>]*>", fix_app, s, count=1)
    open(MANIFEST, "w", encoding="utf-8").write(s)
    print("Patched", MANIFEST)


def patch_gradle():
    path = next((p for p in GRADLES if os.path.exists(p)), None)
    if not path:
        print("No app build.gradle(.kts) found; skipping lint patch")
        return
    s = open(path, encoding="utf-8").read()
    if "checkReleaseBuilds" in s:
        print("Lint already configured in", path)
        return
    kts = path.endswith(".kts")
    block = ("\n    lint {\n        checkReleaseBuilds = false\n"
             "        abortOnError = false\n    }\n") if kts else (
             "\n    lint {\n        checkReleaseBuilds false\n"
             "        abortOnError false\n    }\n")
    s, n = re.subn(r"(^android\s*\{[^\n]*\n)", lambda m: m.group(1) + block,
                   s, count=1, flags=re.M)
    if n == 0:
        sys.exit("ERROR: no android { block found in " + path)
    open(path, "w", encoding="utf-8").write(s)
    print("Patched", path)


if __name__ == "__main__":
    patch_manifest()
    patch_gradle()
