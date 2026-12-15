// An Office or PDF file on Nextcloud opens in its desktop Craft app, through ArtCraft Launcher,
// instead of the web editor: on a plain click in the Files list, and when the page is reached
// through a link to the file by its id (https://server/f/123). A link to a Talk conversation
// (https://server/call/token) is left alone: it stays in the browser.
//
// The file becomes a link, udincraft://open?server=…&path=…, that the launcher reads. The link
// only names the file: the launcher opens it with its own sign-in, and refuses a link for a
// server it isn't connected to.
//
// A file of a kind that another Craft app opens (an image, a drawing, a 3D model…) becomes
// udincraft://file?server=…&path=…: the launcher doesn't open those from the server, so
// artcraft-ext Open opens the copy in this Mac's Nextcloud folder (open.sh, which has the same list).
//
// Left alone, so Nextcloud does what it always did: a click with a modifier key or another
// button, folders, other kinds of file, and clicks in every view but "All files" and "Folder
// tree" (in Favorites, Recent or Shared the page doesn't say which folder a file is in).
(() => {
	'use strict'

	// The kinds of file the launcher opens in WordCraft, GridCraft, DeckCraft and PdfCraft.
	const OFFICE = new Set(['docx', 'doc', 'dotx', 'odt', 'rtf', 'xlsx', 'xls', 'ods', 'csv', 'pptx', 'ppt', 'odp', 'pdf'])
	// The kinds another Craft app opens, from the Nextcloud folder.
	const LOCAL = new Set([
		'xlsm', 'xlsb', 'tsv', 'potx', 'ppsx', 'pot', 'pps',
		'pcraft', 'psd', 'psb', 'png', 'jpg', 'jpeg', 'tif', 'tiff', 'webp', 'gif', 'bmp', 'tga', 'ico', 'pbm', 'exr', 'hdr', 'avif', 'qoi', 'pdn', 'ora', 'kra', 'krz',
		'vectorcraft', 'drawcraft', 'vctemplate', 'svg', 'svgz', 'ai', 'ait', 'eps', 'af', 'afdesign', 'afpub', 'emf', 'wmf',
		'dxf', 'dwg', 'designcraft', 'idml', 'indd', 'indt', 'figcraft', 'fig', 'jam', 'sketch',
		'sc', 'solidcraft', 'scprt', 'scasm', 'scdwg', 'scdwgt', 'step', 'stp', 'igs', 'iges', '3mf', 'stl',
		'scraft', 'wav', 'aif', 'aiff', 'aifc', 'flac', 'mp3', 'mid', 'midi',
		'tcraft', 'glb', 'gltf', 'fbx', 'dae', 'usd', 'usda', 'usdc', 'usdz', 'abc', 'obj', 'ply',
		'anicraft', 'fla', 'xfl', 'ecproj', 'ecprojx', 'fcproj', 'mcraft',
	])
	// The views whose address names the folder shown (?dir=…): "All files" and "Folder tree".
	const ALL_FILES = /^(.*?)(?:\/index\.php)?\/apps\/files(?:\/(?:files|folders)(?:\/[^/]*)?)?\/?$/
	// A file by its id: the short link (/f/123) and the Files page the server sends it on to.
	const BY_ID = /^(.*?)(?:\/index\.php)?\/(f|apps\/files\/files)\/(\d+)\/?$/
	// Remembers, across one reload, the id of a file that is to open in the browser after all.
	const IN_BROWSER = 'udincraft-open-in-browser'

	/** The udincraft:// link for the file at `path` on `server`, or null if no Craft app opens it. */
	function linkTo(server, path) {
		const name = path.split('/').pop()
		const ext = name.includes('.') ? name.split('.').pop().toLowerCase() : ''
		const how = OFFICE.has(ext) ? 'open' : LOCAL.has(ext) ? 'file' : null
		if (!how || !path.startsWith('/')) {
			return null
		}
		return 'udincraft://' + how + '?server=' + encodeURIComponent(server) + '&path=' + encodeURIComponent(path)
	}

	/** The udincraft:// link for the file `name` in the folder the page shows, or null. */
	function linkFor(name, location) {
		const page = ALL_FILES.exec(location.pathname)
		const dir = new URLSearchParams(location.search).get('dir') || '/'
		if (!page || name.includes('/') || !dir.startsWith('/')) {
			return null
		}
		return linkTo(location.origin + page[1], dir.replace(/\/+$/, '') + '/' + name)
	}

	// In Safari a page that opens such a link is asked about it every time, so there the
	// extension's app opens it (safari-extension/); the page does only if that fails.
	const IN_SAFARI = typeof browser !== 'undefined' && browser.runtime.getURL('').startsWith('safari-web-extension://')

	/** Opens the udincraft:// link `link`. */
	function launch(link) {
		if (!IN_SAFARI) {
			location.assign(link)
			return
		}
		browser.runtime.sendMessage({ open: link }).then((answer) => answer?.opened || location.assign(link), () => location.assign(link))
	}

	/** Says once, briefly, that the file is opening elsewhere: the page itself doesn't change. */
	function say(text) {
		if (!document.body) {
			document.addEventListener('DOMContentLoaded', () => say(text), { once: true })
			return
		}
		const note = document.createElement('div')
		note.setAttribute('role', 'status')
		note.textContent = text
		note.style.cssText = 'position:fixed;z-index:100000;left:50%;bottom:24px;transform:translateX(-50%);'
			+ 'padding:10px 16px;border-radius:8px;background:#1b1b1b;color:#fff;font:14px system-ui,sans-serif;'
			+ 'box-shadow:0 2px 12px rgba(0,0,0,.3)'
		document.body.appendChild(note)
		setTimeout(() => note.remove(), 4000)
	}

	/** The path, in the signed-in user's files, of the file with the id `id`; null for a folder or no such file. */
	async function pathOf(base, id) {
		const json = async (url) => {
			const response = await fetch(base + url, { headers: { 'OCS-APIRequest': 'true' } })
			if (!response.ok) {
				throw new Error(url + ': ' + response.status)
			}
			return response.json()
		}
		const [csrf, user] = await Promise.all([json('/csrftoken'), json('/ocs/v2.php/cloud/user?format=json')])
		const uid = String(user.ocs.data.id).replace(/&/g, '&amp;').replace(/</g, '&lt;')
		const response = await fetch(base + '/remote.php/dav/', {
			method: 'SEARCH',
			headers: { 'Content-Type': 'text/xml', requesttoken: csrf.token },
			body: '<?xml version="1.0"?><d:searchrequest xmlns:d="DAV:" xmlns:oc="http://owncloud.org/ns"><d:basicsearch>'
				+ '<d:select><d:prop><d:resourcetype/></d:prop></d:select>'
				+ '<d:from><d:scope><d:href>/files/' + uid + '</d:href><d:depth>infinity</d:depth></d:scope></d:from>'
				+ '<d:where><d:eq><d:prop><oc:fileid/></d:prop><d:literal>' + id + '</d:literal></d:eq></d:where>'
				+ '</d:basicsearch></d:searchrequest>',
		})
		if (!response.ok) {
			throw new Error('search: ' + response.status)
		}
		const found = new DOMParser().parseFromString(await response.text(), 'application/xml')
		const href = found.getElementsByTagNameNS('DAV:', 'href')[0]?.textContent ?? ''
		const path = /\/remote\.php\/dav\/files\/[^/]+(\/.*[^/])$/.exec(href)
		return path && decodeURIComponent(path[1])
	}

	/**
	 * The page was reached through a link to a file by its id, which makes Nextcloud open the
	 * file in the browser. That is held back while the file's name is looked up: an Office or PDF
	 * file opens in its desktop app, and for any other the page is loaded again as it was asked for.
	 */
	function openById() {
		const page = BY_ID.exec(location.pathname)
		const params = new URLSearchParams(location.search)
		const asked = location.href
		if (!page || (page[2] !== 'f' && (!params.has('openfile') || params.get('openfile') === 'false'))) {
			return
		}
		const id = page[3]
		if (sessionStorage.getItem(IN_BROWSER) === id) {
			sessionStorage.removeItem(IN_BROWSER)
			return
		}
		params.delete('openfile')
		const query = params.toString()
		history.replaceState(history.state, '', location.pathname + (query ? '?' + query : '') + location.hash)

		const inBrowser = () => {
			sessionStorage.setItem(IN_BROWSER, id)
			location.replace(asked)
		}
		pathOf(location.origin + page[1], id).then((path) => {
			const link = path && linkTo(location.origin + page[1], path)
			if (!link) {
				inBrowser()
				return
			}
			say('Opening ' + path.split('/').pop() + ' in the desktop app…')
			launch(link)
		}, inBrowser)
	}

	openById()

	document.addEventListener('click', (event) => {
		if (event.button !== 0 || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) {
			return
		}
		const target = event.target instanceof Element ? event.target : null
		// The name and the icon of a row open the file; its checkbox, menu and other columns don't.
		const opener = target?.closest('[data-cy-files-list-row-name-link], .files-list__row-name-link, .files-list__row-icon')
		// The row, not its name cell: the cell carries the same attribute with no value.
		const row = opener?.closest('[data-cy-files-list-row]')
		const name = row?.getAttribute('data-cy-files-list-row-name')
		// A row being renamed has a text field in its name: clicks there are for the field.
		if (!name || target.closest('input, form')) {
			return
		}
		const link = linkFor(name, window.location)
		if (!link) {
			return
		}
		event.preventDefault()
		event.stopImmediatePropagation()
		say('Opening ' + name + ' in the desktop app…')
		launch(link)
	}, true)
})()
