import re
import shutil
import subprocess
import unittest

from sandbox import ROOT, ShellTest

RECIPE = ROOT / "packaging" / "arch"


@unittest.skipUnless(shutil.which("makepkg") and shutil.which("fakeroot"), "needs makepkg")
class ArchPackageTest(ShellTest):
    def setUp(self):
        super().setUp()
        self.build = self.sandbox.home / "build"
        shutil.copytree(RECIPE, self.build)
        self.archive_sources(re.search(r"^pkgver=(.+)$", (RECIPE / "PKGBUILD").read_text(), re.MULTILINE)[1])
        built = self.sandbox.run("makepkg", "--nodeps", "--noconfirm", cwd=self.build)
        self.assertEqual(built.returncode, 0, built.stderr)
        self.installed = self.build / "pkg" / "ii-themes" / "usr" / "share" / "ii-themes"

    def archive_sources(self, version):
        listed = subprocess.run(
            ["git", "-C", ROOT, "ls-files", "-z", "--cached", "--others", "--exclude-standard"], check=True, capture_output=True
        ).stdout
        archive = self.build / f"ii-themes-{version}.tar.gz"
        subprocess.run(
            ["tar", "-C", ROOT, "--null", "-T", "-", "--transform", f"s|^|ii-themes-{version}/|", "-czf", archive], check=True, input=listed
        )

    def packaged(self, *arguments):
        return self.sandbox.run(str(self.installed / "ii-themes"), *arguments)

    def test_the_package_holds_everything_the_commands_need(self):
        applied = self.packaged("apply")
        self.assertIn("kit: ready", applied.stdout, applied.stderr)
        self.assertTrue((self.sandbox.shell / "modules" / "kit" / "themes.json").exists())
        self.assertEqual(self.packaged("new", "aurora").returncode, 0)
        self.assertEqual(self.packaged("extension", "new", "tide").returncode, 0)
        checked = self.packaged("extension", "check", str(self.sandbox.settings / "modules" / "tide"))
        self.assertEqual(checked.returncode, 0, checked.stdout + checked.stderr)


if __name__ == "__main__":
    unittest.main()
