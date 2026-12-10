# Hardware keyboard verification

The iOS simulator namespace accepts `hardware-keyboard connect` and `hardware-keyboard disconnect`. The JSON result contains `hardwareKeyboardConnected` after idb accepts the setting. The command invalidates the selected simulator’s cached outline because keyboard presentation can move controls.

## Live results

The debug CLI ran on Xcode 27.2 with a focused UIKit text field. Each case exercised connect, disconnect, a second disconnect, and reconnect. The existing keyboard-state probe and full-screen captures confirmed visibility. The field retained its text and first-responder status throughout.

| Runtime | Simulator | Result |
| --- | --- | --- |
| iOS 27.2 | iPhone Duo, portrait cover and landscape inner display | Passed on both displays. A separate in-process disconnect showed the native keys. Folding back to the cover preserved them. |
| iPadOS 27.2 | iPad Air 11-inch (M4) | Passed |
| iOS 26.0 | iPhone 16 Pro | Passed |
| iPadOS 26.0 | iPad Air 11-inch (M3) | Passed |

In a separate test with a focused text editor on the Duo inner display, the first successful connect left the native keys visible. A disconnect followed by a connect hid the keys. The next disconnect showed them again. The initial hardware connection state was unknown.

Android and a shut-down simulator returned errors. The device checks used explicit UDIDs. iOS 18 and older Xcode toolchains remain unverified.
