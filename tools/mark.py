import sys
from pathlib import Path

from PIL import Image

source, target = sys.argv[1:]
logo = Image.open(source).convert("RGBA")
logo = logo.crop(logo.getbbox())
mark = Image.new("RGBA", logo.size, "white")
mark.putalpha(logo.convert("L"))
Path(target).parent.mkdir(parents=True, exist_ok=True)
mark.resize((128, 128), Image.LANCZOS).save(target)
