#!/usr/bin/env -S python3 -B
import os
import shutil
import subprocess
import sys
from pathlib import Path

SHADERS = Path(__file__).resolve().parent.parent / "kit" / "shaders"
TARGETS = "100 es,120,150"
TOOLKIT = "/usr/lib/qt6/bin"


def compiler():
    found = shutil.which("qsb", path=f"{os.environ['PATH']}:{TOOLKIT}")
    return found or sys.exit("qsb is missing, install the shader tools of Qt 6")


def bake(source):
    subprocess.run([compiler(), "--glsl", TARGETS, "-o", f"{source}.qsb", source], check=True)


if __name__ == "__main__":
    for shader in [Path(name) for name in sys.argv[1:]] or sorted(SHADERS.glob("*.frag")):
        bake(shader)
        print(shader.name, file=sys.stderr)
