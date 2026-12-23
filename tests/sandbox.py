import json
import os
import re
import shutil
import subprocess
import tempfile
import time
import unittest
from contextlib import contextmanager
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FAKE = ROOT / "tests" / "fakes" / "silent"
INSTALLED_SHELL = Path(os.environ.get("II_SHELL", Path.home() / ".config" / "quickshell" / "ii"))
FAKED = """
    bluetoothctl brightnessctl cryptobar ddcutil gsettings hyprctl hyprlock hyprpicker hyprsunset killall kwriteconfig6
    loginctl matugen nmcli notify-send pkexec pkill promethee rfkill ssh sudo systemctl warp-cli wl-copy xdg-open ydotool
""".split()
FRENCH = "fr_FR.UTF-8"
ENGLISH = "en_US.UTF-8"


class Sandbox:
    def __init__(self, folder, language):
        self.home = Path(folder)
        self.settings = self.home / "config" / "ii-themes"
        self.config = self.settings / "config.json"
        self.shell = self.home / "config" / "quickshell" / "ii"
        self.shell_config = self.home / "config" / "illogical-impulse" / "config.json"
        self.calls = self.home / "calls.log"
        self.terminals = self.home / "terminals"
        self.terminals.mkdir()
        self._install_fakes(self.home / "bin")
        self.environment = {
            **{name: value for name, value in os.environ.items() if not name.startswith(("LC_", "HYPRLAND_"))},
            "PATH": f"{self.home / 'bin'}:{os.environ['PATH']}",
            "LANG": language,
            "HOME": str(self.home),
            "XDG_CONFIG_HOME": str(self.home / "config"),
            "XDG_DATA_HOME": str(self.home / "data"),
            "XDG_STATE_HOME": str(self.home / "state"),
            "XDG_CACHE_HOME": str(self.home / "cache"),
            "DBUS_SESSION_BUS_ADDRESS": f"unix:path={self.home / 'no-bus'}",
            "FAKE_LOG": str(self.calls),
            "II_THEMES_TERMINALS": str(self.terminals),
        }
        self.write_config({"theme": "grok", "machines": []})
        self.shell_config.parent.mkdir()

    @staticmethod
    def _install_fakes(folder):
        folder.mkdir()
        for name in FAKED:
            (folder / name).symlink_to(FAKE)

    def write_config(self, content):
        self.settings.mkdir(parents=True, exist_ok=True)
        self.config.write_text(json.dumps(content))

    def write_wallpaper_colours(self, colours):
        generated = self.home / "state" / "quickshell" / "user" / "generated"
        generated.mkdir(parents=True, exist_ok=True)
        (generated / "colors.json").write_text(json.dumps(colours))

    def read_config(self):
        return json.loads(self.config.read_text())

    def run(self, *command, **options):
        return subprocess.run(command, env=self.environment, capture_output=True, text=True, timeout=120, **options)

    def kit(self, *arguments):
        return self.run(str(ROOT / "ii-themes"), *arguments)

    def write_theme(self, name, source, manifest=None):
        folder = self.settings / "themes" / name
        folder.mkdir(parents=True, exist_ok=True)
        (folder / f"{name[0].upper()}{name[1:]}.qml").write_text(source)
        (folder / "theme.json").write_text(json.dumps(manifest or {"api": 1}))

    def write_module(self, name, widget, slots):
        folder = self.settings / "modules" / name
        folder.mkdir(parents=True, exist_ok=True)
        entry = f"{name[0].upper()}{name[1:]}Widget.qml"
        (folder / entry).write_text(widget)
        (folder / "module.json").write_text(json.dumps({"api": 1, "widget": entry, "slots": slots}))

    def write_extension(self, name, manifest, files):
        repository = self.home / f"{name}-repository"
        folder = repository / "ii-themes" / name
        for path, content in {"module.json": json.dumps(manifest), **files}.items():
            (folder / path).parent.mkdir(parents=True, exist_ok=True)
            (folder / path).write_text(content)
        return repository

    def copy_shell(self):
        shutil.copytree(INSTALLED_SHELL, self.shell, symlinks=True)
        upstream = Path.home() / ".local" / "state" / "ii-themes" / "upstream"
        if upstream.is_dir():
            shutil.copytree(upstream, self.home / "state" / "ii-themes" / "upstream")
        self.kit("uninstall")
        self.settle()

    def settle(self):
        time.sleep(4.5)


@contextmanager
def headless_compositor():
    with tempfile.TemporaryDirectory(prefix="iim-") as runtime:
        config = Path(runtime) / "sway.conf"
        config.write_text('output HEADLESS-1 mode 1600x1000\nfor_window [title=".*"] floating enable\n')
        environment = {**os.environ, "XDG_RUNTIME_DIR": runtime, "WLR_BACKENDS": "headless", "WLR_LIBINPUT_NO_DEVICES": "1"}
        for name in ("WAYLAND_DISPLAY", "DISPLAY", "SWAYSOCK"):
            environment.pop(name, None)
        compositor = subprocess.Popen(["sway", "-c", config], env=environment, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        try:
            yield {"XDG_RUNTIME_DIR": runtime, "WAYLAND_DISPLAY": wait_for_display(Path(runtime)), "QT_QPA_PLATFORM": "wayland"}
        finally:
            compositor.terminate()
            compositor.wait()


def wait_for_display(runtime):
    for _ in range(100):
        for socket in runtime.glob("wayland-*"):
            if re.fullmatch(r"wayland-\d+", socket.name):
                return socket.name
        time.sleep(0.05)
    raise RuntimeError("the headless compositor did not start")


class SandboxedTest(unittest.TestCase):
    language = ENGLISH

    def setUp(self):
        folder = tempfile.TemporaryDirectory(prefix="iim-")
        self.addCleanup(folder.cleanup)
        self.sandbox = Sandbox(folder.name, self.language)


@unittest.skipUnless(shutil.which("sway") and shutil.which("qs") and INSTALLED_SHELL.is_dir(), "needs sway, quickshell and illogical-impulse")
class ShellTest(SandboxedTest):
    def setUp(self):
        super().setUp()
        display = headless_compositor()
        self.sandbox.environment.update(display.__enter__())
        self.addCleanup(display.__exit__, None, None, None)
        self.sandbox.copy_shell()
