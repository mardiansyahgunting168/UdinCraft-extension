#!/bin/zsh
# Builds ~/Applications/artcraft-ext Open.app and makes it the app that opens office and PDF files
# (it passes the ones outside the Nextcloud folder on to their Craft app: see open.sh).
# `./build.sh <folder>` only builds the app in that folder (for a release): nothing is registered.
set -e
here=${0:A:h}
app="${1:-$HOME/Applications}/artcraft-ext Open.app"
plist="$app/Contents/Info.plist"
types=(
	org.openxmlformats.wordprocessingml.document com.microsoft.word.doc
	org.openxmlformats.wordprocessingml.template org.oasis-open.opendocument.text public.rtf
	org.openxmlformats.spreadsheetml.sheet com.microsoft.excel.xls
	org.oasis-open.opendocument.spreadsheet public.comma-separated-values-text
	org.openxmlformats.presentationml.presentation com.microsoft.powerpoint.ppt
	org.oasis-open.opendocument.presentation
	com.adobe.pdf
)

rm -rf "$app"
/usr/bin/osacompile -o "$app" "$here/artcraft-ext-open.applescript"
install -m 755 "$here/open.sh" "$app/Contents/Resources/open.sh"
/usr/bin/swiftc -O "$here/talk-go.swift" -o "$app/Contents/Resources/talk-go"

pb() { /usr/libexec/PlistBuddy -c "$1" "$plist" }
pb 'Add :CFBundleIdentifier string com.example.udincraft-open'
pb 'Set :CFBundleName artcraft-ext Open'
pb 'Add :LSUIElement bool true'
pb 'Add :CFBundleURLTypes array'
pb 'Add :CFBundleURLTypes:0 dict'
pb 'Add :CFBundleURLTypes:0:CFBundleURLName string artcraft-ext open link'
pb 'Add :CFBundleURLTypes:0:CFBundleURLSchemes array'
pb 'Add :CFBundleURLTypes:0:CFBundleURLSchemes:0 string udincraft'
pb 'Delete :CFBundleDocumentTypes'
pb 'Add :CFBundleDocumentTypes array'
pb 'Add :CFBundleDocumentTypes:0 dict'
pb 'Add :CFBundleDocumentTypes:0:CFBundleTypeName string Office or PDF document'
pb 'Add :CFBundleDocumentTypes:0:CFBundleTypeRole string Editor'
pb 'Add :CFBundleDocumentTypes:0:LSHandlerRank string Alternate'
pb 'Add :CFBundleDocumentTypes:0:LSItemContentTypes array'
for type in $types; do
	pb "Add :CFBundleDocumentTypes:0:LSItemContentTypes: string $type"
done

/usr/bin/codesign --force --sign - "$app"
[[ -z $1 ]] || exit 0
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$app"
/usr/bin/swift "$here/set-default.swift" "$app" $types
# The kinds the launcher doesn't open from the cloud go straight to their Craft app.
/usr/bin/swift "$here/set-default.swift" /Applications/GridCraft.app \
	org.openxmlformats.spreadsheetml.sheet.macroenabled com.microsoft.excel.sheet.binary.macroenabled \
	public.tab-separated-values-text
/usr/bin/swift "$here/set-default.swift" /Applications/DeckCraft.app \
	org.openxmlformats.presentationml.template org.openxmlformats.presentationml.slideshow \
	com.microsoft.powerpoint.pot com.microsoft.powerpoint.pps
