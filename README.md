# Open nextcloud.example.com Office files in the desktop Craft apps

Three parts, all on this Mac. The server is not changed.

1. **udinCraft Launcher** (`/Applications/ArtCraft Launcher.app`): built from
   `~/udincraft/craft-launcher`, branch `open-from-browser` (tag `udincraft-v0.19.3-20261128`
   plus the open-link change). It reads `udincraft://open?server=…&path=…` given as an
   argument and opens that file as the Cloud page does. The original app is kept in
   `~/udincraft/backup/ArtCraft Launcher 0.19.3 original.zip`.
2. **`~/Applications/udinCraft Open.app`**: registers the `udincraft://` scheme on macOS and
   passes each link to the launcher. It is also the default app for office and PDF files (docx,
   doc, dotx, odt, rtf, xlsx, xls, ods, csv, pptx, ppt, odp, pdf): one in `~/Library/CloudStorage/Nextcloud-nextcloud.example.com-MardiansyahGunting`
   is opened by the launcher from the server (live in WordCraft, GridCraft and DeckCraft;
   checked out in PdfCraft), and one anywhere else opens in WordCraft, GridCraft, DeckCraft or
   PdfCraft. xlsm, xlsb and tsv go straight to GridCraft, and potx, ppsx, pot and pps to
   DeckCraft. Source: `udincraft-open.applescript` and `open.sh`; `./build.sh` builds
   the app and makes it the default (`set-default.swift`).
3. **`brave-extension/`**: on `https://nextcloud.example.com`, turns a plain click on an Office or
   PDF file in Files > All files or Folder tree into such a link, and does the same when the
   page is reached through a link to a file by its id (`https://nextcloud.example.com/f/123`).

## Other kinds of file

A file of a kind another Craft app opens (images to PhotoCraft, drawings to VectorCraft, and so
on for CADCraft, DesignCraft, FigCraft, SolidCraft, SoundCraft, TextureCraft, AniCraft,
EffectCraft, FilmCraft and MaterialCraft; the list is in `open.sh` and `content.js`) becomes
`udincraft://file?server=…&path=…`. The launcher doesn't open these from the server, so
`open.sh` opens the copy in the Nextcloud folder above. It is not live: the Nextcloud app
syncs what is saved.

## Talk links

A link to a conversation (`https://nextcloud.example.com/call/<token>`) stays in the browser, in
Brave and in Safari: the extension leaves it alone. `open.sh` still shows a
`udincraft://talk?token=…` link in `/Applications/Nextcloud Talk.app` (`talk-go.swift`), but
nothing makes such links any more.

## Turn the extension on (once)

1. Open `brave://extensions` and switch on **Developer mode**.
2. **Load unpacked**, choose `~/udincraft/open-in-desktop/brave-extension`.
3. Reload the Files tab. On the first click Brave asks whether to open "udinCraft Open":
   tick "Always allow nextcloud.example.com…" and allow.

## Safari

`./build-safari.sh` builds `~/Applications/udinCraft Safari.app`, the same extension for Safari
(`safari-extension/`, with `brave-extension/content.js`). There the app opens the `udincraft://`
link, so Safari doesn't ask on every click. To turn it on:

1. Safari > Settings > Advanced: tick **Show features for web developers**.
2. Safari > Settings > Developer: tick **Allow unsigned extensions** (asks for the password).
3. Safari > Settings > Extensions: tick **udinCraft: open in desktop app**, then **Edit
   Websites…** and set nextcloud.example.com to **Allow**.

The app is signed ad hoc, so Safari unticks step 2 each time it quits and the extension is off
until it is ticked again. With Xcode installed and an Apple ID added to it (Settings > Accounts,
which makes an "Apple Development" certificate), run `./build-safari.sh` again: it signs with
that certificate and the extension then stays on.

A page of a website whose desktop app
is installed opens in that app (`safari-extension/sites.js`): web.whatsapp.com, wa.me and
api.whatsapp.com in WhatsApp, an open.spotify.com track, album, artist, playlist, show or
episode in Spotify, and a claude.ai conversation in Claude. Each site has to be allowed in
step 3; set one to **Deny** there to keep it in Safari.

## Firefox

`firefox-extension/manifest.json` is the same extension for Firefox 128 or later, with
`brave-extension/content.js`. Load it in `about:debugging#/runtime/this-firefox` > **Load
Temporary Add-on…**; unsigned, it stays only until Firefox quits.

## Releases

Pushing a tag `v<version>`, the version in the three manifests, runs
`.github/workflows/release.yml`. It builds the Chrome zip (also for Brave, Edge, Opera), the
Firefox `.xpi`, `udinCraft Safari.app` and `udinCraft Open.app`, and publishes them as a GitHub
release with `.github/release-notes.md`. The repository secret `NEXTCLOUD_HOST` names the server
the release is built for. `./build.sh <folder>` and `./build-safari.sh <folder>` only build the
app in that folder, without registering it.

## What still opens in the browser

- A click with ⌘, ⌥, ⇧ or Ctrl held, and "Open with Craft" in the file's menu.
- Files in Favorites, Recent, Shared and search results.
- Text, video and other kinds of file no Craft app opens.

## Undo

Remove the extension in `brave://extensions`, delete `~/Applications/udinCraft Open.app` (in
Finder, Get Info > Open with > Change All gives each kind of file its app back), and replace
the launcher with the app in the backup zip.
