import hashlib
import json
import os
import shutil
import tempfile
from pathlib import Path

from pictures import Picture, kitty_animation, looped
from tones import contrast, luminance, veiled

SOURCES = ("core", "themes", "shaders", "wallpaper")
TINTS = [step / 50 for step in range(36, 50)]
WASHED_CONTRAST = 2.2
STRAY_SHARE = 0.004
POSTCARD = 1977
PACE = 100


def fingerprint(kit, order):
    digest = hashlib.sha1(json.dumps([order["theme"], order["sheet"], order["frame"]], sort_keys=True).encode())
    for source in sorted(path for folder in SOURCES for path in (kit / folder).rglob("*") if path.suffix in (".qml", ".js", ".qsb")):
        digest.update(source.read_bytes())
    return digest.hexdigest()[:12]


def outermost(tones, background):
    away = sorted(tones, key=lambda tone: contrast(tone, background), reverse=True)
    allowance = sum(tones.values()) * STRAY_SHARE
    for tone in away:
        allowance -= tones[tone]
        if allowance < 0:
            return tone
    return background


def veil(tones, background):
    dark = luminance(background) < 0.18
    side = {tone: count if (luminance(tone) > luminance(background)) == dark else 0 for tone, count in tones.items()}
    tone = outermost(side, background)
    for tint in TINTS:
        ground = veiled(tone, background, tint)
        if contrast(ground, background) <= WASHED_CONTRAST:
            break
    return tint, ground


def caption(order):
    def coloured(text, tone):
        red, green, blue = (int(tone[-6:][start:start + 2], 16) for start in (0, 2, 4))
        return f"\033[38;2;{red};{green};{blue}m{text}\033[0m"

    swatch = "".join(coloured("▄▄▄", tone) for tone in order["frame"])
    title = coloured(order["theme"]["title"], order["sheet"]["onBackground"])
    return f"\n{swatch} \033[1m{title}".encode()


class Scenery:
    def __init__(self, shelf, darkroom, kit, order):
        name = f"{order['theme']['name']}-{fingerprint(kit, order)}"
        self.order = order
        self.shelf = Path(shelf)
        self.folder = self.shelf / name
        self.shots = Path(darkroom) / name
        self.current = self.shelf / "current"

    @property
    def missing(self):
        return not self.folder.is_dir()

    def request(self):
        shutil.rmtree(self.shots, ignore_errors=True)
        self.shots.mkdir(parents=True)
        return self.shots

    def prepare(self):
        if self.missing and (self.shots / "landscape.ppm").is_file():
            self._develop()
        if not self.missing:
            self._choose()

    def dress(self, palette):
        return palette if self.missing else {**palette, "ground": self._facts()["ground"]}

    def furniture(self):
        if self.missing:
            return ""
        return (
            f"background_image {self.folder / 'landscape.png'}\nbackground_image_layout cscaled\n"
            f"background_image_linear no\nbackground_tint {self._facts()['tint']}\n"
        )

    def _facts(self):
        return json.loads((self.folder / "facts.json").read_text())

    def _develop(self):
        landscape = Picture.read(self.shots / "landscape.ppm")
        poses = [Picture.read(path) for path in sorted(self.shots.glob("[0-9]*.ppm"))]
        tint, ground = veil(landscape.tones(), self.order["sheet"]["background"])
        self.shelf.mkdir(parents=True, exist_ok=True)
        draft = Path(tempfile.mkdtemp(dir=self.shelf, prefix=".draft-"))
        (draft / "landscape.png").write_bytes(landscape.as_png())
        (draft / "greeting").write_bytes(kitty_animation(looped(poses), POSTCARD, PACE) + caption(self.order))
        (draft / "facts.json").write_text(json.dumps({"tint": tint, "ground": ground}))
        for former in self.shelf.glob(f"{self.order['theme']['name']}-*"):
            shutil.rmtree(former)
        draft.rename(self.folder)
        shutil.rmtree(self.shots)

    def _choose(self):
        draft = self.shelf / ".current"
        draft.unlink(missing_ok=True)
        draft.symlink_to(self.folder.name)
        os.replace(draft, self.current)
