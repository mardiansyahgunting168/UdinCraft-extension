-- Receives udincraft://open?... links from the browser, and Office and PDF files opened in
-- Finder, and hands each to open.sh (in this app's Resources), which says what happens to it.
on handOver(things)
	set cmd to quoted form of POSIX path of (path to resource "open.sh")
	repeat with thing in things
		set cmd to cmd & " " & quoted form of (thing as text)
	end repeat
	do shell script cmd
end handOver

on open location theURL
	handOver({theURL})
end open location

on open theFiles
	set paths to {}
	repeat with f in theFiles
		set end of paths to POSIX path of f
	end repeat
	handOver(paths)
end open
