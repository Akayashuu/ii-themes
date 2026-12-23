from pathlib import Path


class Vault:
    def __init__(self, folder):
        self.folder = Path(folder)

    def holds(self, name):
        return self._path(name).exists()

    def read(self, name):
        return self._path(name).read_text() if self.holds(name) else None

    def keep(self, name, content):
        self.folder.mkdir(parents=True, exist_ok=True)
        self._path(name).write_text(content)

    def forget(self, name):
        self._path(name).unlink(missing_ok=True)

    def _path(self, name):
        return self.folder / name


class PaintedFile:
    def __init__(self, vault, name, path, render):
        self.vault = vault
        self.original = f"{name}.original"
        self.painted = f"{name}.painted"
        self.path = Path(path)
        self.render = render

    def paint(self, palette):
        if not self.path.is_file():
            return False
        current = self.path.read_text()
        if current != self.vault.read(self.painted):
            self.vault.keep(self.original, current)
        rendered = self.render(self.vault.read(self.original), palette)
        self.vault.keep(self.painted, rendered)
        return self._write(current, rendered)

    def restore(self):
        painted = self.vault.read(self.painted)
        if painted is None:
            return False
        current = self.path.read_text() if self.path.is_file() else None
        ours = current == painted
        changed = ours and self._write(current, self.vault.read(self.original))
        self.vault.forget(self.painted)
        self.vault.forget(self.original)
        return changed

    def _write(self, current, content):
        if current != content:
            self.path.write_text(content)
        return current != content
