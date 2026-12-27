import AppKit
import WebKit

let names = ["Kodok", "Kapibara", "Lobster", "Walrus"]
let tints = [("Hijau", "#7ccf4e"), ("Toska", "#35c2b0"), ("Biru", "#4f9df5"), ("Ungu", "#ab8cf2"), ("Merah muda", "#ff9fbf"), ("Merah", "#ef5b5b"), ("Jingga", "#ff9a3d"), ("Kuning", "#ffd145"), ("Abu-abu", "#a9b4bd"), ("Cokelat", "#c08a5a")]
let sizes = [50, 75, 100, 125, 150, 200]

func colour(_ hex: String) -> NSColor {
  let v = Int(hex.dropFirst(), radix: 16) ?? 0; return NSColor(srgbRed: CGFloat(v >> 16 & 255) / 255, green: CGFloat(v >> 8 & 255) / 255, blue: CGFloat(v & 255) / 255, alpha: 1)
}

final class App: NSObject, NSApplicationDelegate, WKNavigationDelegate {
  let panel = NSPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
  let web = WKWebView(), item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength), prefs = UserDefaults.standard
  var skin: Int { min(max(prefs.integer(forKey: "karakter"), 0), names.count - 1) }
  var size: Int { let v = prefs.integer(forKey: "ukuran"); return v == 0 ? 100 : min(max(v, 50), 200) }
  var tint: String { // one colour per character; anything but #rrggbb means its own colours
    let v = prefs.string(forKey: "warna\(skin)") ?? ""; return v.range(of: "^#[0-9a-f]{6}$", options: .regularExpression) == nil ? "" : v }

  func applicationDidFinishLaunching(_ n: Notification) {
    panel.isOpaque = false; panel.backgroundColor = .clear; panel.hasShadow = false; panel.hidesOnDeactivate = false
    panel.ignoresMouseEvents = true; panel.level = .statusBar
    panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
    web.setValue(false, forKey: "drawsBackground"); web.navigationDelegate = self; panel.contentView = web
    follow()
    let page = Bundle.main.url(forResource: "overlay", withExtension: "html")!
    web.loadFileURL(URL(string: page.absoluteString + "#tempel")!, allowingReadAccessTo: page.deletingLastPathComponent())
    panel.orderFrontRegardless(); menu()
    // Mouse events only: no keyboard, so macOS asks for no permission.
    let kinds: NSEvent.EventTypeMask = [.mouseMoved, .leftMouseDragged, .rightMouseDragged, .leftMouseDown, .rightMouseDown, .otherMouseDown, .leftMouseUp, .rightMouseUp, .otherMouseUp, .scrollWheel]
    NSEvent.addGlobalMonitorForEvents(matching: kinds) { [weak self] in self?.report($0) }
    NotificationCenter.default.addObserver(forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main) { [weak self] _ in self?.follow() }
  }

  /// Keep the overlay on whichever screen holds the pointer.
  func follow() {
    let at = NSEvent.mouseLocation
    guard let screen = NSScreen.screens.first(where: { NSMouseInRect(at, $0.frame, false) }) ?? NSScreen.main, panel.frame != screen.frame else { return }
    panel.setFrame(screen.frame, display: true)
  }

  func report(_ e: NSEvent) {
    guard panel.isVisible else { return }
    follow()
    let at = NSEvent.mouseLocation, x = at.x - panel.frame.minX, y = panel.frame.maxY - at.y
    switch e.type {
    case .leftMouseDown: tell("'down',\(x),\(y),0")
    case .rightMouseDown: tell("'down',\(x),\(y),2")
    case .otherMouseDown: tell("'down',\(x),\(y),1")
    case .leftMouseUp, .rightMouseUp, .otherMouseUp: tell("'up'")
    case .scrollWheel: if e.scrollingDeltaY != 0 { tell("'wheel',\(-e.scrollingDeltaY)") }
    default: tell("'move',\(x),\(y)")
    }
  }
  func tell(_ m: String) { web.evaluateJavaScript("window.kursor && kursor([\(m)])") }
  func webView(_ w: WKWebView, didFinish n: WKNavigation!) { dress() }
  func dress() { tell("'skin',\(skin),'\(tint)',\(Double(size) / 100)") }

  func menu() {
    let m = NSMenu(), image = { (i: Int) -> NSImage? in
      let p = Bundle.main.image(forResource: "\(i)"); p?.size = NSSize(width: 20, height: 20); return p }
    for (i, name) in names.enumerated() {
      let row = NSMenuItem(title: name, action: #selector(choose), keyEquivalent: ""); row.target = self; row.tag = i; row.image = image(i); row.state = i == skin ? .on : .off; m.addItem(row)
    }
    m.addItem(.separator())
    let sub = { (title: String, rows: [NSMenuItem]) in
      let top = NSMenuItem(title: title, action: nil, keyEquivalent: ""), list = NSMenu(); rows.forEach { $0.target = self; list.addItem($0) }; top.submenu = list; m.addItem(top) }
    sub("Ukuran", sizes.map { let r = NSMenuItem(title: "\($0)%", action: #selector(resize), keyEquivalent: ""); r.tag = $0; r.state = $0 == size ? .on : .off; return r })
    let own = NSMenuItem(title: "Warna asli", action: #selector(recolour), keyEquivalent: ""), free = NSMenuItem(title: "Warna bebas…", action: #selector(pick), keyEquivalent: "")
    own.representedObject = ""; own.state = tint.isEmpty ? .on : .off; free.state = !tint.isEmpty && !tints.contains { $0.1 == tint } ? .on : .off
    sub("Warna", [own] + tints.map { name, hex in
      let r = NSMenuItem(title: name, action: #selector(recolour), keyEquivalent: ""); r.representedObject = hex; r.state = hex == tint ? .on : .off
      r.image = NSImage(size: NSSize(width: 14, height: 14), flipped: false) { colour(hex).setFill(); NSBezierPath(ovalIn: $0).fill(); return true }; return r } + [free])
    let show = NSMenuItem(title: "Tampilkan", action: #selector(toggle), keyEquivalent: ""); show.target = self; show.state = panel.isVisible ? .on : .off; m.addItem(show)
    m.addItem(NSMenuItem(title: "Keluar dari Kawan Kursor", action: #selector(NSApplication.terminate), keyEquivalent: "q"))
    item.button?.image = image(skin); item.button?.setAccessibilityLabel("Kawan Kursor"); item.menu = m
  }
  @objc func choose(_ row: NSMenuItem) { prefs.set(row.tag, forKey: "karakter"); dress(); if !panel.isVisible { panel.orderFrontRegardless() }; menu() }
  @objc func resize(_ row: NSMenuItem) { prefs.set(row.tag, forKey: "ukuran"); dress(); menu() }
  func paint(_ hex: String) { prefs.set(hex, forKey: "warna\(skin)"); dress(); menu() }
  @objc func recolour(_ row: NSMenuItem) { paint(row.representedObject as? String ?? "") }
  @objc func pick() {
    let p = NSColorPanel.shared; p.showsAlpha = false; if !tint.isEmpty { p.color = colour(tint) }
    p.setTarget(self); p.setAction(#selector(picked)); NSApp.activate(ignoringOtherApps: true); p.makeKeyAndOrderFront(nil)
  }
  @objc func picked(_ p: NSColorPanel) {
    guard let c = p.color.usingColorSpace(.sRGB) else { return }
    paint("#" + [c.redComponent, c.greenComponent, c.blueComponent].map { String(format: "%02x", Int(($0 * 255).rounded())) }.joined())
  }
  @objc func toggle() { panel.isVisible ? panel.orderOut(nil) : panel.orderFrontRegardless(); menu() }
}

let app = NSApplication.shared, delegate = App()
app.setActivationPolicy(.accessory); app.delegate = delegate; app.run()
