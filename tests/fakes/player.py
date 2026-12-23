import os
import sys

import dbus
import dbus.service
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib

ROOT = "org.mpris.MediaPlayer2"
PLAYER = f"{ROOT}.Player"
LENGTH = 200_000_000


def report(*words):
    with open(os.environ["FAKE_LOG"], "a") as log:
        print("player", *words, file=log)


class Player(dbus.service.Object):
    def __init__(self, bus):
        super().__init__(bus, "/org/mpris/MediaPlayer2")
        self.status = "Playing"

    def about(self, interface):
        if interface == ROOT:
            return {"Identity": "Fake", "CanRaise": True, "CanQuit": False, "HasTrackList": False, "DesktopEntry": "fake"}
        track = {
            "mpris:trackid": dbus.ObjectPath("/track/1"),
            "mpris:length": dbus.Int64(LENGTH),
            "xesam:title": "<b>Night</b> Drive",
            "xesam:artist": dbus.Array(["Low Tide"], signature="s"),
        }
        abilities = {f"Can{ability}": True for ability in ("GoNext", "GoPrevious", "Play", "Pause", "Seek", "Control")}
        return {
            "PlaybackStatus": self.status,
            "Rate": 1.0,
            "MinimumRate": 1.0,
            "MaximumRate": 1.0,
            "Volume": 1.0,
            "Shuffle": False,
            "LoopStatus": "None",
            "Position": dbus.Int64(0),
            "Metadata": dbus.Dictionary(track, signature="sv"),
            **abilities,
        }

    @dbus.service.method(dbus.PROPERTIES_IFACE, in_signature="ss", out_signature="v")
    def Get(self, interface, name):
        return self.about(interface)[name]

    @dbus.service.method(dbus.PROPERTIES_IFACE, in_signature="s", out_signature="a{sv}")
    def GetAll(self, interface):
        return self.about(interface)

    @dbus.service.method(dbus.PROPERTIES_IFACE, in_signature="ssv")
    def Set(self, interface, name, value):
        report("set", name, bool(value))

    @dbus.service.signal(dbus.PROPERTIES_IFACE, signature="sa{sv}as")
    def PropertiesChanged(self, interface, changed, invalidated):
        pass

    def become(self, status):
        self.status = status
        report(status)
        self.PropertiesChanged(PLAYER, {"PlaybackStatus": status}, [])

    @dbus.service.method(PLAYER)
    def PlayPause(self):
        self.become("Paused" if self.status == "Playing" else "Playing")

    @dbus.service.method(PLAYER)
    def Play(self):
        self.become("Playing")

    @dbus.service.method(PLAYER)
    def Pause(self):
        self.become("Paused")

    @dbus.service.method(PLAYER)
    def Next(self):
        report("next")

    @dbus.service.method(PLAYER)
    def Previous(self):
        report("previous")

    @dbus.service.method(PLAYER, in_signature="x")
    def Seek(self, offset):
        report("seek", round(offset / LENGTH, 1))

    @dbus.service.method(PLAYER, in_signature="ox")
    def SetPosition(self, track, position):
        report("seek", round(position / LENGTH, 1))

    @dbus.service.method(ROOT)
    def Raise(self):
        report("raise")


DBusGMainLoop(set_as_default=True)
bus = dbus.SessionBus()
name = dbus.service.BusName(f"{ROOT}.fake{sys.argv[1] if len(sys.argv) > 1 else ''}", bus)
player = Player(bus)
GLib.MainLoop().run()
