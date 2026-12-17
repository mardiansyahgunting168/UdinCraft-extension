Opens Office, PDF and other Craft files from Nextcloud Files in the desktop Craft apps. Talk links stay in the browser.

**First**, install udinCraft Launcher **0.19.4 or later**: https://github.com/miqbalf/craft-launcher/releases/tag/udincraft-v0.19.4-20261217
Older launchers (such as 0.19.3 in the suite release) ignore the links: a click only shows the launcher window and the file never opens.
The Craft apps themselves: https://github.com/miqbalf/craft-launcher/releases/tag/udincraft-suite-20261204

Every browser also needs **udinCraft Open.app** (below). The full guide is in the README.

## Downloads

| For | Download | Install |
| --- | --- | --- |
| **Every browser** (macOS app, install first) | [udincraft-open-app-{version}.zip](https://github.com/mardiansyahgunting168/art-craft-extension/releases/download/v{version}/udincraft-open-app-{version}.zip) | [udinCraft Open.app](#udincraft-openapp-macos-needed-by-every-browser) |
| **Chromium**: Chrome, Brave, Edge, Opera, Vivaldi, Arc | [udincraft-chrome-{version}.zip](https://github.com/mardiansyahgunting168/art-craft-extension/releases/download/v{version}/udincraft-chrome-{version}.zip) | [Chromium](#chrome-brave-edge-opera-vivaldi-arc) |
| **Firefox** 128 or later | [udincraft-firefox-{version}.xpi](https://github.com/mardiansyahgunting168/art-craft-extension/releases/download/v{version}/udincraft-firefox-{version}.xpi) | [Firefox](#firefox) |
| **Safari** (macOS) | [udincraft-safari-{version}.zip](https://github.com/mardiansyahgunting168/art-craft-extension/releases/download/v{version}/udincraft-safari-{version}.zip) | [Safari](#safari) |

## udinCraft Open.app (macOS, needed by every browser)

1. Download `udincraft-open-app-….zip`, unzip it and move **udinCraft Open.app** to `~/Applications`.
2. The app is not notarized. Right-click it, choose **Open** and confirm, or run
   `xattr -dr com.apple.quarantine ~/Applications/"udinCraft Open.app"`.

## Chrome, Brave, Edge, Opera, Vivaldi, Arc

1. Download `udincraft-chrome-….zip` and unzip it to a folder you keep.
2. Open `chrome://extensions` (`brave://extensions`, `edge://extensions`…) and switch on **Developer mode**.
3. Click **Load unpacked** and choose the folder.
4. On the first click on a file, allow the browser to open "udinCraft Open" and tick "Always allow".

## Firefox

The `.xpi` is not signed by Mozilla. Release Firefox only loads it until it quits:

- **Firefox (any edition):** open `about:debugging#/runtime/this-firefox`, click **Load Temporary Add-on…** and choose the `.xpi`.
- **Firefox Developer Edition, Nightly or ESR (stays installed):** set `xpinstall.signatures.required` to `false` in `about:config`, then drag the `.xpi` onto Firefox.

If a click does nothing, open `about:addons` > udinCraft > **Permissions** and allow your Nextcloud server.

## Safari

1. Download `udincraft-safari-….zip`, unzip it, move **udinCraft Safari.app** to `~/Applications` and open it once (right-click > **Open**, as above).
2. Safari > Settings > Advanced: tick **Show features for web developers**.
3. Safari > Settings > Developer: tick **Allow unsigned extensions**.
4. Safari > Settings > Extensions: tick **udinCraft: open in desktop app**, then **Edit Websites…** and allow your Nextcloud server.

> **Important:** Safari turns off **Allow unsigned extensions** every time it quits, and so after every restart of your computer. Do step 3 again each time, and check that the extension is still ticked in step 4.
