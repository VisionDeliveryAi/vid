// Purpose: selftest fixture — the hands in front of ViD's window on a Mac (docs/specs/LOCAL-APP-INSTALLER-SPEC.md, section 6): compiled with app/mac/main.swift and TEST, so that nothing of it is in the
// app that ships. Lines come in on standard input, an answer goes out for each as JSON: ready <JavaScript> and page <JavaScript>, in the one view or the other; front; quit; look light|dark; shot <file>;
// speak, where the sound comes from in the place of the microphone (a recording) and what macOS says about it (yes, no, none: there is no microphone, or wait, until "allow"), then how the microphone is: its channels, "zeros" before the recording for so many seconds, or "second", the sound on its second channel alone; hold, how long the recogniser takes to start; unplug, the microphone goes while it listens; mic: whether it is on, how often it was, and whether the window can; away, the window
// closed, minimised, hidden or on its other page; home, the app's address as the window knows it; heard, a line as from the app;
// shown, which of the two views the window has, and its subtitle. The window is never put on the screen.
import AVFoundation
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
    case "speak": let p = r.split(separator: " ", maxSplits: 1); Hands.says = String(p[0]); Hands.recording = p.count > 1 ? String(p[1]) : ""; Hands.channels = 2; Hands.zeros = 0; Hands.second = false; Hands.held = 0; out(true)
    case "one": Hands.channels = 1; out(true)
    case "zeros": Hands.zeros = Double(r)!; out(true)
    case "second": Hands.second = true; out(true)
    case "unplug": if #available(macOS 26, *) { (voice as? Voice)?.lost() }; out(true)
    case "hold": Hands.held = Double(r)!; out(true)
    case "allow": Hands.says = "yes"; out(true)
    case "mic": out([Hands.on, Hands.starts, able])
    case "heard": heard(r); out(true)
    case "home": out(home); if !r.isEmpty { home = r }
    case "away": switch r { case "closed": windowWillClose(Notification(name: NSWindow.willCloseNotification)); case "minimised": windowWillMiniaturize(Notification(name: NSWindow.willMiniaturizeNotification)); case "hidden": applicationWillHide(Notification(name: NSApplication.willHideNotification)); default: show(r == "page" ? page : ready) }; out(true)
    default: out("no such hand") } }
}

/// In the place of the microphone: a recording, as a microphone gives it, 48,000 a second, two channels or one, in pieces of 4,096. The microphone itself is not in this build.
@MainActor enum Hands { static var says = "no", recording = "", channels: AVAudioChannelCount = 2, zeros = 0.0, second = false, held = 0.0, on = false, starts = 0, whose: ObjectIdentifier? }
@available(macOS 26, *) extension Voice {
  func status() -> AVAuthorizationStatus { Hands.says == "wait" ? .notDetermined : Hands.says == "no" ? .denied : .authorized }
  func ask() async -> Bool { while Hands.says == "wait" { try? await Task.sleep(for: .milliseconds(50)) }; return Hands.says != "no" }
  func hold() async { if Hands.held > 0 { try? await Task.sleep(for: .seconds(Hands.held)) } }
  func listen() throws -> Bool {
    if Hands.says == "none" { return false }; mic = "Test microphone"; let file = try AVAudioFile(forReading: URL(fileURLWithPath: Hands.recording)), form = AVAudioFormat(standardFormatWithSampleRate: 48000, channels: Hands.channels)!, up = AVAudioConverter(from: file.processingFormat, to: form)!, t = Voice.tap(form, Voice.form!, feed!) { p in DispatchQueue.main.async { self.loud(p) } }!, from = Date() + Hands.zeros, second = Hands.second
    Hands.on = true; Hands.whose = ObjectIdentifier(self); Hands.starts += 1; nonisolated(unsafe) var ended = false
    Task { while Hands.on, Hands.whose == ObjectIdentifier(self) { let o = AVAudioPCMBuffer(pcmFormat: form, frameCapacity: 4096)!; if ended || Date() < from { o.frameLength = 4096 } else {   // zeros, before the recording and once it has ended
        up.convert(to: o, error: nil) { n, s in let b = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: n)!; if file.framePosition >= file.length || (try? file.read(into: b, frameCount: n)) == nil || b.frameLength == 0 { ended = true; s.pointee = .endOfStream; return nil }; s.pointee = .haveData; return b } }
      if second, let d = o.floatChannelData { for i in 0..<Int(o.frameLength) { d[0][i] = 0 } }
      if o.frameLength > 0 { t(o) }; try? await Task.sleep(for: .milliseconds(30)) } }
    return true }
  func off() { if Hands.whose == ObjectIdentifier(self) { Hands.on = false } }
}
