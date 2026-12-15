// Passes a link to a desktop app from a content script to the app (handler.swift), which opens it.
// A page can't open such a link itself in Safari without a question on every click.
browser.runtime.onMessage.addListener((message, sender) => {
	if (sender.id !== browser.runtime.id || typeof message?.open !== 'string') {
		return undefined
	}
	// Safari sends this to the app the extension is in, whatever the name given.
	return browser.runtime.sendNativeMessage('com.example.udincraft-safari', { open: message.open }).then((answer) => {
		// A page can't close its own tab. One that stays open (the link wasn't opened) keeps its
		// "open it in the browser instead" button.
		if (answer?.opened && message.closeTab && sender.tab) {
			browser.tabs.remove(sender.tab.id)
		}
		return answer
	})
})
