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

- Every text in the app lives in `Sources/SubscriptionCore/Strings.swift` and needs all five languages. If you are not sure about a translation, say so in the pull request.
- `README.md` is the main version. If you change it, update the translations too (`README.id.md`, `README.ja.md`, `README.ko.md`, `README.zh-CN.md`), or say in the pull request that they still need it.
- Write code comments, names, script messages and commit messages in English.
- Bonbil is made for everyone, so please avoid technical words in the interface. Use general examples such as "Music", not brand names.
- Bonbil only connects to GitHub, to look for updates. No accounts, analytics or other network requests.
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

1. Set the version in `Resources/Info.plist` and describe it in `CHANGELOG.md`. Add the changes that people notice to `whatsNew` in `Strings.swift`: Bonbil shows them once after the update.
2. Push a tag with the same version, for example `v1.2.0`.

GitHub Actions then tests the app, builds `Bonbil.dmg`, signs the update and publishes the release. Installed copies of Bonbil read `appcast.xml` from the newest release.

### Update key (once)

Bonbil only installs updates that are signed with one private key. Keep it secret, and keep a copy in a password manager: without it, nobody can update from inside the app any more.

1. Run `swift package resolve`, then `.build/artifacts/sparkle/Sparkle/bin/generate_keys --account bonbil`. The private key is stored in your Keychain and the public key is shown.
2. Check that the public key is the `SUPublicEDKey` in `Resources/Info.plist`.
3. Export the private key with `generate_keys --account bonbil -x <file>`. Add its content as the repository secret `SPARKLE_PRIVATE_KEY` (**Settings → Secrets and variables → Actions**), then delete the file.

A fork needs its own key and `SUFeedURL`. Without `SUPublicEDKey`, Bonbil works but never looks for updates.

## License

By contributing, you agree that your code is published under the [PolyForm Noncommercial License 1.0.0](LICENSE), and that Molabi Lab, the owner of this repository, may also offer it under other terms, including commercial ones.
