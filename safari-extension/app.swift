// The app Safari needs around an extension. Opening it shows the extension in Safari's settings.
import AppKit
import SafariServices

let app = NSApplication.shared
app.setActivationPolicy(.regular)
SFSafariApplication.showPreferencesForExtension(withIdentifier: "com.example.udincraft-safari.Extension") { error in
	DispatchQueue.main.async {
		if let error {
			app.activate(ignoringOtherApps: true)
			let alert = NSAlert()
			alert.messageText = "Safari doesn't show the extension yet"
			alert.informativeText = "In Safari, open Settings > Developer and tick \"Allow unsigned extensions\", then open this app again.\n\n" + error.localizedDescription
			alert.runModal()
		}
		app.terminate(nil)
	}
}
app.run()
