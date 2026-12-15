#!/bin/zsh
# Builds ~/Applications/artcraft-ext Safari.app: the Safari form of brave-extension (same content.js),
# with a native handler that opens the udincraft:// links. Needs no Xcode. Signed with an Apple
# Development identity when the keychain has one; otherwise ad hoc, and Safari then shows it only
# while Settings > Developer > "Allow unsigned extensions" is ticked (Safari unticks it on quit).
# `./build-safari.sh <folder>` only builds the app in that folder (for a release): nothing is registered.
set -e
here=${0:A:h}
src="$here/safari-extension"
app="${1:-$HOME/Applications}/artcraft-ext Safari.app"
appex="$app/Contents/PlugIns/artcraft-ext Extension.appex"
version=$(/usr/bin/plutil -extract version raw "$src/manifest.json")

plist() { # file, bundle id, executable, package type, extra keys
	cat > "$1" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
	<key>CFBundleIdentifier</key><string>$2</string>
	<key>CFBundleExecutable</key><string>$3</string>
	<key>CFBundleName</key><string>$3</string>
	<key>CFBundleDisplayName</key><string>artcraft-ext: open in desktop app</string>
	<key>CFBundlePackageType</key><string>$4</string>
	<key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
	<key>CFBundleShortVersionString</key><string>$version</string>
	<key>CFBundleVersion</key><string>$version</string>
	<key>LSMinimumSystemVersion</key><string>14.0</string>
	$5
</dict></plist>
PLIST
}

rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$appex/Contents/MacOS" "$appex/Contents/Resources"
plist "$app/Contents/Info.plist" com.example.udincraft-safari 'artcraft-ext Safari' APPL \
	'<key>NSPrincipalClass</key><string>NSApplication</string>'
plist "$appex/Contents/Info.plist" com.example.udincraft-safari.Extension 'artcraft-ext Extension' 'XPC!' \
	'<key>NSExtension</key><dict>
		<key>NSExtensionPointIdentifier</key><string>com.apple.Safari.web-extension</string>
		<key>NSExtensionPrincipalClass</key><string>SafariWebExtensionHandler</string>
	</dict>'
/usr/bin/swiftc -O "$src/app.swift" -o "$app/Contents/MacOS/artcraft-ext Safari"
/usr/bin/swiftc -O -parse-as-library -application-extension -module-name ArtcraftExtExtension "$src/handler.swift" \
	-Xlinker -e -Xlinker _NSExtensionMain -o "$appex/Contents/MacOS/artcraft-ext Extension"
cp "$src/manifest.json" "$src/background.js" "$src/sites.js" "$here/brave-extension/content.js" "$appex/Contents/Resources/"

# Safari only loads an extension that is sandboxed.
entitlements=$(mktemp)
cat > "$entitlements" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>com.apple.security.app-sandbox</key><true/></dict></plist>
PLIST
identity=$(/usr/bin/security find-identity -v -p codesigning | /usr/bin/awk '/Apple Development/ { print $2; exit }')
/usr/bin/codesign --force --sign "${identity:--}" --entitlements "$entitlements" "$appex"
/usr/bin/codesign --force --sign "${identity:--}" "$app"
rm -f "$entitlements"
[[ -z $1 ]] || { print "Built $app (signed: ${identity:-ad hoc})"; exit 0 }

/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$app"
/usr/bin/pluginkit -a "$appex"
print "Built $app (signed: ${identity:-ad hoc})"
