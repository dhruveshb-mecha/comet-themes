#!/usr/bin/env python3
"""Simulate a one-finger swipe on a virtual touchscreen: fakeswipe.py x1 y1 x2 y2 [ms]"""
import sys, time
from evdev import UInput, AbsInfo, ecodes as e
x1, y1, x2, y2 = map(int, sys.argv[1:5]); ms = int(sys.argv[5]) if len(sys.argv) > 5 else 300
caps = {e.EV_KEY: [e.BTN_TOUCH],
        e.EV_ABS: [(e.ABS_MT_SLOT, AbsInfo(0, 0, 9, 0, 0, 0)), (e.ABS_MT_TRACKING_ID, AbsInfo(0, 0, 65535, 0, 0, 0)),
                   (e.ABS_MT_POSITION_X, AbsInfo(0, 0, 1079, 0, 0, 0)), (e.ABS_MT_POSITION_Y, AbsInfo(0, 0, 1239, 0, 0, 0)),
                   (e.ABS_X, AbsInfo(0, 0, 1079, 0, 0, 0)), (e.ABS_Y, AbsInfo(0, 0, 1239, 0, 0, 0))]}
ui = UInput(caps, name="test-touch", input_props=[e.INPUT_PROP_DIRECT])
time.sleep(2.5)  # give the compositor time to pick up the new device
def pos(x, y):
    ui.write(e.EV_ABS, e.ABS_MT_POSITION_X, x); ui.write(e.EV_ABS, e.ABS_MT_POSITION_Y, y)
    ui.write(e.EV_ABS, e.ABS_X, x); ui.write(e.EV_ABS, e.ABS_Y, y); ui.syn()
ui.write(e.EV_ABS, e.ABS_MT_SLOT, 0); ui.write(e.EV_ABS, e.ABS_MT_TRACKING_ID, 1); ui.write(e.EV_KEY, e.BTN_TOUCH, 1); pos(x1, y1)
n = max(2, ms // 10)
for i in range(1, n + 1):
    t = i / n; pos(int(x1 + (x2 - x1) * t), int(y1 + (y2 - y1) * t)); time.sleep(ms / 1000 / n)
ui.write(e.EV_ABS, e.ABS_MT_TRACKING_ID, -1); ui.write(e.EV_KEY, e.BTN_TOUCH, 0); ui.syn()
time.sleep(0.3); ui.close()
