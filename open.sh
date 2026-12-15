#!/bin/zsh
# What artcraft-ext Open.app runs for each thing macOS hands it: a udincraft://open?… link from the
# browser, or a file opened in Finder.
#
# A file in the Nextcloud folder is opened by ArtCraft Launcher from the server (live, where its
# app can), as a click on the Cloud page would. A file anywhere else opens in its Craft app.
#
# A udincraft://talk?token=… link shows that conversation in Nextcloud Talk.
#
# A udincraft://file?… link names a file of a kind the launcher doesn't open from the server: its
# copy in the Nextcloud folder opens in its Craft app.

server="https://nextcloud.example.com"
# The Nextcloud app's folder for this server (Nextcloud-<server>-<account>); without one, a path
# that is never there.
root=("$HOME"/Library/CloudStorage/Nextcloud-${server#https://}-*(N/[1]))
root=${root[1]:-/nonexistent/nextcloud}
launcher="/Applications/ArtCraft Launcher.app"
here=${0:A:h}

# Every byte as %XX: nothing in a path can then end the link early.
encode() { print -rn -- "$1" | /usr/bin/xxd -p | /usr/bin/tr -d '\n' | /usr/bin/sed 's/../%&/g' }

# A running launcher gets the link from a second start (which then exits); otherwise the
# launcher is started with the link as its argument.
send() {
	if /usr/bin/pgrep -xq 'ArtCraft Launcher'; then
		"$launcher/Contents/MacOS/ArtCraft Launcher" "$1"
	else
		/usr/bin/open -a "$launcher" --args "$1"
	fi
}

# Shows the Talk conversation `token` in Nextcloud Talk. The app takes no links, so it is told
# through its debugging port, which it only has when started with it: a Talk started any other
# way is restarted first, if the user agrees (a restart ends a call in progress).
talk() {
	local token=$1 port=47414
	[[ $token =~ '^[A-Za-z0-9]{1,64}$' ]] || return
	"$here/talk-go" $port --list
	if (($? == 2)); then
		if /usr/bin/pgrep -xq 'Nextcloud Talk'; then
			/usr/bin/osascript -e 'display dialog "To open this conversation, Nextcloud Talk has to restart once. A call in progress would end." with title "artcraft-ext Open" buttons {"Cancel", "Restart Talk"} default button 2 cancel button 1 giving up after 120' | /usr/bin/grep -q 'Restart Talk' || return
			/usr/bin/pkill -x 'Nextcloud Talk'
			for wait in {1..20}; do /usr/bin/pgrep -xq 'Nextcloud Talk' || break; sleep 0.5; done
		fi
		/usr/bin/open -a 'Nextcloud Talk' --args --remote-debugging-port=$port
	fi
	for wait in {1..40}; do "$here/talk-go" $port $token && break; sleep 1; done
	/usr/bin/open -a 'Nextcloud Talk'
}

# Opens the file $1 on this Mac in the Craft app for its kind; fails if there is none.
craft() {
	local app
	case ${1:e:l} in
		doc | docx | dotx | odt | rtf) app=WordCraft ;;
		xls | xlsx | ods | csv | xlsm | xlsb | tsv) app=GridCraft ;;
		ppt | pptx | odp | potx | ppsx | pot | pps) app=DeckCraft ;;
		pdf) app=PdfCraft ;;
		pcraft | psd | psb | png | jpg | jpeg | tif | tiff | webp | gif | bmp | tga | ico | pbm | exr | hdr | avif | qoi | pdn | ora | kra | krz) app=PhotoCraft ;;
		vectorcraft | drawcraft | vctemplate | svg | svgz | ai | ait | eps | af | afdesign | afpub | emf | wmf) app=VectorCraft ;;
		dxf | dwg) app=CADCraft ;;
		designcraft | idml | indd | indt) app=DesignCraft ;;
		figcraft | fig | jam | sketch) app=FigCraft ;;
		sc | solidcraft | scprt | scasm | scdwg | scdwgt | step | stp | igs | iges | 3mf | stl) app=SolidCraft ;;
		scraft | wav | aif | aiff | aifc | flac | mp3 | mid | midi) app=SoundCraft ;;
		tcraft | glb | gltf | fbx | dae | usd | usda | usdc | usdz | abc | obj | ply) app=TextureCraft ;;
		anicraft | fla | xfl) app=AniCraft ;;
		ecproj | ecprojx) app=EffectCraft ;;
		fcproj) app=FilmCraft ;;
		mcraft) app=MaterialCraft ;;
		*) return 1 ;;
	esac
	# By its place, not its name: macOS doesn't know by name a Craft app that was never started.
	/usr/bin/open -a "/Applications/$app.app" "$1"
}

# Opens the file a udincraft://file?server=…&path=… link names, from the Nextcloud folder. The
# link must be for this server and name a file in the folder; if the file isn't there, says so.
from_folder() {
	local link=${1#udincraft://file\?} name
	# Each value is percent-encoded, so a backslash can only be an attempt at printf's escapes.
	[[ $link == server=*'&path='* && $link != *\\* ]] || return
	[[ $(printf '%b' "${${${link#server=}%%&path=*}//\%/\\x}") == "$server" ]] || return
	name=$(printf '%b' "${${link#*&path=}//\%/\\x}")
	[[ $name == /* && $name != */../* && $name != */.. && $name != *$'\n'* ]] || return
	if [[ -f $root$name ]]; then
		craft "$root$name"
	else
		/usr/bin/osascript -e 'display notification "This file is not in the Nextcloud folder on this Mac." with title "artcraft-ext Open"'
	fi
}

for item; do
	case $item in
		udincraft://open\?*) send "$item" ;;
		udincraft://file\?*) from_folder "$item" ;;
		udincraft://talk\?token=*) talk "${item#*token=}" ;;
		"$root"/*) send "udincraft://open?server=$(encode "$server")&path=$(encode "${item#$root}")" ;;
		/*) craft "$item" ;;
	esac
done >/dev/null 2>&1
