import AppKit
import UniformTypeIdentifiers
let args = CommandLine.arguments
let app = URL(fileURLWithPath: args[1])
let group = DispatchGroup()
for id in args.dropFirst(2) {
  guard let t = UTType(id) else { print("unknown type", id); continue }
  group.enter()
  NSWorkspace.shared.setDefaultApplication(at: app, toOpen: t) { err in
    print(id, err.map { "FAILED: \($0.localizedDescription)" } ?? "ok")
    group.leave()
  }
}
group.notify(queue: .main) { exit(0) }
RunLoop.main.run(until: Date().addingTimeInterval(60))
