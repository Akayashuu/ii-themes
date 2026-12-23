import re

from tones import channels, digits, legible, readable, terminal_colours

FUZZEL_ROLES = {
    "background": "background",
    "text": "onBackground",
    "prompt": "primary",
    "placeholder": "outline",
    "input": "onBackground",
    "selection": "surfaceVariant",
    "selection-text": "onSurface",
    "border": "outlineVariant",
    "match": "primary",
    "selection-match": "primary",
    "counter": "outline",
}
GTK_ROLES = {
    "accent_color": "primary",
    "accent_bg_color": "primary",
    "accent_fg_color": "onPrimary",
    "accent_hover_color": "primary",
    "accent_active_color": "primary",
    "accent_vibrant_hover_color": "primary",
    "accent_vibrant_active_color": "primary",
    "destructive_color": "error",
    "destructive_bg_color": "errorContainer",
    "destructive_fg_color": "onErrorContainer",
    "success_color": "success",
    "success_bg_color": "successContainer",
    "success_fg_color": "onSuccessContainer",
    "window_bg_color": "background",
    "window_fg_color": "onBackground",
    "view_bg_color": "background",
    "view_fg_color": "onBackground",
    "overview_bg_color": "background",
    "overview_fg_color": "onBackground",
    "headerbar_bg_color": "surfaceContainerLow",
    "headerbar_backdrop_color": "surfaceContainerLow",
    "headerbar_fg_color": "onSurface",
    "sidebar_bg_color": "surfaceContainerLow",
    "sidebar_fg_color": "onSurface",
    "sidebar_row_active_bg_color": "secondaryContainer",
    "sidebar_row_active_fg_color": "onSecondaryContainer",
    "secondary_sidebar_bg_color": "surfaceContainerLow",
    "secondary_sidebar_backdrop_color": "surfaceContainerLow",
    "secondary_sidebar_fg_color": "onSurfaceVariant",
    "card_bg_color": "surfaceContainer",
    "card_fg_color": "onSurface",
    "popover_bg_color": "surfaceContainer",
    "popover_fg_color": "onSurface",
    "dialog_bg_color": "surfaceContainer",
    "dialog_fg_color": "onSurface",
}
FUZZEL_LINE = re.compile(r"^(\s*([\w-]+)\s*=\s*)[0-9a-fA-F]{6}([0-9a-fA-F]{2})", re.MULTILINE)
GTK_LINE = re.compile(r"(@define-color\s+(\w+)\s+)(#[0-9a-fA-F]{6}\b|rgba\(\s*\d+\s*,\s*\d+\s*,\s*\d+\s*,)")
TEMPLATE_PLACE = re.compile(r"\$(\w+) #")


def fuzzel(original, palette):
    def recoloured(line):
        role = FUZZEL_ROLES.get(line[2])
        return f"{line[1]}{digits(palette[role])}{line[3]}" if role else line[0]

    return FUZZEL_LINE.sub(recoloured, original)


def gtk(original, palette):
    def recoloured(line):
        role = GTK_ROLES.get(line[2])
        if not role:
            return line[0]
        if line[3].startswith("#"):
            return f"{line[1]}#{digits(palette[role])}"
        return f"{line[1]}rgba({', '.join(str(round(channel * 255)) for channel in channels(palette[role]))},"

    return GTK_LINE.sub(recoloured, original)


def terminal(template, complement=lambda palette: ""):
    def rendered(_, palette):
        colours = {**palette, **terminal_colours(palette)}
        return TEMPLATE_PLACE.sub(lambda place: digits(colours[place[1]]), template.read_text()).replace("$alpha", "100") + complement(palette)

    return rendered


def kitty_furniture(palette):
    ground = palette["background"]
    return "".join(f"{option} {value}\n" for option, value in {
        "cursor_trail_color": palette["primary"],
        "url_color": palette["primary"],
        "active_border_color": palette["primary"],
        "inactive_border_color": palette["outlineVariant"],
        "tab_bar_style": "powerline",
        "active_tab_background": palette["primary"],
        "active_tab_foreground": legible(palette["primary"], palette),
        "inactive_tab_background": palette["surfaceContainer"],
        "inactive_tab_foreground": readable(palette["onSurfaceVariant"], palette["surfaceContainer"], 4.5),
        "tab_bar_background": ground,
    }.items())
