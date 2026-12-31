// Purpose: ViD in a window of its own on a Mac (docs/specs/LOCAL-APP-INSTALLER-SPEC.md): the window, the look for Apple's tools, the page "Getting ViD ready" (setup.html, with setup.py behind it), and
// ViD's app from the installed plugin, started and ended as a child; and what is said into the microphone, as words for the app's page (docs/specs/APP-VOICE-SPEC.md, V1, V2). It holds no text and no rule of ViD's method (I1), and starts nothing on this computer that setup.html has no button for (I6).
import AVFoundation
import Cocoa
import Speech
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

/// One listening, from a press to its end: Apple's recogniser of macOS 26, on this Mac alone. The sound goes from the microphone into it and is gone. `tell` gets the words so far, and once the end: "" as asked, "no" macOS does not
/// allow the microphone, "none" there is none, "error".
@available(macOS 26, *) @MainActor final class Voice {
  static let english = Locale(identifier: "en-US")
  static var form: AVAudioFormat?   // what the recogniser wants to get: asked for beforehand, so that nothing stands between macOS's yes and the microphone
  static func recognise() -> SpeechTranscriber { SpeechTranscriber(locale: english, preset: .progressiveTranscription) }
  static func can() async -> Bool { guard SpeechTranscriber.isAvailable, await SpeechTranscriber.installedLocales.contains(where: { $0.identifier(.bcp47) == "en-US" }) else { return false }; form = await SpeechAnalyzer.bestAvailableAudioFormat(compatibleWith: [recognise()]); return form != nil }   // nothing is ever loaded
  var tell: ([String: Any]) -> Void
  var engine: AVAudioEngine?, seen: NSObjectProtocol?, recogniser: SpeechAnalyzer?, feed: AsyncStream<AnalyzerInput>.Continuation?, mic = "", why = "", on: Date?, asks = false, sound = false, words = false, ready = false, stopped = false, over = false
  init(_ t: @escaping ([String: Any]) -> Void) { tell = t }
  func start() { Task {
    if over { return }; guard await allowed() else { return end("no") }; if over { return }   // a stop before macOS had answered: the microphone stays off
    do {
      let (heard, into) = AsyncStream.makeStream(of: AnalyzerInput.self); feed = into; if try !listen() { return end("none") }
      on = Date(); tell(["on": true]); DispatchQueue.main.asyncAfter(deadline: .now() + 6) { if !self.sound { self.stop() } }
      #if TEST
      await hold()
      #endif
      let t = Voice.recognise(), a = SpeechAnalyzer(modules: [t]); recogniser = a   // it begins with the first sound there was, which `heard` has kept
      Task { var said = ""; do { for try await r in t.results { let w = String(r.text.characters); if r.isFinal { said += w }; let now = r.isFinal ? "" : w; words = !(said + now).allSatisfy(\.isWhitespace); if !over { tell(["said": said, "now": now]) } }; end(!stopped ? "error" : !why.isEmpty ? why : words ? "" : "unheard") } catch { end("error") } }
      try await a.start(inputSequence: heard); ready = true; if stopped { last() }
    } catch { end("error") } } }
  /// macOS's answer. Its question may never be seen, or never be answered: the page is told that it is out.
  func allowed() async -> Bool { let s = status(); if s != .notDetermined { return s == .authorized }; asks = true; tell(["asks": true]); let y = await ask(); asks = false; return y }
  /// The microphone goes off at once; the end is told after the last words, and at the latest after five seconds. Where there was no sound it is told at once.
  func stop(_ w: String = "") { if stopped { return }; stopped = true; why = w; off(); guard sound else { return end(!why.isEmpty ? why : asks ? "asked" : on.map { $0.timeIntervalSinceNow < -2 } == true ? "silent" : "early") }
    feed?.finish(); if ready { last() }; DispatchQueue.main.asyncAfter(deadline: .now() + 5) { self.end("late") } }
  /// The microphone is gone while it listens, and there is no other: what was said is still written down.
  func lost() { stop(sound ? "error" : "none") }
  func last() { Task { do { try await recogniser?.finalizeAndFinishThroughEndOfInput() } catch { end("error") } } }
  func end(_ w: String) { if over { return }; over = true; stopped = true; off(); feed?.finish(); tell(["end": w, "mic": mic]); Task { await recogniser?.cancelAndFinishNow() } }
  /// How loud a piece was. One of nothing but zeros is no sound.
  func loud(_ p: Float) { if p > 0, !stopped { sound = true; tell(["level": p]) } }
  #if !TEST
  func status() -> AVAuthorizationStatus { AVCaptureDevice.authorizationStatus(for: .audio) }
  func ask() async -> Bool { await AVCaptureDevice.requestAccess(for: .audio) }   // the one question macOS asks
  func listen() throws -> Bool { off(); let e = AVAudioEngine(), i = e.inputNode, f = i.outputFormat(forBus: 0); guard f.sampleRate > 0, f.channelCount > 0, let into = feed, let t = Voice.form.flatMap({ Voice.tap(f, $0, into) { [weak self] p in DispatchQueue.main.async { self?.loud(p) } } }) else { return false }
    mic = AVCaptureDevice.default(for: .audio)?.localizedName ?? ""; engine = e; Voice.put(t, i, f); e.prepare(); try e.start()
    seen = NotificationCenter.default.addObserver(forName: .AVAudioEngineConfigurationChange, object: e, queue: nil) { [weak self] _ in DispatchQueue.main.async { self?.again() } }; return true }   // not within the notice itself: there the engine may not be let go
  /// Another microphone was plugged in, or the one there was taken out: on with what there is.
  func again() { guard !stopped, engine?.isRunning == false else { return }; if (try? listen()) != true { lost() } }
  func off() { if let e = engine { e.inputNode.removeTap(onBus: 0); e.stop(); engine = nil }; if let s = seen { NotificationCenter.default.removeObserver(s); seen = nil } }
  #endif
  // called on the sound's own thread, so neither is made on the window's
  nonisolated static func put(_ t: @escaping (AVAudioPCMBuffer) -> Void, _ i: AVAudioInputNode, _ f: AVAudioFormat) { i.installTap(onBus: 0, bufferSize: 4096, format: f) { b, _ in t(b) } }
  nonisolated static func tap(_ from: AVAudioFormat, _ to: AVAudioFormat, _ into: AsyncStream<AnalyzerInput>.Continuation, _ loud: @escaping (Float) -> Void) -> ((AVAudioPCMBuffer) -> Void)? {
    guard let c = AVAudioConverter(from: from, to: to) else { return nil }; if from.channelCount > 1 { c.channelMap = [0] }   // the first channel alone, and its loudness
    return { b in if let d = b.floatChannelData { loud((0..<Int(b.frameLength)).reduce(Float(0)) { max($0, abs(d[0][$1 * b.stride])) }) }; guard let o = AVAudioPCMBuffer(pcmFormat: to, frameCapacity: AVAudioFrameCount(Double(b.frameLength) * to.sampleRate / from.sampleRate) + 64) else { return }; nonisolated(unsafe) var given = false; nonisolated(unsafe) let x = b
      c.convert(to: o, error: nil) { _, s in if given { s.pointee = .noDataNow; return nil }; given = true; s.pointee = .haveData; return x }; if o.frameLength > 0 { into.yield(AnalyzerInput(buffer: o)) } } }
}

