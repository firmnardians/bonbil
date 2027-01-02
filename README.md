<p align="center">
  <img src="Resources/Mascot/mascot-happy-orange.png" alt="Bonbil, a smiling orange paper receipt" width="150">
</p>

<h1 align="center">Bonbil</h1>

<p align="center">
  <strong>A cute subscription reminder for your Mac menu bar.</strong><br>
  See what is due, get reminded in time, and keep everything on your own Mac.
</p>

<p align="center">
  <strong>English</strong>
  &nbsp;·&nbsp;
  <a href="README.id.md">Bahasa Indonesia</a>
  &nbsp;·&nbsp;
  <a href="README.ja.md">日本語</a>
  &nbsp;·&nbsp;
  <a href="README.ko.md">한국어</a>
  &nbsp;·&nbsp;
  <a href="README.zh-CN.md">简体中文</a>
</p>

<p align="center">
  <a href="https://github.com/molabi-lab/bonbil/releases/latest/download/Bonbil.dmg"><img src="docs/images/download.png" alt="Download for Mac" width="260"></a>
  <br><a href="https://molabi-lab.pages.dev/apps/bonbil/"><strong>Visit the Bonbil website</strong></a>
</p>

<p align="center">
  Free, with public source code &nbsp;·&nbsp; macOS 14 or later &nbsp;·&nbsp; Apple silicon and Intel
</p>

<p align="center">
  <a href="#install">Install</a>
  &nbsp;·&nbsp;
  <a href="https://github.com/molabi-lab/bonbil/releases">All releases</a>
  &nbsp;·&nbsp;
  <a href="CHANGELOG.md">Changelog</a>
  &nbsp;·&nbsp;
  <a href="https://github.com/molabi-lab/bonbil/issues">Report a bug</a>
</p>

![The Bonbil window and its menu bar panel, showing one bill due today and two due this week](docs/images/hero.png)

