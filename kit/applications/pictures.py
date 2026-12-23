import base64
import struct
import zlib
from collections import Counter
from dataclasses import dataclass

THRESHOLDS = ((0, 8, 2, 10), (12, 4, 14, 6), (3, 11, 1, 9), (15, 7, 13, 5))
CHUNK = 4096


@dataclass(frozen=True)
class Picture:
    width: int
    height: int
    pixels: bytes

    @classmethod
    def read(cls, path):
        kind, size, depth, pixels = path.read_bytes().split(b"\n", 3)
        width, height = map(int, size.split())
        if (kind, depth, len(pixels)) != (b"P6", b"255", width * height * 3):
            raise ValueError(f"{path} is not a plain picture")
        return cls(width, height, pixels)

    @property
    def stride(self):
        return self.width * 3

    def row(self, line):
        return self.pixels[line * self.stride:(line + 1) * self.stride]

    def tones(self):
        channels = (self.pixels[start::3] for start in range(3))
        return {f"#{red:02x}{green:02x}{blue:02x}": count for (red, green, blue), count in Counter(zip(*channels)).items()}

    def as_png(self):
        def block(name, content):
            return struct.pack(">I", len(content)) + name + content + struct.pack(">I", zlib.crc32(name + content))

        header = struct.pack(">IIBBBBB", self.width, self.height, 8, 2, 0, 0, 0)
        rows = b"".join(b"\0" + self.row(line) for line in range(self.height))
        return b"\x89PNG\r\n\x1a\n" + block(b"IHDR", header) + block(b"IDAT", zlib.compress(rows, 9)) + block(b"IEND", b"")

    def dissolved(self, other, progress, grain=3):
        rows = []
        for line in range(self.height):
            mine, theirs = self.row(line), other.row(line)
            thresholds = THRESHOLDS[line // grain % 4]
            rows += (
                (theirs if thresholds[place % 4] < progress * 16 else mine)[place * grain * 3:(place + 1) * grain * 3]
                for place in range(-(-self.width // grain))
            )
        return Picture(self.width, self.height, b"".join(rows))


def looped(poses, overlap=8):
    if len(poses) <= overlap * 2:
        return poses[:1]
    start = len(poses) - overlap
    seam = [poses[start + step].dissolved(poses[step], (step + 1) / (overlap + 1)) for step in range(overlap)]
    return seam + poses[overlap:start]


def spoken(keys, content=b""):
    encoded = base64.standard_b64encode(content)
    chunks = [encoded[start:start + CHUNK] for start in range(0, len(encoded), CHUNK)] or [b""]
    action = keys.split(",")[0]
    return b"".join(
        b"\033_G%s,q=2,m=%d;%s\033\\" % ((keys if index == 0 else action).encode(), index < len(chunks) - 1, chunk)
        for index, chunk in enumerate(chunks)
    )


def kitty_animation(poses, identifier, pace):
    first, *others = poses
    size = f"f=24,o=z,s={first.width},v={first.height},i={identifier}"
    message = spoken(f"a=T,{size}", zlib.compress(first.pixels, 9))
    if others:
        message += b"".join(spoken(f"a=f,{size},z={pace}", zlib.compress(pose.pixels, 9)) for pose in others)
        message += spoken(f"a=a,i={identifier},r=1,z={pace}") + spoken(f"a=a,i={identifier},s=3,v=1")
    return message
