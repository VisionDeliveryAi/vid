// Purpose: ViD in a window of its own on a Mac (docs/specs/LOCAL-APP-INSTALLER-SPEC.md): the window, the look for Apple's tools, the page "Getting ViD ready" (setup.html, with setup.py behind it), and
// ViD's app from the installed plugin, started and ended as a child. It holds no text and no rule of ViD's method (I1), and starts nothing on this computer that setup.html has no button for (I6).
import Cocoa
import WebKit

let VERSION = Bundle.main.object(forInfoDictionaryKey: "ViDVersion") as? String ?? "0"
if CommandLine.arguments.dropFirst() == ["--version"] { print(VERSION); exit(0) }   // how a new one shows that it starts on this Mac, before it takes the place of the old
signal(SIGPIPE, SIG_IGN)

/// A program, found on the PATH, and what it printed. `done` is called on the main thread.
@discardableResult func run(_ a: [String], _ done: @escaping (Int32, String) -> Void) -> Process {
  let p = Process(), o = Pipe(); p.executableURL = URL(fileURLWithPath: "/usr/bin/env"); p.arguments = a; p.standardOutput = o; p.standardError = FileHandle.nullDevice; p.standardInput = FileHandle.nullDevice
  do { try p.run() } catch { DispatchQueue.main.async { done(127, "") }; return p }
  DispatchQueue.global().async { let d = o.fileHandleForReading.readDataToEndOfFile(); p.waitUntilExit(); DispatchQueue.main.async { done(p.terminationStatus, String(decoding: d, as: UTF8.self)) } }
  return p }