> [!NOTE]
> Bonbil is not notarized by Apple yet, so macOS blocks it the first time you open it.
> [Opening it once](#open-it-the-first-time) takes a few clicks.

## Meet Bonbil

Bonbil is a little paper receipt that lives in your menu bar. One look at its face tells you how your bills are doing.

| <img src="Resources/Mascot/mascot-happy-orange.png" width="110" alt="Happy"> | <img src="Resources/Mascot/mascot-asleep.png" width="110" alt="Asleep"> | <img src="Resources/Mascot/mascot-surprised.png" width="110" alt="Surprised"> | <img src="Resources/Mascot/mascot-grumpy.png" width="110" alt="Grumpy"> |
| :---: | :---: | :---: | :---: |
| **Happy** | **Asleep** | **Surprised** | **Grumpy** |
| Ready for your first subscription | Nothing to pay today | Something is due today | Something is late |

## Features

- **Always in sight.** The menu bar shows what is late, what is due today and what comes next.
- **Reminders that fit you.** Get notified 14, 7, 3 or 1 days before, and on the day itself, at the hour you choose.
- **Pay in one click.** Save the payment page of a subscription and open it from the list or the notification.
- **A calendar of your bills.** See which day each bill is due and how much the whole month costs.
- **Know what you spend.** See your average per month or year, the most expensive subscriptions and the next 6 months.
- **Groups, if you need them.** Put the subscriptions of one project together. The menu bar and reminders never show the group.
- **Mark as paid.** Bonbil moves the bill to its next due date. Clicked by accident? Undo it.
- **Any billing cycle.** Monthly, every 3 months, yearly, or your own number of days, weeks, months or years.
- **Five currencies.** USD, IDR, KRW, CNY and JPY. Totals are kept apart and never converted.
- **Five languages.** English, Indonesian, Korean, Simplified Chinese and Japanese.
- **Make it yours.** Light and dark themes, and four mascot colors.
- **Updates itself.** Bonbil tells you when a new version is ready. Click **Install** and it opens again, up to date.
- **Backups.** Export your list to a file and import it on another Mac.

## Screenshots

<p align="center">
  <img src="docs/images/month.png" alt="A month calendar with each bill on its due date, and the total for the month" width="700"><br>
  The month at a glance, with every bill on its date
</p>

<p align="center">
  <img src="docs/images/spending.png" alt="The Spending page with the average per month, the most expensive subscriptions and a chart of the next 6 months" width="700"><br>
  What you spend, and which month will cost the most
</p>

| Every subscription, sorted by due date | Settings in the dark theme |
| :---: | :---: |
| ![List of subscriptions grouped into today, next 7 days and later](docs/images/subscriptions.png) | ![Settings for language, currency, theme, mascot color and reminders](docs/images/settings.png) |

<p align="center">
  <img src="docs/images/calendar.png" alt="Choosing the next due date from a calendar" width="420"><br>
  Pick a due date with one click
</p>

## Install

1. [Download Bonbil.dmg](https://github.com/molabi-lab/bonbil/releases/latest/download/Bonbil.dmg).
2. Open it and drag Bonbil to **Applications**.
3. Open Bonbil from Applications.

### Open it the first time

Apple only checks apps from paid developer accounts, and Bonbil does not have one yet. macOS therefore says that it cannot verify Bonbil. To open it anyway:

1. Open Bonbil once, then close the warning. Do not choose **Move to Trash**.
2. Open **System Settings → Privacy & Security** and scroll down to the message about Bonbil.
3. Click **Open Anyway** and confirm.

You only need this for a version you download yourself, not for updates that Bonbil installs. Download Bonbil only from this page. To check your download, compare its SHA-256 with the `Bonbil.dmg.sha256` file in the [release](https://github.com/molabi-lab/bonbil/releases/latest):

```bash
shasum -a 256 ~/Downloads/Bonbil.dmg
```

Prefer to build it yourself? See [Build from source](#build-from-source).

### Update or remove

- **Update:** Bonbil downloads new versions by itself and asks before it installs them. You can also check in **Settings → Updates**. Your subscriptions stay.
- **From version 1.1.0 or older:** these cannot update themselves yet, so download the new version once and replace Bonbil in Applications.
- **Remove:** move Bonbil to the Trash. To delete your data as well, remove the folder `~/Library/Application Support/Bonbil`.

## Your data

Bonbil has no account, no server, no ads and no tracking. The only thing it connects to is GitHub, to look for a new version and download it. Your list is never sent, and you can turn this off in **Settings → Updates**. Your subscriptions are saved in plain JSON files on your Mac:

```text
~/Library/Application Support/Bonbil/subscriptions.json
~/Library/Application Support/Bonbil/preferences.json
```

Nobody else has a copy, so export a backup now and then from **Settings → Data**. Read more in [PRIVACY.md](PRIVACY.md).

## Common questions

<details>
<summary><strong>Does Bonbil pay my bills?</strong></summary>

No. It reminds you and opens the payment page you saved. It never sees your card or bank details.
</details>

<details>
<summary><strong>I do not get any reminders</strong></summary>

Open **System Settings → Notifications → Bonbil** and turn on **Allow Notifications**. Then check that **Send reminders** is on in Bonbil's settings.
</details>

<details>
<summary><strong>Where did Bonbil go after I closed the window?</strong></summary>

It is still in the menu bar. Click its face to open the panel. If the menu bar is full, open Bonbil from Applications again.
</details>

<details>
<summary><strong>If I change the currency, are my prices converted?</strong></summary>

No. The setting is only for new subscriptions. Saved prices keep their amount and currency.
</details>

## Build from source

You need macOS 14 or later and Apple's Command Line Tools with Swift 6. Xcode is not required, and there are no other dependencies.

```bash
git clone https://github.com/molabi-lab/bonbil.git
cd bonbil
./scripts/build-app.sh
open build/Bonbil.app
```

| Command | What it does |
| --- | --- |
| `swift test` | Runs the tests |
| `./scripts/build-app.sh` | Builds `build/Bonbil.app` for this Mac |
| `./scripts/package.sh` | Builds `build/Bonbil.dmg` for Apple silicon and Intel |
| `./design/screenshots.sh` | Renders the images in this README from the real app |
| `./design/export.sh` | Redraws the mascot and the app icon |

| Folder | Contents |
| --- | --- |
| `Sources/SubscriptionCore` | Dates, money, reminders, storage and translations |
| `Sources/Bonbil` | The app: menu bar, panel, window and notifications |
| `Tests/BonbilTests` | Logic and interface tests |

## Contributing

Bug reports, ideas and translation fixes are welcome. The Korean, Chinese and Japanese texts, in the app and in the translated READMEs, have not been checked by native speakers yet, so help there is especially useful. Start with [CONTRIBUTING.md](CONTRIBUTING.md). For security problems, follow [SECURITY.md](SECURITY.md).

If Bonbil helps you, a star on this repository helps other people find it.

## License

Bonbil is made and owned by [Molabi Lab](https://github.com/molabi-lab). The code is available under the [PolyForm Noncommercial License 1.0.0](LICENSE). You may use, change and share it for noncommercial purposes, such as personal use. Selling it or any other commercial use needs permission first: [open an issue](https://github.com/molabi-lab/bonbil/issues) to ask. Versions up to and including 1.2.0 remain available under the MIT License.

Updates are installed by [Sparkle](https://sparkle-project.org), which has [its own license](THIRD-PARTY-LICENSES.txt).

The Bonbil name, mascot and app icon are **not** covered by that license. Molabi Lab reserves all rights to them. This includes the images in `Resources/Mascot` and `docs/images`, `Resources/AppIcon.icns`, and the mascot drawing in `design/mascot.py` and `design/export.py`.

You may use them unchanged to build and run Bonbil or to contribute to this project. If you publish your own version, please give it a different name, mascot and icon.
