// Purpose: selftest fixture — the hands in front of ViD's window on a Mac (docs/specs/LOCAL-APP-INSTALLER-SPEC.md, section 6): compiled with app/mac/main.swift and TEST, so that nothing of it is in the
// app that ships. Lines come in on standard input, an answer goes out for each as JSON: ready <JavaScript> and page <JavaScript>, in the one view or the other; front; quit; look light|dark; shot <file>;
// shown, which of the two views the window has, and its subtitle. The window is never put on the screen.
import Cocoa
import WebKit

extension Shell {
  func drive() {
    // opened again by macOS, after it was replaced: it leaves its version behind, and ends after six seconds
    if let f = ProcessInfo.processInfo.environment["HANDS"], isatty(0) == 0, fcntl(0, F_GETPATH, UnsafeMutablePointer<CChar>.allocate(capacity: 1100)) == 0 { try! (VERSION + " " + Bundle.main.bundlePath).write(toFile: f, atomically: true, encoding: .utf8); DispatchQueue.main.asyncAfter(deadline: .now() + 6) { exit(0) }; return }
    DispatchQueue.global().async { while let l = readLine() { DispatchQueue.main.async { self.hand(l) } }; DispatchQueue.main.async { exit(0) } } }
  func out(_ x: Any?) { let d = try! JSONSerialization.data(withJSONObject: ["is": x ?? NSNull()], options: [.fragmentsAllowed]); FileHandle.standardOutput.write(d + Data("\n".utf8)) }
  func hand(_ l: String) {
    let w = String(l.prefix { $0 != " " }), r = String(l.dropFirst(w.count + 1))
    switch w {
    case "ready", "page": (w == "ready" ? ready : page)!.evaluateJavaScript(r) { x, e in self.out(e == nil ? x : "error: \(e!)") }
    case "front": applicationDidBecomeActive(Notification(name: NSApplication.didBecomeActiveNotification)); out(true)
    case "quit": out(true); RunLoop.main.perform { NSApp.terminate(nil) }   // as from the menu: not from within the main queue, which the app waits on
    case "shown": out([window.contentView === ready ? "ready" : "page", mode, window.subtitle])
    case "look": NSApp.appearance = NSAppearance(named: r == "dark" ? .darkAqua : .aqua); out(true)
    case "shot": (window.contentView as! WKWebView).takeSnapshot(with: nil) { i, e in guard let i, let t = i.tiffRepresentation, let p = NSBitmapImageRep(data: t)?.representation(using: .png, properties: [:]) else { return self.out("error: \(String(describing: e))") }; try! p.write(to: URL(fileURLWithPath: r)); self.out(true) }
    default: out("no such hand") } }
}
