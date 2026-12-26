#!/usr/bin/env python3
"""Create Stoke+Unity workspace and embed UnityFramework into the Stoke app target."""
from __future__ import annotations
import os
import re
import subprocess
import uuid
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
UNITY_IOS = ROOT / "StokeCamp" / "Builds" / "iOS"
STOKE_PROJ = ROOT / "Stoke.xcodeproj"
UNITY_PROJ = UNITY_IOS / "Unity-iPhone.xcodeproj"
WORKSPACE = ROOT / "StokeUnity.xcworkspace"
FRAMEWORK_SRC = UNITY_IOS  # built product lives in DerivedData; we embed via workspace dep


def new_id() -> str:
    return uuid.uuid4().hex[:24].upper()


def write_workspace():
    WORKSPACE.mkdir(exist_ok=True)
    contents = f"""<?xml version="1.0" encoding="UTF-8"?>
<Workspace
   version = "1.0">
   <FileRef
      location = "group:Stoke.xcodeproj">
   </FileRef>
   <FileRef
      location = "group:StokeCamp/Builds/iOS/Unity-iPhone.xcodeproj">
   </FileRef>
</Workspace>
"""
    (WORKSPACE / "contents.xcworkspacedata").write_text(contents)
    print(f"Wrote {WORKSPACE}")


def ensure_xcodegen():
    subprocess.check_call(["xcodegen", "generate", "--spec", "project.yml"], cwd=ROOT)
    print("xcodegen OK")


def patch_stoke_embed():
    """Add UnityFramework to Embed Frameworks + link + dependency on UnityFramework target."""
    pbx = STOKE_PROJ / "project.pbxproj"
    text = pbx.read_text()
    if "UnityFramework.framework in Embed" in text or "UAAL_EMBED_MARKER" in text:
        print("UAAL embed already present")
        return

    # Absolute path reference to UnityFramework product (built by Unity-iPhone)
    # We use a file reference to the framework inside the Unity build's expected location
    # after building UnityFramework scheme into a known folder.
    fw_built = ROOT / "StokeCamp" / "Builds" / "UnityFramework" / "UnityFramework.framework"
    fw_built.parent.mkdir(parents=True, exist_ok=True)

    file_ref = new_id()
    build_file_link = new_id()
    build_file_embed = new_id()
    copy_phase = new_id()

    # PBXFileReference
    file_ref_entry = (
        f"\t\t{file_ref} /* UnityFramework.framework */ = {{"
        f"isa = PBXFileReference; lastKnownFileType = wrapper.framework; "
        f"name = UnityFramework.framework; "
        f"path = StokeCamp/Builds/UnityFramework/UnityFramework.framework; "
        f"sourceTree = SOURCE_ROOT; }}; /* UAAL_EMBED_MARKER */\n"
    )
    text = text.replace(
        "/* Begin PBXFileReference section */\n",
        "/* Begin PBXFileReference section */\n" + file_ref_entry,
    )

    link_entry = (
        f"\t\t{build_file_link} /* UnityFramework.framework in Frameworks */ = {{"
        f"isa = PBXBuildFile; fileRef = {file_ref} /* UnityFramework.framework */; }};\n"
    )
    embed_entry = (
        f"\t\t{build_file_embed} /* UnityFramework.framework in Embed Frameworks */ = {{"
        f"isa = PBXBuildFile; fileRef = {file_ref} /* UnityFramework.framework */; "
        f"settings = {{ATTRIBUTES = (CodeSignOnCopy, RemoveHeadersOnCopy, ); }}; }};\n"
    )
    text = text.replace(
        "/* Begin PBXBuildFile section */\n",
        "/* Begin PBXBuildFile section */\n" + link_entry + embed_entry,
    )

    # Add to Frameworks build phase (first PBXFrameworksBuildPhase files list)
    frameworks_phase = re.search(
        r"([A-F0-9]{24}) /\* Frameworks \*/ = \{\s*isa = PBXFrameworksBuildPhase;.*?files = \((.*?)\);",
        text,
        re.S,
    )
    if frameworks_phase:
        old = frameworks_phase.group(0)
        new = old.replace(
            "files = (",
            f"files = (\n\t\t\t\t{build_file_link} /* UnityFramework.framework in Frameworks */,",
            1,
        )
        text = text.replace(old, new, 1)

    # Embed Frameworks copy phase on Stoke target — insert before PBXNativeTarget's buildPhases close
    # Find Stoke target buildPhases
    m = re.search(
        r"(/\* Stoke \*/ = \{\s*isa = PBXNativeTarget;.*?buildPhases = \()(.*?)(\);)",
        text,
        re.S,
    )
    if m and copy_phase not in text:
        phases = m.group(2)
        if "Embed Frameworks" not in phases:
            # Add copy phase id to buildPhases
            new_phases = phases + f"\n\t\t\t\t{copy_phase} /* Embed Frameworks */,"
            text = text.replace(m.group(0), m.group(1) + new_phases + m.group(3), 1)

            copy_section = (
                f"\t\t{copy_phase} /* Embed Frameworks */ = {{\n"
                f"\t\t\tisa = PBXCopyFilesBuildPhase;\n"
                f"\t\t\tbuildActionMask = 2147483647;\n"
                f"\t\t\tdstPath = \"\";\n"
                f"\t\t\tdstSubfolderSpec = 10;\n"
                f"\t\t\tfiles = (\n"
                f"\t\t\t\t{build_file_embed} /* UnityFramework.framework in Embed Frameworks */,\n"
                f"\t\t\t);\n"
                f"\t\t\tname = \"Embed Frameworks\";\n"
                f"\t\t\trunOnlyForDeploymentPostprocessing = 0;\n"
                f"\t\t}};\n"
            )
            text = text.replace(
                "/* Begin PBXCopyFilesBuildPhase section */\n",
                "/* Begin PBXCopyFilesBuildPhase section */\n" + copy_section,
            )
            if "/* Begin PBXCopyFilesBuildPhase section */" not in text:
                text = text.replace(
                    "/* Begin PBXFrameworksBuildPhase section */",
                    "/* Begin PBXCopyFilesBuildPhase section */\n"
                    + copy_section
                    + "/* End PBXCopyFilesBuildPhase section */\n\n"
                    + "/* Begin PBXFrameworksBuildPhase section */",
                )

    # FRAMEWORK_SEARCH_PATHS
    if "StokeCamp/Builds/UnityFramework" not in text:
        text = text.replace(
            "PRODUCT_BUNDLE_IDENTIFIER = com.hirschengineering.stoke;",
            "PRODUCT_BUNDLE_IDENTIFIER = com.hirschengineering.stoke;\n\t\t\t\t"
            "FRAMEWORK_SEARCH_PATHS = \"$(inherited) $(PROJECT_DIR)/StokeCamp/Builds/UnityFramework "
            "$(PROJECT_DIR)/StokeCamp/Builds/iOS\";",
        )

    pbx.write_text(text)
    print("Patched Stoke.xcodeproj for UnityFramework embed")


