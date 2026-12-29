# Bonbil

A cute subscription reminder for the Mac menu bar. Bonbil keeps track of your music, movies, internet, AI and course subscriptions, and changes its face when a bill is due.

![Bonbil](design/pratinjau-bonbil.png)

- Reminders 14, 7, 3 or 1 days before, and on the due date
- English, Indonesian, Korean, Simplified Chinese and Japanese
- USD, IDR, KRW, CNY and JPY, without mixing or converting them
- No account, no server, no tracking: everything stays on your Mac

## Build

Requires macOS 14 or later and the Command Line Tools (Xcode is not needed).

```bash
./scripts/build-app.sh
```

The app is created at `build/Bonbil.app`.

## Test

```bash
swift test
```

The interface tests open real windows, so they only run when `SNAPSHOT_DIR` is set. See the comments in `Tests/BonbilTests`.

## Good to know

- Data: `~/Library/Application Support/Bonbil/` (`subscriptions.json` and `preferences.json`)
- Donation, GitHub and feedback links: `SupportLinks` in `Sources/Bonbil/Pages.swift`; empty links are hidden
- Mascot and icon: `./design/export.sh`, drawn in `design/mascot.py`

## License

The code is available under the [MIT License](LICENSE).

The Bonbil name, mascot and app icon are **not** covered by that license. All rights to them are reserved. This includes the images in `Resources/Mascot`, `Resources/AppIcon.icns`, the preview image in `design/`, and the mascot drawing in `design/mascot.py` and `design/export.py`.

You may use them unchanged to build and run Bonbil or to contribute to this project. If you publish your own version, please give it a different name, mascot and icon.
