# Privacy

Bonbil keeps your data on your Mac.

- **No account, server, ads or tracking.** Its developer never receives your data.
- **What is saved.** The name, price, billing cycle, due date and optional payment link of each subscription, plus your settings and nickname. They are stored in `~/Library/Application Support/Bonbil/` as JSON files that are not encrypted. Do not put passwords or card numbers in them.
- **Updates.** Bonbil connects to GitHub to look for a new version, when it opens and then once a day, and downloads it if there is one. GitHub then sees your IP address and the version of Bonbil you use, as with any download, and its [privacy statement](https://docs.github.com/site-policy/privacy-policies/github-general-privacy-statement) applies. Your subscriptions, settings and nickname are never sent. You can turn this off in **Settings → Updates**. This is the only connection the app makes by itself.
- **Payment links.** When you click **Pay**, your browser opens the link you saved. From there, the privacy policy of that website applies. The Ko-fi and GitHub buttons in **Support Bonbil** also open in your browser.
- **Notifications.** Reminders show the name, price and due date of a subscription. macOS displays them, and you can hide them on the lock screen in System Settings.
- **Backups.** An exported file contains your full list. Keep it somewhere safe.
- **Deleting your data.** Delete the folder `~/Library/Application Support/Bonbil` and any backups you exported. Copies made by Time Machine or other backup tools are not removed.
