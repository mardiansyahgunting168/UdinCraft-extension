// The native side of the Safari extension: opens the link that background.js sends, which macOS
// hands to its app (a udincraft:// link to artcraft-ext Open.app). Any other kind of link is refused.
// The answer says whether it was opened: it isn't when no app on this Mac takes the link.
import AppKit
import SafariServices

@objc(SafariWebExtensionHandler)
final class SafariWebExtensionHandler: NSObject, NSExtensionRequestHandling {
	func beginRequest(with context: NSExtensionContext) {
		let item = context.inputItems.first as? NSExtensionItem
		let message = item?.userInfo?[SFExtensionMessageKey] as? [String: Any]
		let link = message?["open"] as? String ?? ""
		var opened = false
		let allowed = ["udincraft://open?", "udincraft://file?", "udincraft://talk?token=", "whatsapp://", "spotify:", "claude://claude.ai/"]
		if allowed.contains(where: link.hasPrefix), let url = URL(string: link) {
			opened = NSWorkspace.shared.open(url)
		}
		let response = NSExtensionItem()
		response.userInfo = [SFExtensionMessageKey: ["opened": opened]]
		context.completeRequest(returningItems: [response])
	}
}
