# udinCraft: open Nextcloud files in the desktop Craft apps

On the Nextcloud server nextcloud.example.com, a click on an Office or PDF file in Files opens it in
its desktop Craft app (WordCraft, GridCraft, DeckCraft, PdfCraft…) instead of the web editor.
Works in Chrome, Brave, Edge, Opera, Firefox and Safari on macOS. The server is not changed.

## Install

Do the steps in this order.

### 1. Download and install udinCraft Launcher

Download the launcher and the Craft apps from the udinCraft suite release:

**https://github.com/miqbalf/craft-launcher/releases/tag/udincraft-suite-20261204**

Install **ArtCraft Launcher.app** in `/Applications`, open it once and sign in to your Nextcloud
server. Install the Craft apps you need in `/Applications` too.

The launcher must be **version 0.19.4 or later**: older versions ignore the `udincraft://` links,
so a click only brings up the launcher window and the file never opens. The suite release above
still lists 0.19.3; take the launcher from
**https://github.com/miqbalf/craft-launcher/releases/tag/udincraft-v0.19.4-20261217** instead
(`artcraft-launcher-0.19.4-macos-universal.dmg`).

### 2. Install udinCraft Open.app

From the [latest release](https://github.com/mardiansyahgunting168/art-craft-extension/releases/latest),
download `udincraft-open-app-….zip`, unzip it and move **udinCraft Open.app** to
`~/Applications`. It is not notarized: right-click it, choose **Open** and confirm once. It
passes the links from the browser to the launcher.

### 3. Install the browser extension

Download the file for your browser from the
[latest release](https://github.com/mardiansyahgunting168/art-craft-extension/releases/latest).

**Chrome, Brave, Edge, Opera, Vivaldi, Arc** (`udincraft-chrome-….zip`)

1. Unzip it to a folder you keep (the browser loads it from there).
2. Open `chrome://extensions` (`brave://extensions`, `edge://extensions`…) and switch on
   **Developer mode**.
3. Click **Load unpacked** and choose the folder.
4. Reload the Files tab. On the first click the browser asks whether to open "udinCraft Open":
   tick "Always allow nextcloud.example.com…" and allow.

**Firefox 128 or later** (`udincraft-firefox-….xpi`)

The add-on is not signed by Mozilla, so:

- **Firefox:** open `about:debugging#/runtime/this-firefox`, click **Load Temporary Add-on…**
  and choose the `.xpi`. It stays only until Firefox quits: load it again after each start.
- **Firefox Developer Edition, Nightly or ESR:** set `xpinstall.signatures.required` to `false`
  in `about:config`, then drag the `.xpi` onto Firefox. It then stays installed.

If a click does nothing, open `about:addons` > udinCraft > **Permissions** and allow
nextcloud.example.com.

**Safari** (`udincraft-safari-….zip`)

1. Unzip it, move **udinCraft Safari.app** to `~/Applications` and open it once (right-click >
   **Open**).
2. Safari > Settings > Advanced: tick **Show features for web developers**.
3. Safari > Settings > Developer: tick **Allow unsigned extensions** (asks for your password).
4. Safari > Settings > Extensions: tick **udinCraft: open in desktop app**, then **Edit
   Websites…** and set nextcloud.example.com to **Allow**.

> **Important for Safari:** the extension is not signed by Apple, so Safari turns off **Allow
> unsigned extensions** every time Safari quits, and so after every restart of your computer.
> The extension then stops working. Each time, do step 3 again (Settings > Developer > tick
> **Allow unsigned extensions**) and check in step 4 that the extension is still ticked.

## What opens where

- **Office and PDF files** (docx, doc, dotx, odt, rtf, xlsx, xls, ods, csv, pptx, ppt, odp, pdf)
  clicked in Files > All files or Folder tree, or reached through a file link
  (`https://nextcloud.example.com/f/123`), open live from the server in WordCraft, GridCraft,
  DeckCraft or PdfCraft through the launcher.
- **Other Craft files** (images to PhotoCraft, drawings to VectorCraft, and so on for CADCraft,
  DesignCraft, FigCraft, SolidCraft, SoundCraft, TextureCraft, AniCraft, EffectCraft, FilmCraft
  and MaterialCraft) open from this Mac's Nextcloud folder
  (`~/Library/CloudStorage/Nextcloud-nextcloud.example.com-…`). They are not live: the Nextcloud app
  syncs what is saved.
- **Talk links** (`https://nextcloud.example.com/call/<token>`) stay in the browser.
- **Still in the browser:** a click with ⌘, ⌥, ⇧ or Ctrl held, "Open with Craft" in the file's
  menu, files in Favorites, Recent, Shared and search results, and kinds of file no Craft app
  opens.

In Safari, a page of a website whose desktop app is installed also opens in that app
(`safari-extension/sites.js`): WhatsApp Web, wa.me and api.whatsapp.com in WhatsApp, an
open.spotify.com track, album, artist, playlist, show or episode in Spotify, and a claude.ai
conversation in Claude. Set a site to **Deny** in step 4 to keep it in Safari.

## Uninstall

Remove the extension from the browser, and delete `~/Applications/udinCraft Open.app` and
`~/Applications/udinCraft Safari.app`. In Finder, Get Info > Open with > Change All gives each
kind of file its app back.

## For developers

The parts:

- **`brave-extension/`**: the extension for Chromium browsers. Its `content.js` is also the
  Firefox and Safari extension's.
- **`firefox-extension/manifest.json`**: the Firefox manifest.
- **`safari-extension/`**: the Safari extension. There the app (`handler.swift`) opens the
  `udincraft://` link, so Safari doesn't ask on every click.
- **`udincraft-open.applescript`** and **`open.sh`**: udinCraft Open.app. It registers the
  `udincraft://` scheme and is the default app for Office and PDF files: one in the Nextcloud
  folder is opened by the launcher from the server, one anywhere else in its Craft app.
- The launcher reads `udincraft://open?server=…&path=…` given as an argument and opens that file
  as its Cloud page does (branch `open-from-browser` of craft-launcher).

Build on this Mac:

- `./build.sh` builds `~/Applications/udinCraft Open.app` and makes it the default for Office
  and PDF files (`set-default.swift`).
- `./build-safari.sh` builds `~/Applications/udinCraft Safari.app`. With Xcode and an Apple ID
  added to it (Settings > Accounts), it signs with the "Apple Development" certificate and Safari
  then keeps the extension on.
- `./build.sh <folder>` and `./build-safari.sh <folder>` only build the app in that folder,
  without registering it.

Releases: pushing a tag `v<version>`, the version in the three manifests, runs
`.github/workflows/release.yml`. It builds every download above and publishes them as a GitHub
release with `.github/release-notes.md`. The repository secret `NEXTCLOUD_HOST` names the server
the release is built for.
