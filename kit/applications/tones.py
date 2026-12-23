import colorsys

FAMILY_REACH = 0.08
QUIET = 0.25
DIM_CONTRAST = 4.5
PLAIN_CONTRAST = 5.5
BRIGHT_CONTRAST = 8
HUES = {"red": 0.0, "green": 0.36, "yellow": 0.12, "blue": 0.6, "magenta": 0.84, "cyan": 0.5}


def digits(colour):
    return colour.lstrip("#")[-6:].lower()


def channels(colour):
    value = digits(colour)
    return tuple(int(value[start:start + 2], 16) / 255 for start in (0, 2, 4))


def written(red, green, blue):
    return "#" + "".join(f"{round(min(1, max(0, channel)) * 255):02x}" for channel in (red, green, blue))


def blend(base, tone, strength):
    return written(*(start + (end - start) * strength for start, end in zip(channels(base), channels(tone))))


def lit(colour):
    return [channel / 12.92 if channel <= 0.04045 else ((channel + 0.055) / 1.055) ** 2.4 for channel in channels(colour)]


def shone(*light):
    return written(*(channel * 12.92 if channel <= 0.0031308 else 1.055 * channel ** (1 / 2.4) - 0.055 for channel in light))


def veiled(tone, veil, strength):
    return shone(*(under + (over - under) * strength for under, over in zip(lit(tone), lit(veil))))


def luminance(colour):
    red, green, blue = lit(colour)
    return 0.2126 * red + 0.7152 * green + 0.0722 * blue


def contrast(one, other):
    lighter, darker = sorted((luminance(one), luminance(other)), reverse=True)
    return (lighter + 0.05) / (darker + 0.05)


def readable(colour, background, wanted):
    end = "#ffffff" if luminance(background) < 0.18 else "#000000"
    steps = (blend(colour, end, step / 20) for step in range(21))
    return next((step for step in steps if contrast(step, background) >= wanted), end)


def legible(ground, palette):
    ink = max((palette["background"], palette["onBackground"]), key=lambda tone: contrast(tone, ground))
    return readable(ink, ground, DIM_CONTRAST)


def hue_distance(one, other):
    gap = abs(one - other) % 1
    return min(gap, 1 - gap)


def terminal_colours(palette):
    background, ink = palette["background"], palette["onBackground"]
    ground = palette.get("ground", background)
    accents = [colorsys.rgb_to_hls(*channels(palette[name])) for name in ("error", "success", "primary")]
    liveliness = 0.4 + 0.4 * accents[-1][2]
    vivid = [accent for accent in accents if accent[2] > QUIET]

    def tint(name):
        usual = HUES[name]
        hue, _, saturation = min(vivid, key=lambda accent: hue_distance(accent[0], usual), default=(usual, 0, 0))
        if hue_distance(hue, usual) > FAMILY_REACH:
            hue, saturation = usual, liveliness
        return written(*colorsys.hls_to_rgb(hue, 0.5, saturation))

    tints = [tint(name) for name in HUES]
    ordered = [
        background,
        *(readable(tone, ground, PLAIN_CONTRAST) for tone in tints),
        readable(blend(background, ink, 0.9), ground, BRIGHT_CONTRAST),
        readable(blend(background, ink, 0.5), ground, DIM_CONTRAST),
        *(readable(tone, ground, BRIGHT_CONTRAST) for tone in tints),
        ink,
    ]
    return {f"term{index}": colour for index, colour in enumerate(ordered)}