def build_unity_framework():
    """Build full Unity-iPhone app, then copy embedded UnityFramework (complete binary + Data).

    Building the UnityFramework scheme alone produces a stub without GameAssembly —
    always take the framework from the StokeCamp.app product.
    """
    import shutil

    out = ROOT / "StokeCamp" / "Builds" / "UnityFramework"
    out.mkdir(parents=True, exist_ok=True)
    derived = Path("/tmp/UnityFullDerived")
    cmd = [
        "xcodebuild",
        "-project", str(UNITY_PROJ),
        "-scheme", "Unity-iPhone",
        "-configuration", "Release",
        "-sdk", "iphoneos",
        f"DEVELOPMENT_TEAM=SPDTT4AL46",
        "CODE_SIGN_STYLE=Automatic",
        "-allowProvisioningUpdates",
        "-derivedDataPath", str(derived),
        "build",
    ]
    print("Building Unity-iPhone (produces complete UnityFramework)…")
    subprocess.check_call(cmd)

    candidates = sorted(
        derived.rglob("StokeCamp.app/Frameworks/UnityFramework.framework"),
        key=lambda p: p.stat().st_mtime,
        reverse=True,
    )
    if not candidates:
        candidates = sorted(
            (p for p in derived.rglob("UnityFramework.framework")
             if (p / "UnityFramework").exists() and (p / "UnityFramework").stat().st_size > 1_000_000),
            key=lambda p: (p / "UnityFramework").stat().st_size,
            reverse=True,
        )
    if not candidates:
        raise SystemExit("No usable UnityFramework.framework found after Unity-iPhone build")

    src = candidates[0]
    dest = out / "UnityFramework.framework"
    if dest.exists():
        shutil.rmtree(dest)
    shutil.copytree(src, dest)

    # Host app and framework must not share a bundle id
    plist = dest / "Info.plist"
    if plist.exists():
        subprocess.check_call([
            "/usr/libexec/PlistBuddy", "-c",
            "Set :CFBundleIdentifier com.unity3d.framework", str(plist),
        ])
    print(f"Copied framework from {src} -> {dest} ({(dest / 'UnityFramework').stat().st_size} bytes)")


def main():
    if not UNITY_PROJ.exists():
        raise SystemExit(f"Missing Unity iOS project at {UNITY_PROJ} — run Unity iOS build first")
    # project.yml already declares the embed — regenerate then ensure workspace
    ensure_xcodegen()
    write_workspace()
    build_unity_framework()
    # Legacy pbx patch only if xcodegen embed somehow missing
    pbx = (STOKE_PROJ / "project.pbxproj").read_text()
    if "UnityFramework.framework in Embed" not in pbx and "UAAL_EMBED_MARKER" not in pbx:
        patch_stoke_embed()
    print("UAAL integrate complete. Open StokeUnity.xcworkspace and build Stoke.")


if __name__ == "__main__":
    main()
