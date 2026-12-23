import os
import shutil
import tempfile
from pathlib import Path


def read_text(path):
    return Path(path).read_bytes().decode("utf-8", "surrogateescape")


def write_text(path, content):
    target = Path(path).resolve()
    descriptor, draft = tempfile.mkstemp(dir=target.parent, prefix=f".{target.name}.")
    try:
        with open(descriptor, "wb") as file:
            file.write(content.encode("utf-8", "surrogateescape"))
        if target.exists():
            shutil.copymode(target, draft)
        os.replace(draft, target)
    except BaseException:
        os.unlink(draft)
        raise


class Vault:
    def __init__(self, folder):
        self.folder = Path(folder)

    def holds(self, name):
        return self._path(name).exists()

    def read(self, name):
        return read_text(self._path(name)) if self.holds(name) else None

    def keep(self, name, content):
        self.folder.mkdir(parents=True, exist_ok=True)
        write_text(self._path(name), content)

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
        current = read_text(self.path)
        if current != self.vault.read(self.painted):
            self.vault.keep(self.original, current)
        rendered = self.render(self.vault.read(self.original), palette)
        self.vault.keep(self.painted, rendered)
        return self._write(current, rendered)

    def restore(self):
        painted = self.vault.read(self.painted)
        if painted is None:
            return False
        current = read_text(self.path) if self.path.is_file() else None
        ours = current == painted
        changed = ours and self._write(current, self.vault.read(self.original))
        self.vault.forget(self.painted)
        self.vault.forget(self.original)
        return changed

    def _write(self, current, content):
        if current != content:
            write_text(self.path, content)
        return current != content


class OwnFile:
    def __init__(self, vault, name, path, content):
        self.vault = vault
        self.mark = f"{name}.painted"
        self.path = Path(path)
        self.content = content

    def paint(self, _):
        if not self.path.parent.is_dir() or (self.path.exists() and not self._ours()):
            return
        self.vault.keep(self.mark, self.content)
        write_text(self.path, self.content)

    def restore(self):
        if self._ours():
            self.path.unlink()
        self.vault.forget(self.mark)

    def _ours(self):
        return self.path.is_file() and read_text(self.path) == self.vault.read(self.mark)
