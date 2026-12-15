// A page of a website whose desktop app is on this Mac opens in that app instead, and its tab
// closes (or goes back to the page before, if it has one). When the app isn't installed nothing
// opens the link, and the page loads as usual.
//
// To use one of these sites in Safari after all, deny it to the extension: Safari > Settings >
// Extensions > artcraft-ext > Edit Websites.
(() => {
	'use strict'
	if (window.top !== window) {
		return
	}
	const { hostname, pathname } = location
	const params = new URLSearchParams(location.search)

	/** The whatsapp:// link for a chat with `phone` (digits), with the text the page asks for. */
	const chat = (phone) => {
		const text = params.get('text')
		return 'whatsapp://send?phone=' + phone.replace(/\D/g, '') + (text ? '&text=' + encodeURIComponent(text) : '')
	}

	let link = null
	if (hostname === 'wa.me') {
		const phone = /^\/\+?(\d{5,20})\/?$/.exec(pathname)
		link = phone && chat(phone[1])
	} else if (hostname === 'web.whatsapp.com' || hostname === 'api.whatsapp.com') {
		const phone = pathname === '/send' || pathname === '/send/' ? params.get('phone') : null
		link = phone ? chat(phone) : hostname === 'web.whatsapp.com' && pathname === '/' ? 'whatsapp://' : null
	} else if (hostname === 'open.spotify.com') {
		const item = /^\/(?:intl-[a-z-]+\/)?(track|album|artist|playlist|show|episode)\/([A-Za-z0-9]+)\/?$/.exec(pathname)
		link = item && 'spotify:' + item[1] + ':' + item[2]
	} else if (hostname === 'claude.ai') {
		// Only a conversation: sign-in and the other pages are for the browser.
		link = /^\/(?:new|chat\/[0-9a-f-]{36})\/?$/.test(pathname) ? 'claude://claude.ai' + pathname : null
	}
	if (!link) {
		return
	}
	const closeTab = history.length <= 1
	browser.runtime.sendMessage({ open: link, closeTab }).then((answer) => {
		if (answer?.opened && !closeTab) {
			history.back()
		}
	}, () => {})
})()
