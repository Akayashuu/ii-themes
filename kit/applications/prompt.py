import json
from dataclasses import dataclass

from tones import DIM_CONTRAST, PLAIN_CONTRAST, legible, readable

VISIBLE_CONTRAST = 1.5
EDGES = {
    "dither": ("░▒▓", "▓▒░"),
    "pills": ("\ue0b6", "\ue0b4"),
    "arrows": ("\ue0b2", "\ue0b0"),
    "slants": ("\ue0ba", "\ue0bc"),
    "flames": ("\ue0c2", "\ue0c0"),
    "pixels": ("\ue0c7", "\ue0c6"),
    "blocks": ("▐", "▌"),
}
OUTLINES = {"brackets": ("[", "]"), "plain": ("", "")}
SPECIAL = str.maketrans({character: f"\\{character}" for character in "[]()$\\"})


def literal(text):
    return text.translate(SPECIAL)


@dataclass(frozen=True)
class Segment:
    ink: str
    edges: tuple[str, str]
    filled: bool
    text: str

    @classmethod
    def drawn(cls, edge, ink, palette):
        ground = palette.get("ground", palette["background"])
        if edge in OUTLINES:
            tone = readable(ink, ground, PLAIN_CONTRAST)
            return cls(tone, OUTLINES[edge], False, tone)
        tone = readable(ink, ground, VISIBLE_CONTRAST)
        return cls(tone, EDGES.get(edge, EDGES["dither"]), True, legible(tone, palette))

    def around(self, content):
        opening, closing = (f"[{literal(edge)}](fg:{self.ink})" if edge else "" for edge in self.edges)
        body = f"[ {content} ](bold fg:{self.text} bg:{self.ink})" if self.filled else f"[{content}](bold fg:{self.text})"
        return f"{opening}{body}{closing} "


def tables(prompt, palette):
    ground = palette.get("ground", palette["background"])
    inks = prompt["inks"] or [palette["primary"]]

    def segment(index):
        return Segment.drawn(prompt["edge"], inks[index % len(inks)], palette)

    def bold(tone):
        return f"bold fg:{readable(tone, ground, PLAIN_CONTRAST)}"

    quiet = f"fg:{readable(palette['outline'], ground, DIM_CONTRAST)}"
    above, below = (f"[{corner}]({quiet}) " for corner in ("╭─", "╰─")) if prompt["linked"] else ("", "")
    return {
        "": {
            "add_newline": True,
            "format": f"{above}$username$hostname$directory$git_branch$git_state$git_status$cmd_duration$status\n{below}$character",
        },
        "username": {"format": "[$user]($style) ", "style_user": bold(palette["primary"]), "style_root": bold(palette["error"])},
        "hostname": {"format": "[@$hostname]($style) ", "style": bold(palette["primary"])},
        "directory": {
            "format": segment(0).around("$path$read_only"),
            "home_symbol": "~",
            "read_only": " \uf023",
            "truncation_length": 3,
            "truncation_symbol": "…/",
        },
        "git_branch": {"format": segment(1).around("$symbol$branch"), "symbol": "\ue0a0 ", "truncation_length": 32},
        "git_state": {"format": "[$state $progress_current/$progress_total]($style) ", "style": bold(palette["error"])},
        "git_status": {"format": "([$all_status$ahead_behind]($style) )", "style": bold(palette["primary"])},
        "cmd_duration": {"format": f"[$duration]({quiet}) ", "min_time": 2000},
        "status": {"disabled": False, "format": f"[{literal(prompt['trouble'])} $status]($style) ", "style": bold(palette["error"])},
        "character": {
            "success_symbol": f"[{literal(prompt['glyph'])}]({bold(palette['primary'])})",
            "error_symbol": f"[{literal(prompt['trouble'])}]({bold(palette['error'])})",
        },
        "package": {"disabled": True},
    }


def starship(prompt):
    def rendered(_, palette):
        return "\n".join(
            (f"[{name}]\n" if name else "") + "".join(f"{key} = {json.dumps(value, ensure_ascii=False)}\n" for key, value in table.items())
            for name, table in tables(prompt, palette).items()
        )

    return rendered
