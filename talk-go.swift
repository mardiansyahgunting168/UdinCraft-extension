// Turns a running Nextcloud Talk to a conversation, through the app's debugging port (which only
// this computer can reach).
//
//   talk-go <port> <token>   show the conversation; exit 0 once Talk was told to
//   talk-go <port> --list    print the pages Talk has open
//
// Exit 2: nothing answers on the port (Talk isn't running, or was started without it).
// Exit 3: Talk answers but its main window isn't there yet (still starting, or not signed in).
import Foundation

let arguments = CommandLine.arguments
guard arguments.count == 3 else { exit(64) }
let port = arguments[1], what = arguments[2]

/// The pages Talk has open, or nil if nothing answers on the port.
func pages() -> [[String: Any]]? {
    var found: [[String: Any]]?
    let done = DispatchSemaphore(value: 0)
    var request = URLRequest(url: URL(string: "http://127.0.0.1:\(port)/json/list")!)
    request.timeoutInterval = 2
    URLSession.shared.dataTask(with: request) { data, _, _ in
        if let data { found = (try? JSONSerialization.jsonObject(with: data)) as? [[String: Any]] }
        done.signal()
    }.resume()
    done.wait()
    return found
}

guard let pages = pages() else { exit(2) }
if what == "--list" {
    for page in pages { print(page["type"] ?? "", page["url"] ?? "") }
    exit(0)
}
// The token goes into a script: only what a conversation's token is made of gets there.
guard !what.isEmpty, what.count <= 64, what.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber) }) else { exit(64) }

/// Talk's main window: the page that shows conversations (`…#/apps/spreed`, `…#/call/…`).
let main = pages.first { page in
    guard page["type"] as? String == "page", let url = page["url"] as? String else { return false }
    return url.contains("#/apps/spreed") || url.contains("#/call/")
}
guard let socket = (main?["webSocketDebuggerUrl"] as? String).flatMap(URL.init(string:)) else { exit(3) }

let task = URLSession.shared.webSocketTask(with: socket)
task.resume()
let message = ["id": 1, "method": "Runtime.evaluate", "params": ["expression": "location.hash = '#/call/\(what)'"]] as [String: Any]
let text = String(data: try! JSONSerialization.data(withJSONObject: message), encoding: .utf8)!
let answered = DispatchSemaphore(value: 0)
var told = false
task.send(.string(text)) { error in
    guard error == nil else { answered.signal(); return }
    task.receive { result in
        if case .success = result { told = true }
        answered.signal()
    }
}
_ = answered.wait(timeout: .now() + 5)
exit(told ? 0 : 3)
