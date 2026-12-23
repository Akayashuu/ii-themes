import json
import re
import shutil
import subprocess
import time
import unittest

from sandbox import ROOT, ShellTest

SOURCES = ["cli", "extensions", "ii-themes", "kit", "overlay", "tools"]
GREETING = """import QtQuick
import qs.modules.kit.core

Theme {
    accent: "#f2a65a"
    Component.onCompleted: console.log("a new theme is worn")
}
"""


class LiveUpdateTest(ShellTest):
    def setUp(self):
        super().setUp()
        self.release = self.sandbox.home / "release"
        self.release.mkdir()
        for name in SOURCES:
            copy = shutil.copytree if (ROOT / name).is_dir() else shutil.copy
            copy(ROOT / name, self.release / name)
        self.apply()
        self.start_the_shell()

    def apply(self):
        return self.sandbox.run(str(self.release / "ii-themes"), "apply").stdout

    def start_the_shell(self):
        shell = subprocess.Popen(["qs", "-c", "ii"], env=self.sandbox.environment, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        self.addCleanup(shell.wait)
        self.addCleanup(self.sandbox.run, "qs", "-c", "ii", "kill")
        self.wait_for("the shell answers", self.answers)

    def answers(self):
        return "target iiThemes" in self.sandbox.run("qs", "-c", "ii", "ipc", "show").stdout

    def instance(self):
        return re.findall(r"Process ID: (\d+)", self.sandbox.run("qs", "-c", "ii", "list").stdout)

    def says(self, message):
        return message in self.sandbox.run("qs", "-c", "ii", "log").stdout

    def wait_for(self, expectation, holds):
        deadline = time.monotonic() + 20
        while not holds():
            self.assertLess(time.monotonic(), deadline, expectation)
            time.sleep(0.3)

    def release_a_theme(self):
        folder = self.release / "kit" / "themes" / "aurora"
        folder.mkdir()
        (folder / "Aurora.qml").write_text(GREETING)
        (folder / "theme.json").write_text(json.dumps({"api": 1}))

    def release_a_change_that_cannot_be_reloaded(self):
        slab = self.release / "kit" / "controls" / "Slab.qml"
        slab.write_text(f"{slab.read_text().rstrip()[:-1]}    component Extra: Item {{}}\n    Extra {{}}\n}}\n")

    def test_the_running_shell_follows_every_release(self):
        before = self.instance()
        self.release_a_theme()
        self.assertNotIn("restart", self.apply())
        self.sandbox.write_config({"theme": "aurora", "machines": []})
        self.wait_for("the new theme is worn", lambda: self.says("a new theme is worn"))
        self.assertEqual(self.instance(), before)

        self.release_a_change_that_cannot_be_reloaded()
        self.assertIn("The shell restarts to show them", self.apply())
        self.wait_for("another shell takes over", lambda: self.instance() not in ([], before) and self.answers())
        self.assertIn("Nothing to change", self.apply())


if __name__ == "__main__":
    unittest.main()
