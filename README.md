<img src="Artwork/StayLit.png" alt="StayLit app icon" width="128" height="128">

# StayLit

StayLit is a macOS menu bar app that keeps your display on. While it is on, the display does not turn off from idling, so idling does not lead to the screen saver or the automatic lock. While it is off, your system settings apply as usual.

## Build and install

Build StayLit on macOS 13 or later with the Xcode Command Line Tools installed.

```sh
./build.sh
```

Quit any running copy of StayLit, drag `build/StayLit.app` to your Applications folder in Finder, and choose **Replace** if prompted. Open StayLit from that folder. Run the tests with `./test.sh`. The icons are drawn by code; `./scripts/make-icons.sh` regenerates them.

The build is ad hoc signed and **not notarized**. It needs no developer account, but a copy downloaded from elsewhere may be blocked by Gatekeeper, so build it yourself.

## Use

- **Click** the menu bar icon to turn StayLit on or off. An outlined display means off; a lit display with a sun means on.
- **Right-click** or **Control-click** to see the current state, the toggle, **Launch at Login**, and **Quit**.
- StayLit always starts off, including after a login launch.
- **Launch at Login** is off until you choose it. If macOS asks for approval, the item says so and opens Login Items in System Settings.

If you do not see the icon, your menu bar may be full. Click the `«` button that shows hidden menu bar items, then Command-drag StayLit to a visible position.

The interface is in English on every system language.

## How it works

While on, StayLit holds one IOKit power assertion, `PreventUserIdleDisplaySleep`. It releases it when you turn it off or quit, and macOS drops it if the process dies. You can see it with `pmset -g assertions`.

It does not change Energy, Lock Screen, password, or security settings, does not simulate input, needs no administrator rights or privacy permissions, and has no network access or telemetry. If the assertion cannot be created, StayLit stays off and shows the error.

## Limits

StayLit only prevents *idle* display sleep. These still apply:

- Closing the lid.
- Locking the screen yourself, including with a keyboard shortcut or hot corner.
- **Sleep** in the Apple menu, the power button, and low battery.
- Policies from a device management (MDM) profile may still lock the Mac.

The screen saver and automatic lock follow from the display not idling. This has not been verified by waiting out an idle timeout.

## License

[MIT](LICENSE) © 2026 sqncs studio LLC
