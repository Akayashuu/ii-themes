import re
import shutil

from sandbox import FAKE, ROOT, ShellTest

SCENARIOS = ROOT / "tests" / "shell"
LONELY_BUS = ROOT / "tests" / "fakes" / "session-bus.conf"
OUTCOME = re.compile(r"scenario-(holds|breaks) (.+)")


class ScenarioTest(ShellTest):
    def setUp(self):
        super().setUp()
        self.prepare()
        applied = self.sandbox.kit("apply")
        self.assertTrue((self.sandbox.shell / "modules" / "kit").is_dir(), applied.stdout)
        for script in (self.sandbox.shell / "scripts" / "colors").rglob("*.sh"):
            script.unlink()
            script.symlink_to(FAKE)

    def prepare(self):
        pass

    def play(self, name):
        entry = self.sandbox.shell / f"{name}Shell.qml"
        shutil.copy(SCENARIOS / "Player.qml", self.sandbox.shell)
        shutil.copy(SCENARIOS / f"{name}.qml", entry)
        played = self.sandbox.run("dbus-run-session", f"--config-file={LONELY_BUS}", "--", "qs", "-p", str(entry), "--no-color")
        outcomes = OUTCOME.findall(re.sub(r"\x1b\[[\d;]*m", "", played.stdout + played.stderr))
        self.assertTrue(outcomes, played.stdout[-2000:])
        for outcome, behaviour in outcomes:
            with self.subTest(behaviour):
                self.assertEqual(outcome, "holds")
