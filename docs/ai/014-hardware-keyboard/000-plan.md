# 014 — Simulator hardware keyboard

**Status** Implemented locally. See the [verification record](001-action.md).

## Purpose

A test with a focused text field needs to show the native keys before a rotation or fold. Sending the simulator window shortcut through guest HID left the keyboard in its original state.

## Decisions

- Expose explicit connect and disconnect actions under the iOS simulator namespace. They apply to the selected simulator and can be repeated.
- Report the hardware setting accepted by CoreSimulator. Use the existing keyboard-state probe separately to observe native keys. An unfocused field or keyboard tutorial can leave them hidden after a disconnect.
- Use the pinned idb API `FBSimulator.apply(.hardwareKeyboard(...))`. Check availability before the call and propagate errors.
- Invalidate cached element references after the keyboard changes the layout.

## Verification

Check both actions on a focused UIKit text field on Duo and iPad. Repeat on iOS 26 and check invalid arguments and unavailable targets.