final class Shell: NSObject, NSApplicationDelegate, NSWindowDelegate, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler {
  let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1240, height: 820), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
  var ready: WKWebView!, page: WKWebView!   // "Getting ViD ready", and the app's own pages; only the first has the channel "vid", only the second "voice"
  var app: Process?, orders: FileHandle?, home = "", folder = "", leaving = false, ending = "quit", tried = false
  var voice: AnyObject?, able = false   // the Voice that listens or ends now, and whether this Mac has one
  var works = false, loaded = false, waits = "", state: [String: Any] = ["mode": "look"]   // mode: look, first, asked (from the app's page), update, taken, ended
  var mode: String { get { state["mode"] as! String } set { state["mode"] = newValue } }

  func applicationDidFinishLaunching(_ n: Notification) {
    let c = WKWebViewConfiguration(); c.websiteDataStore = .nonPersistent(); c.userContentController.add(self, name: "vid"); ready = view(c)
    let d = WKWebViewConfiguration(); d.websiteDataStore = .nonPersistent(); d.userContentController.add(self, name: "voice"); page = view(d); page.uiDelegate = self
    window.title = "ViD"; window.isReleasedWhenClosed = false; window.isRestorable = false; window.minSize = NSSize(width: 420, height: 420); window.delegate = self; window.center()
    let f = Bundle.main.url(forResource: "setup", withExtension: "html")!; ready.loadFileURL(f, allowingReadAccessTo: f); show(ready); front(); look()
    #if TEST
    drive()
    #endif
  }

  func view(_ c: WKWebViewConfiguration) -> WKWebView { let v = WKWebView(frame: .zero, configuration: c); v.navigationDelegate = self; v.setValue(false, forKey: "drawsBackground"); return v }
  func show(_ v: WKWebView) { if v !== page { speak("stop") }; if window.contentView !== v { window.contentView = v; window.makeFirstResponder(v) } }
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
    if m.name == "voice" { if m.webView === page, m.frameInfo.isMainFrame, !home.isEmpty, "\(m.frameInfo.securityOrigin.protocol)://\(m.frameInfo.securityOrigin.host):\(m.frameInfo.securityOrigin.port)" == home, let b = m.body as? String { speak(b) }; return }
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

  // --- speaking instead of typing: the page asks for a start or a stop, and gets `can`, what it waits for (`asks`, `on`), the loudness, the words so far, or the end and its reason. No step of the setup and no command begins here ---
  var sight: Bool {
    #if TEST
    return window.contentView === page
    #else
    return window.contentView === page && window.isVisible && !window.isMiniaturized && !NSApp.isHidden
    #endif
  }
  func pass(_ x: [String: Any]) { page.callAsyncJavaScript("voice(x)", arguments: ["x": x], in: nil, in: .page) }
  func speak(_ w: String) {
    guard #available(macOS 26, *) else { return }; if w == "stop" { (voice as? Voice)?.stop() }; guard w == "start", voice == nil else { return }
    guard able, sight else { return pass(["end": "early"]) }; let v = Voice { x in if x["end"] != nil { self.voice = nil }; self.pass(x) }; voice = v; v.start() }
  /// Another page, or the same one anew, knows nothing of what was begun: the microphone goes off, and nothing more of it is told.
  func webView(_ v: WKWebView, didStartProvisionalNavigation n: WKNavigation!) { if v === page, #available(macOS 26, *), let l = voice as? Voice { l.tell = { _ in }; l.stop(); voice = nil } }
  func webView(_ v: WKWebView, didFinish n: WKNavigation!) { if v === page, !home.isEmpty, #available(macOS 26, *) { Task { able = await Voice.can(); if able { pass(["can": true]) } } } }
  func windowWillClose(_ n: Notification) { speak("stop") }
  func windowWillMiniaturize(_ n: Notification) { speak("stop") }
  func applicationWillHide(_ n: Notification) { speak("stop") }

  // --- the app from the plugin, a child of this one: it gives its address through the pipe ---
  func start(show again: Bool = false) {
    guard app == nil, let s = (state["check"] as? [String: Any])?["start"] as? [String: Any], let f = s["app"] as? String, let b = s["beside"] as? [String] else { return }
    let p = Process(), o = Pipe(), i = Pipe(); p.executableURL = URL(fileURLWithPath: "/usr/bin/env"); p.arguments = ["python3", f, "--shell"]; p.standardOutput = o; p.standardInput = i; p.standardError = FileHandle.nullDevice; p.currentDirectoryURL = URL(fileURLWithPath: "/")
    guard (try? p.run()) != nil else { mode = "ended"; return tell() }
    app = p; orders = i.fileHandleForWriting; let t = try! JSONSerialization.data(withJSONObject: ["folder": folder, "beside": b, "show": again, "ends": true] as [String: Any]); order(String(decoding: t, as: UTF8.self)); folder = ""
    DispatchQueue.global().async { let h = fdopen(dup(o.fileHandleForReading.fileDescriptor), "r"); var l: UnsafeMutablePointer<CChar>?, n = 0, last = ""
      while getline(&l, &n, h) > 0 { last = String(cString: l!).trimmingCharacters(in: .newlines); let w = last; DispatchQueue.main.async { self.heard(w) } }
      free(l); fclose(h); p.waitUntilExit(); DispatchQueue.main.async { self.over(last) } } }
  func order(_ l: String) { try? orders?.write(contentsOf: Data((l + "\n").utf8)) }
  func heard(_ l: String) {
    if l.hasPrefix("open "), voice != nil { speak("stop"); DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { self.heard(l) }; return }   // another project is opened from outside: the last words first, five seconds at most
    if l.hasPrefix("open "), let u = URL(string: String(l.dropFirst(5))), u.scheme == "http", u.host == "127.0.0.1", let p = u.port { home = "http://127.0.0.1:\(p)"; mode = "first"; page.load(URLRequest(url: u)); show(page); front() }
    else if l == "busy" || l.hasPrefix("busy ") {   // with the app's own words, where it has some: while it builds (DELIVERY-RUN-SPEC E6)
      let w = (try? JSONSerialization.jsonObject(with: Data(l.dropFirst(5).utf8))) as? [String: String] ?? [:], a = NSAlert(); a.messageText = w["words"] ?? "An answer is running. Quitting stops it."; a.addButton(withTitle: w["yes"] ?? "Quit and stop it"); a.addButton(withTitle: w["no"] ?? "Go on")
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
  func webViewWebContentProcessDidTerminate(_ v: WKWebView) { if v === page { speak("stop") }; if v === ready { loaded = false }; v.reload() }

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
