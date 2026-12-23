"""Build the standalone Android debug APK locally. Never launches or uploads it."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[1]
GODOT = sys.argv[1] if len(sys.argv) > 1 else os.environ.get("GODOT", "godot")
PRESET = "Android 3D Test"
TARGET = ROOT / "builds" / "MayhemSurvivors-3D-Beta-v0.7.0.apk"


def execute(*args):
    subprocess.run([GODOT, "--headless", "--path", str(ROOT), *args], check=True)


def build():
    version = subprocess.check_output([GODOT, "--version"], text=True).strip()
    if not version.startswith("4.6."):
        raise SystemExit(f"Godot 4.6 benötigt (empfohlen 4.6.3). Gefunden {version}")
    TARGET.parent.mkdir(exist_ok=True)
    (TARGET.parent / ".gdignore").touch()
    execute("--import")
    for path in sorted((ROOT / "scripts").glob("*.gd")):
        execute("--check-only", "--script", "res://scripts/" + path.name)
    # A failed export must never leave a partial APK in place of the previous one.
    with tempfile.TemporaryDirectory(dir=TARGET.parent) as tmp:
        package = Path(tmp) / TARGET.name
        execute("--export-debug", PRESET, str(package))
        with zipfile.ZipFile(package) as archive:
            names = archive.namelist()
            if archive.testzip() or "AndroidManifest.xml" not in names:
                raise SystemExit("Unvollständige APK")
            if not any(n.startswith("lib/arm64-v8a/") and n.endswith(".so") for n in names):
                raise SystemExit("ARM64 fehlt")
            for script in ("motion_clips", "beast_motion", "rig", "game"):
                if not any(n.startswith(f"assets/scripts/{script}.gd") for n in names):
                    raise SystemExit(f"Fehlendes Skript in der APK: {script}")
        package.replace(TARGET)
    print(TARGET)


if __name__ == "__main__":
    try:
        build()
    except FileNotFoundError as exc:
        raise SystemExit(f"Datei oder Programm fehlt: {exc.filename}") from exc
