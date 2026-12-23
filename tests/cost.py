#!/usr/bin/env -S python3 -B
import argparse
import json
import os
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from sandbox import ENGLISH, ROOT, Sandbox, headless_compositor
from scenario import LONELY_BUS

LANES = 5
WARM_UP = 6
SETTLING = 4
MEASURE = 4
BUDGET = 15
TICKS = os.sysconf("SC_CLK_TCK")


def every_theme():
    return sorted(path.parent.name for path in ROOT.glob("kit/themes/*/theme.json"))


def seconds_spent(process):
    fields = Path(f"/proc/{process.pid}/stat").read_text().rpartition(")")[2].split()
    return (int(fields[11]) + int(fields[12])) / TICKS


def share_of_a_core(process):
    begun, before = time.monotonic(), seconds_spent(process)
    time.sleep(MEASURE)
    return 100 * (seconds_spent(process) - before) / (time.monotonic() - begun)


def stand_the_bar(sandbox):
    settings = sandbox.home / "config" / "illogical-impulse" / "config.json"
    settings.parent.mkdir(parents=True, exist_ok=True)
    settings.write_text(json.dumps({"bar": {"vertical": True}}))


def open_bus():
    bus = subprocess.Popen(["dbus-daemon", f"--config-file={LONELY_BUS}", "--print-address", "--nofork"], stdout=subprocess.PIPE, text=True)
    return bus, bus.stdout.readline().strip()


def measure(themes, vertical):
    costs = {}
    with headless_compositor() as display, tempfile.TemporaryDirectory(prefix="iim-", ignore_cleanup_errors=True) as folder:
        sandbox = Sandbox(folder, ENGLISH)
        bus, address = open_bus()
        sandbox.environment.update(display, DBUS_SESSION_BUS_ADDRESS=address)
        sandbox.copy_shell()
        sandbox.kit("apply")
        if vertical:
            stand_the_bar(sandbox)
        shell = subprocess.Popen(["qs", "-p", sandbox.shell], env=sandbox.environment, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        try:
            time.sleep(WARM_UP)
            for theme in themes:
                sandbox.write_config({"theme": theme, "machines": []})
                time.sleep(SETTLING)
                costs[theme] = share_of_a_core(shell)
        finally:
            shell.terminate()
            shell.wait()
            bus.terminate()
            bus.wait()
    return costs


def main():
    parser = argparse.ArgumentParser(description="Measures the processor share of the shell under each theme.")
    parser.add_argument("themes", nargs="*", metavar="theme", help="all of them by default")
    parser.add_argument("--vertical", action="store_true", help="with the vertical bar")
    parser.add_argument("--budget", type=float, default=BUDGET, help="share of a core a theme may use, in percent")
    options = parser.parse_args()
    themes = options.themes or every_theme()
    lanes = [themes[start::LANES] for start in range(min(LANES, len(themes)))]
    with ThreadPoolExecutor(LANES) as pool:
        measured = pool.map(lambda lane: measure(lane, options.vertical), lanes)
        costs = {theme: cost for lane in measured for theme, cost in lane.items()}
    for theme, cost in sorted(costs.items(), key=lambda entry: -entry[1]):
        print(f"{theme:24}{cost:6.1f} %{'  over budget' if cost > options.budget else ''}")
    return 1 if max(costs.values()) > options.budget else 0


if __name__ == "__main__":
    sys.exit(main())
