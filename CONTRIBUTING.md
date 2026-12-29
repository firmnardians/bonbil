# Contributing to Bonbil

Thank you for helping! Small fixes can go straight to a pull request. For a new feature, please open an issue first so we can agree on it.

## Set up

You need macOS 14 or later and the Command Line Tools with Swift 6 (`xcode-select --install`).

```bash
swift test
./scripts/build-app.sh
```

To try the app without touching your own subscriptions, quit Bonbil and run it with a separate data folder:

```bash
BONBIL_DATA_DIR=/tmp/bonbil-demo swift run Bonbil
```

Reminders are off when the app runs this way, because macOS only allows notifications from an app bundle.

## Things to know

- Code comments are written in Indonesian. Yours may be in English.
- Every text in the app lives in `Sources/SubscriptionCore/Strings.swift` and needs all five languages. If you are not sure about a translation, say so in the pull request.
- `README.md` is the main version. If you change it, update the translations too (`README.id.md`, `README.ja.md`, `README.ko.md`, `README.zh-CN.md`), or say in the pull request that they still need it.
- Write code comments, names, script messages and commit messages in English.
- Bonbil is made for everyone, so please avoid technical words in the interface. Use general examples such as "Music", not brand names.
- Bonbil stays offline: no accounts, analytics or network requests.
- `@ViewState` is `@State` under another name. It lets the project build without Xcode.
- Use a plain `VStack` for lists of subscriptions. With `LazyVStack`, a card can show old data after it moves to another section.

## Interface tests

These open real windows, so they only run when you ask for them:

```bash
SNAPSHOT_DIR=/tmp/bonbil-shots swift test --filter SnapshotTests
SNAPSHOT_DIR=/tmp/bonbil-shots swift test --filter RefreshTests
```

If you changed how the app looks, run `./design/screenshots.sh` to update the README images.

## Releasing (maintainers)

1. Set the version in `Resources/Info.plist` and describe it in `CHANGELOG.md`.
2. Push a tag with the same version, for example `v1.0.0`.

GitHub Actions then tests the app, builds `Bonbil.dmg` and publishes the release.

## License

By contributing, you agree that your code is published under the [MIT License](LICENSE).
