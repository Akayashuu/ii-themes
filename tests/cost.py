#!/usr/bin/env -S python3 -B
import argparse
import json
import os
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor
from contextlib import contextmanager
from itertools import chain
from pathlib import Path
from typing import NamedTuple

from sandbox import ENGLISH, ROOT, Sandbox, headless_compositor
from scenario import LONELY_BUS

LANES = 6
WARM_UP = 6
ARRIVAL = 12
OPENING = 2
CLOSING = 1
MEASURE = 5
BUDGET = 15
OPEN_PANEL_BUDGET = 25
TICKS = os.sysconf("SC_CLK_TCK")
PANELS = {
    "sidebar": "sidebarRight toggle",
    "assistant": "sidebarLeft toggle",
    "search": "search toggle",
    "player": "mediaControls toggle",
    "session": "session toggle",
    "keyboard": "osk toggle",
    "cheatsheet": "cheatsheet toggle",
    "wallpapers": "wallpaperSelector toggle",
}
LOCK = "lock activate"


class Cost(NamedTuple):
    subject: str
    arrival: float
    share: float
    budget: float

    @property
    def excessive(self):
        return self.share > self.budget


class Shell:
    def __init__(self, sandbox, process):
        self.sandbox = sandbox
        self.process = process

    def seconds_spent(self):
        fields = Path(f"/proc/{self.process.pid}/stat").read_text().rpartition(")")[2].split()
        return (int(fields[11]) + int(fields[12])) / TICKS

    def spent_during(self, span):
        begun, before = time.monotonic(), self.seconds_spent()
        time.sleep(span)
        return self.seconds_spent() - before, time.monotonic() - begun

    def cost_of(self, subject, change, arrival, budget):
        before = self.seconds_spent()
        begun = time.monotonic()
        change()
        time.sleep(arrival)
        arriving, elapsed = self.seconds_spent() - before, time.monotonic() - begun
        spent, span = self.spent_during(MEASURE)
        pace = spent / span
        return Cost(subject, max(0, arriving - pace * elapsed), 100 * pace, budget)

    def wear(self, theme):
        self.sandbox.write_config({"theme": theme, "machines": []})

    def call(self, order):
        self.sandbox.run("qs", "-p", str(self.sandbox.shell), "ipc", "call", *order.split())

    def cost_of_theme(self, theme, budget):
        return self.cost_of(theme, lambda: self.wear(theme), ARRIVAL, budget)

    def cost_of_panel(self, subject, order):
        return self.cost_of(subject, lambda: self.call(order), OPENING, OPEN_PANEL_BUDGET)


def every_theme():
    return sorted(path.parent.name for path in ROOT.glob("kit/themes/*/theme.json"))


def stand_the_bar(sandbox):
    settings = sandbox.home / "config" / "illogical-impulse" / "config.json"
    settings.parent.mkdir(parents=True, exist_ok=True)
    settings.write_text(json.dumps({"bar": {"vertical": True}}))


@contextmanager
def lonely_bus():
    bus = subprocess.Popen(["dbus-daemon", f"--config-file={LONELY_BUS}", "--print-address", "--nofork"], stdout=subprocess.PIPE, text=True)
    try:
        yield bus.stdout.readline().strip()
    finally:
        bus.terminate()
        bus.wait()


@contextmanager
def running_shell(vertical):
    with headless_compositor() as display, lonely_bus() as address, tempfile.TemporaryDirectory(prefix="iim-", ignore_cleanup_errors=True) as folder:
        sandbox = Sandbox(folder, ENGLISH)
        sandbox.environment.update(display, DBUS_SESSION_BUS_ADDRESS=address)
        sandbox.copy_shell()
        sandbox.kit("apply")
        sandbox.write_config({"theme": "shell", "machines": []})
        if vertical:
            stand_the_bar(sandbox)
        process = subprocess.Popen(["qs", "-p", sandbox.shell], env=sandbox.environment, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        try:
            time.sleep(WARM_UP)
            yield Shell(sandbox, process)
        finally:
            process.terminate()
            process.wait()


def measure_themes(themes, options):
    with running_shell(options.vertical) as shell:
        return [shell.cost_of_theme(theme, options.budget) for theme in themes]


def measure_panels(themes, options):
    costs = []
    with running_shell(options.vertical) as shell:
        for theme in themes:
            costs.append(shell.cost_of_theme(theme, options.budget))
            for panel, order in PANELS.items():
                costs.append(shell.cost_of_panel(f"{theme} {panel}", order))
                shell.call(order)
                time.sleep(CLOSING)
        costs.append(shell.cost_of_panel(f"{theme} lock", LOCK))
    return costs


def main():
    parser = argparse.ArgumentParser(description="Measures the processor time of the shell under each theme: the seconds spent when it arrives, then its share of a core.")
    parser.add_argument("themes", nargs="*", metavar="theme", help="all of them by default")
    parser.add_argument("--panels", action="store_true", help="also open each panel in turn")
    parser.add_argument("--vertical", action="store_true", help="with the vertical bar")
    parser.add_argument("--budget", type=float, default=BUDGET, help="share of a core a theme may use, in percent (an open panel may use %d)" % OPEN_PANEL_BUDGET)
    options = parser.parse_args()
    themes = options.themes or every_theme()
    lanes = [themes[start::LANES] for start in range(min(LANES, len(themes)))]
    measure = measure_panels if options.panels else measure_themes
    with ThreadPoolExecutor(LANES) as pool:
        costs = list(chain.from_iterable(pool.map(lambda lane: measure(lane, options), lanes)))
    print(f"{'':28}{'arrival':>9}{'share':>10}")
    for cost in sorted(costs, key=lambda cost: -cost.share):
        print(f"{cost.subject:28}{cost.arrival:7.2f} s{cost.share:8.1f} %{'  over budget' if cost.excessive else ''}")
    return int(any(cost.excessive for cost in costs))


if __name__ == "__main__":
    sys.exit(main())
