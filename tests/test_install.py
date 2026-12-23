import filecmp
import shutil
import unittest

from sandbox import ShellTest

def differences(left, right):
    compared = filecmp.dircmp(left, right, ignore=[])
    found = [*compared.left_only, *compared.right_only, *filecmp.cmpfiles(left, right, compared.common_files, shallow=False)[1]]
    for name in compared.common_dirs:
        found += [f"{name}/{path}" for path in differences(left / name, right / name)]
    return found


class InstallTest(ShellTest):
    def installed(self, path):
        return (self.sandbox.shell / path).exists()

    def drop_the_former_widgets_of_this_machine(self):
        if self.installed("modules/ii/bar/PrometheeWidget.qml") or self.installed("modules/ii/bar/CryptoWidget.qml"):
            self.sandbox.kit("apply")
            self.sandbox.kit("uninstall")
            self.sandbox.settle()

    def dress_a_window_this_version_no_longer_dresses(self, pristine):
        retired = "modules/ii/bar/Workspaces.qml"
        original = self.sandbox.home / "state" / "ii-themes" / "upstream" / retired
        shutil.copy(pristine / retired, original)
        shutil.copy(pristine / retired, self.sandbox.shell / "modules/ii/bar/UpstreamWorkspaces.qml")
        (self.sandbox.shell / retired).write_text("import qs.modules.kit.core\nUpstreamWorkspaces {}\n")
        self.sandbox.settle()

    def test_the_kit_survives_upgrades_and_leaves_no_trace(self):
        self.drop_the_former_widgets_of_this_machine()
        pristine = self.sandbox.home / "pristine"
        shutil.copytree(self.sandbox.shell, pristine, symlinks=True)

        first = self.sandbox.kit("apply")
        self.assertIn("kit: ready", first.stdout)
        self.assertNotIn("does not compile", first.stdout)
        self.assertNotIn("is ignored", first.stdout)
        self.assertNotIn("window does not work", first.stdout)
        self.assertTrue(self.installed("Upstreamsettings.qml"))
        self.assertTrue(self.installed("modules/kit/themes.json"))

        self.sandbox.settle()
        self.assertIn("Nothing to change", self.sandbox.kit("apply").stdout)

        self.sandbox.run("rsync", "-a", "--delete", "--exclude=/modules/kit", f"{pristine}/", f"{self.sandbox.shell}/")
        self.sandbox.settle()
        self.assertIn("kit: ready", self.sandbox.kit("apply").stdout)
        self.assertTrue(self.installed("modules/ii/verticalBar/UpstreamVerticalBar.qml"))

        self.dress_a_window_this_version_no_longer_dresses(pristine)
        self.assertIn("kit: ready", self.sandbox.kit("apply").stdout)

        self.sandbox.kit("uninstall")
        self.assertEqual(differences(pristine, self.sandbox.shell), [])


if __name__ == "__main__":
    unittest.main()