final class Shell: NSObject, NSApplicationDelegate, NSWindowDelegate, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler {
  let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1240, height: 820), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
  var ready: WKWebView!, page: WKWebView!   // "Getting ViD ready", and the app's own pages; only the first has the channel
  var app: Process?, orders: FileHandle?, home = "", folder = "", leaving = false, ending = "quit", tried = false
  var works = false, loaded = false, waits = "", state: [String: Any] = ["mode": "look"]   // mode: look, first, asked (from the app's page), update, taken, ended
  var mode: String { get { state["mode"] as! String } set { state["mode"] = newValue } }

  func applicationDidFinishLaunching(_ n: Notification) {
    let c = WKWebViewConfiguration(); c.websiteDataStore = .nonPersistent(); c.userContentController.add(self, name: "vid"); ready = view(c)
    let d = WKWebViewConfiguration(); d.websiteDataStore = .nonPersistent(); page = view(d); page.uiDelegate = self
    window.title = "ViD"; window.isReleasedWhenClosed = false; window.isRestorable = false; window.minSize = NSSize(width: 420, height: 420); window.delegate = self; window.center()
    let f = Bundle.main.url(forResource: "setup", withExtension: "html")!; ready.loadFileURL(f, allowingReadAccessTo: f); show(ready); front(); look()
    #if TEST
    drive()
    #endif
  }

  func view(_ c: WKWebViewConfiguration) -> WKWebView { let v = WKWebView(frame: .zero, configuration: c); v.navigationDelegate = self; v.setValue(false, forKey: "drawsBackground"); return v }
  func show(_ v: WKWebView) { if window.contentView !== v { window.contentView = v; window.makeFirstResponder(v) } }
  func front() {
    #if !TEST
    NSApp.activate(ignoringOtherApps: true); window.makeKeyAndOrderFront(nil)
    #endif
  }

  // --- "Getting ViD ready": what is there, and what a press does ---
  func tell() { if loaded { ready.callAsyncJavaScript("show(s)", arguments: ["s": state.merging(["works": works, "back": app != nil]) { $1 }], in: nil, in: .page) } }
  /// Looks at all four lines, and goes on to the app when one program has all it needs.
  func look() {
    if works { return }; works = true; waits = ""
    run(["xcode-select", "-p"]) { c, o in
      let d = o.trimmingCharacters(in: .whitespacesAndNewlines), has = c == 0 && ["git", "python3"].allSatisfy { FileManager.default.isExecutableFile(atPath: d + "/usr/bin/" + $0) }
      if !has { self.works = false; if self.mode == "look" { self.mode = "first" }; self.state["tools"] = false; self.state["check"] = nil; return self.tell() }
      self.setup(["check", VERSION] + (self.mode == "asked" ? ["both"] : [])) { r in self.works = false; self.state["tools"] = true; self.state["check"] = r
        if self.app != nil, let b = r["beside"] as? [String], let t = try? JSONSerialization.data(withJSONObject: b) { self.order("beside " + String(decoding: t, as: UTF8.self)) }   // a program installed meanwhile
        if ["look", "first", "taken", "ended"].contains(self.mode), let s = r["start"] as? [String: Any] { return self.replace(s, self.waits == "show") }
        if self.mode != "asked" && self.mode != "update" { self.mode = "first" }; self.tell(); if !self.waits.isEmpty { self.press(self.waits) } } } }
  func setup(_ a: [String], _ done: @escaping ([String: Any]) -> Void) {
    run(["python3", "-I", Bundle.main.path(forResource: "setup", ofType: "py")!] + a) { _, o in done((try? JSONSerialization.jsonObject(with: Data(o.utf8))) as? [String: Any] ?? ["none": true]) } }

  static let steps: Set = ["claude-install", "codex-install", "claude-signin", "claude-console", "codex-signin", "claude-add", "codex-add", "claude-update", "codex-update"]   // setup.py's
  func userContentController(_ c: WKUserContentController, didReceive m: WKScriptMessage) {
    guard m.webView === ready, m.frameInfo.isMainFrame, let b = m.body as? String else { return }
    if b == "loaded" { loaded = true; return tell() }
    if works { if state["step"] == nil { waits = b }; return }   // pressed while ViD looks: done when it has looked
    press(b) }
  func press(_ b: String) {
    state["said"] = nil
    if b == "again" { look() } else if b == "back" && app != nil { show(page) } else if b == "show" && mode == "taken" { start(show: true) } else if b == "goon" && mode == "update" { mode = "first"; look() }
    else if b == "tools" { run(["xcode-select", "--install"]) { c, _ in self.state["said"] = ["step": b, "ok": c == 0]; self.tell() } }
    else if b == "codex-update" && app != nil { ending = "update"; order(ending) }   // it removes files in use: the app ends first, and its page has the button again
    else if Shell.steps.contains(b) { works = true; state["step"] = b; state["pressed"] = true; tell()
      setup([b]) { r in self.works = false; self.state["step"] = nil; self.state["said"] = r.merging(["step": b]) { $1 }; if self.mode == "update" && r["ok"] as? Bool == true { self.mode = "first" }; if self.mode == "update" { self.tell() } else { self.look() } } } }

  // --- the app from the plugin, a child of this one: it gives its address through the pipe ---
  func start(show again: Bool = false) {
    guard app == nil, let s = (state["check"] as? [String: Any])?["start"] as? [String: Any], let f = s["app"] as? String, let b = s["beside"] as? [String] else { return }
    let p = Process(), o = Pipe(), i = Pipe(); p.executableURL = URL(fileURLWithPath: "/usr/bin/env"); p.arguments = ["python3", f, "--shell"]; p.standardOutput = o; p.standardInput = i; p.standardError = FileHandle.nullDevice; p.currentDirectoryURL = URL(fileURLWithPath: "/")
    guard (try? p.run()) != nil else { mode = "ended"; return tell() }
    app = p; orders = i.fileHandleForWriting; let t = try! JSONSerialization.data(withJSONObject: ["folder": folder, "beside": b, "show": again] as [String: Any]); order(String(decoding: t, as: UTF8.self)); folder = ""
    DispatchQueue.global().async { let h = fdopen(dup(o.fileHandleForReading.fileDescriptor), "r"); var l: UnsafeMutablePointer<CChar>?, n = 0, last = ""
      while getline(&l, &n, h) > 0 { last = String(cString: l!).trimmingCharacters(in: .newlines); let w = last; DispatchQueue.main.async { self.heard(w) } }
      free(l); fclose(h); p.waitUntilExit(); DispatchQueue.main.async { self.over(last) } } }
  func order(_ l: String) { try? orders?.write(contentsOf: Data((l + "\n").utf8)) }
  func heard(_ l: String) {
    if l.hasPrefix("open "), let u = URL(string: String(l.dropFirst(5))), u.scheme == "http", u.host == "127.0.0.1", let p = u.port { home = "http://127.0.0.1:\(p)"; mode = "first"; page.load(URLRequest(url: u)); show(page); front() }
    else if l == "busy" { let a = NSAlert(); a.messageText = "An answer is running. Quitting stops it."; a.addButton(withTitle: "Quit and stop it"); a.addButton(withTitle: "Go on")
      if a.runModal() == .alertFirstButtonReturn { order(ending + " sure") } else if leaving { leaving = false; NSApp.reply(toApplicationShouldTerminate: false) } } }
  func over(_ last: String) {
    app = nil; orders = nil; home = ""
    if leaving { return NSApp.reply(toApplicationShouldTerminate: true) }; if last == "quit" { return NSApp.terminate(nil) }
    mode = last == "taken" ? "taken" : last == "update" ? "update" : last == "again" ? "look" : "ended"; state["pressed"] = nil; page.loadHTMLString("", baseURL: nil); show(ready); if mode == "look" { look() } else { tell() } }

  // --- this shell and the one in the plugin (I8): the new one takes the place of the old in one step, or not at all ---
  func replace(_ s: [String: Any], _ again: Bool) {
    guard !tried, let r = s["newer"] as? [String: String], let zip = r["zip"], let v = r["version"] else { return start(show: again) }
    tried = true; let here = Bundle.main.bundleURL, no = { (d: URL?) in if let d { try? FileManager.default.removeItem(at: d) }; self.window.subtitle = "A newer window for ViD is there, but it could not be put in the place of this one"; self.start(show: again) }
    guard let d = try? FileManager.default.url(for: .itemReplacementDirectory, in: .userDomainMask, appropriateFor: here, create: true) else { return no(nil) }
    let new = d.appendingPathComponent("ViD.app"); works = true
    run(["ditto", "-x", "-k", zip, d.path]) { c, _ in run(c == 0 ? ["codesign", "--verify", "--strict", new.path] : ["false"]) { g, _ in run(g == 0 ? [new.path + "/Contents/MacOS/ViD", "--version"] : ["false"]) { e, o in   // none is run that is not whole
      self.works = false; guard e == 0, o == v + "\n", renamex_np(new.path, here.path, UInt32(RENAME_SWAP)) == 0 else { return no(d) }
      let k = NSWorkspace.OpenConfiguration(); k.createsNewApplicationInstance = true; k.promptsUserIfNeeded = false
      #if TEST
      k.environment = ProcessInfo.processInfo.environment
      #endif
      // the old one goes only when the new one has stayed open; if it cannot be put back, it is kept where it lies
      let then = { (a: NSRunningApplication?, x: Error?) in DispatchQueue.main.async { if x == nil { self.window.orderOut(nil) } }; DispatchQueue.main.asyncAfter(deadline: .now() + (x == nil ? 3 : 0)) {
        if x == nil, a?.isTerminated == false { try? FileManager.default.removeItem(at: d); exit(0) }
        self.front(); if renamex_np(new.path, here.path, UInt32(RENAME_SWAP)) == 0 { no(d) } else { no(nil); self.window.subtitle = "The ViD that worked is kept at " + new.path } } }
      if self.folder.isEmpty { NSWorkspace.shared.openApplication(at: here, configuration: k, completionHandler: then) } else { NSWorkspace.shared.open([URL(fileURLWithPath: self.folder)], withApplicationAt: here, configuration: k, completionHandler: then) } } } } }

  // --- where a link leads: the app's own address stays here, the web goes to the browser, all else nowhere ---
  func webView(_ v: WKWebView, decidePolicyFor a: WKNavigationAction, decisionHandler go: @escaping (WKNavigationActionPolicy) -> Void) {
    guard let u = a.request.url else { return go(.cancel) }; let s = u.absoluteString
    if v === ready { return go(u.isFileURL && !loaded ? .allow : .cancel) }
    if a.targetFrame?.isMainFrame == false { return go(s.hasPrefix("http://127.0.0.1:") || s.hasPrefix("about:") ? .allow : .cancel) }
    if s == "about:blank" || !home.isEmpty && s.hasPrefix(home + "/") && a.targetFrame != nil { return go(.allow) }
    go(.cancel); if a.navigationType != .linkActivated || !a.sourceFrame.isMainFrame { return }
    if s == "vid:ready" { mode = "asked"; show(ready); tell(); look() } else if ["http", "https"].contains(u.scheme) { NSWorkspace.shared.open(u) } }
  func webView(_ v: WKWebView, createWebViewWith c: WKWebViewConfiguration, for a: WKNavigationAction, windowFeatures f: WKWindowFeatures) -> WKWebView? { nil }
  func webViewWebContentProcessDidTerminate(_ v: WKWebView) { if v === ready { loaded = false }; v.reload() }

  // --- the app among the others: its menu, the Dock, quitting ---
  func applicationDidBecomeActive(_ n: Notification) { if window.contentView === ready && !["look", "update"].contains(mode) { look() } }
  func applicationShouldHandleReopen(_ a: NSApplication, hasVisibleWindows v: Bool) -> Bool { front(); return true }
  func application(_ a: NSApplication, open l: [URL]) { guard let u = l.first, u.isFileURL, !u.path.contains("\n") else { return }; if app != nil { order("open " + u.path) } else { folder = u.path }; if ready != nil { front() } }
  func applicationShouldTerminate(_ a: NSApplication) -> NSApplication.TerminateReply { if app == nil { return .terminateNow }; if !leaving { leaving = true; ending = "quit"; order(ending) }; return .terminateLater }
  func menu() { let m = NSMenu()
    for (t, l) in [("ViD", [("About ViD", #selector(NSApplication.orderFrontStandardAboutPanel(_:)), ""), ("Hide ViD", #selector(NSApplication.hide(_:)), "h"), ("Quit ViD", #selector(NSApplication.terminate(_:)), "q")]),
      ("Edit", [("Undo", Selector(("undo:")), "z"), ("Redo", Selector(("redo:")), "Z"), ("Cut", #selector(NSText.cut(_:)), "x"), ("Copy", #selector(NSText.copy(_:)), "c"), ("Paste", #selector(NSText.paste(_:)), "v"), ("Select All", #selector(NSText.selectAll(_:)), "a")]),
      ("Window", [("Minimize", #selector(NSWindow.performMiniaturize(_:)), "m"), ("Close", #selector(NSWindow.performClose(_:)), "w")])] { let i = NSMenuItem(), s = NSMenu(title: t); for (w, f, k) in l { s.addItem(withTitle: w, action: f, keyEquivalent: k) }; i.submenu = s; m.addItem(i) }
    NSApp.mainMenu = m }
}

let shell = Shell(); NSApplication.shared.delegate = shell; shell.menu()
#if TEST
NSApp.setActivationPolicy(.prohibited)
#else
NSApp.setActivationPolicy(.regular)
#endif
NSApp.run()
