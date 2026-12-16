// Displace: a menu bar app that tells macOS where your MacBook sits next to your
// external display, in one click, and makes the mouse cross between them proportionally.
import AppKit
import CoreGraphics
import ServiceManagement

/// Portuguese when macOS prefers it, English otherwise.
let isPortuguese = Locale.preferredLanguages.first?.hasPrefix("pt") ?? false
func tr(_ en: String, _ pt: String) -> String { isPortuguese ? pt : en }

enum Side: String, CaseIterable {
    case left, right, above, below
    var title: String {
        switch self {
        case .left: tr("Mac on the left", "Mac à esquerda")
        case .right: tr("Mac on the right", "Mac à direita")
        case .above: tr("Mac above", "Mac em cima")
        case .below: tr("Mac below", "Mac embaixo")
        }
    }
    var arrow: String { switch self { case .left: "←"; case .right: "→"; case .above: "↑"; case .below: "↓" } }
}

/// The built-in display and the first external one (mirrored displays are ignored).
func displays() -> (mac: CGDirectDisplayID, external: CGDirectDisplayID)? {
    var ids = [CGDirectDisplayID](repeating: 0, count: 16); var n: UInt32 = 0
    CGGetActiveDisplayList(16, &ids, &n)
    let active = ids.prefix(Int(n)).filter { CGDisplayMirrorsDisplay($0) == kCGNullDirectDisplay }
    guard let mac = active.first(where: { CGDisplayIsBuiltin($0) != 0 }),
          let ext = active.first(where: { CGDisplayIsBuiltin($0) == 0 }) else { return nil }
    return (mac, ext)
}

func currentSide() -> Side? {
    guard let d = displays() else { return nil }
    let m = CGDisplayBounds(d.mac), e = CGDisplayBounds(d.external)
    if m.maxX <= e.minX { return .left }
    if m.minX >= e.maxX { return .right }
    if m.maxY <= e.minY { return .above }
    if m.minY >= e.maxY { return .below }
    return nil
}

func apply(_ side: Side) {
    guard let d = displays() else { return }
    let e = CGDisplayBounds(d.external), m = CGDisplayBounds(d.mac)
    // Mac position relative to the external display, the smaller one centered on the larger
    let dx: Double, dy: Double
    switch side {
    case .left:  dx = -m.width;                dy = (e.height - m.height) / 2
    case .right: dx = e.width;                 dy = (e.height - m.height) / 2
    case .above: dx = (e.width - m.width) / 2; dy = -m.height
    case .below: dx = (e.width - m.width) / 2; dy = e.height
    }
    // The main display (with the menu bar) stays at 0,0; only the other one moves
    let macIsMain = CGDisplayIsMain(d.mac) != 0
    let mac = macIsMain ? (0.0, 0.0) : (dx, dy)
    let ext = macIsMain ? (-dx, -dy) : (0.0, 0.0)
    var cfg: CGDisplayConfigRef?
    guard CGBeginDisplayConfiguration(&cfg) == .success else { return }
    CGConfigureDisplayOrigin(cfg, d.mac, Int32(mac.0.rounded()), Int32(mac.1.rounded()))
    CGConfigureDisplayOrigin(cfg, d.external, Int32(ext.0.rounded()), Int32(ext.1.rounded()))
    CGCompleteDisplayConfiguration(cfg, .permanently)
}

/// Moves the cursor proportionally between displays: the whole edge of one maps to
/// the whole edge of the other, even when they have different sizes.
final class ProportionalMouse {
    var previous: CGPoint?
    var enabled: Bool { !UserDefaults.standard.bool(forKey: "proportionalOff") }

    // Display bounds are cached and only re-read when the configuration changes
    var cache: (m: CGRect, e: CGRect, side: Side)?
    func refresh() {
        if let d = displays(), let side = currentSide() { cache = (CGDisplayBounds(d.mac), CGDisplayBounds(d.external), side) } else { cache = nil }
    }

    func move(_ ev: NSEvent) {
        guard enabled, let c = cache, let p = CGEvent(source: nil)?.location else { previous = nil; return }
        let m = c.m, e = c.e, side = c.side
        let vertical = side == .above || side == .below
        // a = top/left display, b = bottom/right display
        let (a, b) = (side == .above || side == .left) ? (m, e) : (e, m)
        func frac(_ r: CGRect, _ q: CGPoint) -> Double { vertical ? (q.x - r.minX) / r.width : (q.y - r.minY) / r.height }
        func point(in r: CGRect, _ f: Double, start: Bool) -> CGPoint {
            let f = min(max(f, 0), 0.999)
            return vertical
                ? CGPoint(x: r.minX + f * r.width, y: start ? r.minY + 1 : r.maxY - 2)
                : CGPoint(x: start ? r.minX + 1 : r.maxX - 2, y: r.minY + f * r.height)
        }
        let delta = vertical ? ev.deltaY : ev.deltaX
        var target: CGPoint?
        if let q = previous {
            // crossed on its own through the shared part: correct to the proportional spot
            if a.contains(q) && b.contains(p) { target = point(in: b, frac(a, q), start: true) }
            else if b.contains(q) && a.contains(p) { target = point(in: a, frac(b, q), start: false) }
        }
        if target == nil {
            // stuck on the edge outside the shared part: push it to the other display
            let onEdgeA = vertical ? p.y >= a.maxY - 1 : p.x >= a.maxX - 1
            let onEdgeB = vertical ? p.y <= b.minY : p.x <= b.minX
            if a.contains(p) && onEdgeA && delta > 0 { target = point(in: b, frac(a, p), start: true) }
            else if b.contains(p) && onEdgeB && delta < 0 { target = point(in: a, frac(b, p), start: false) }
        }
        if let t = target {
            CGWarpMouseCursorPosition(t)
            CGAssociateMouseAndMouseCursorPosition(1)
            previous = t
            return
        }
        previous = p
    }
}

/// Menu bar icon: a display and a laptop side by side, drawn as a vector template.
func menuBarIcon() -> NSImage {
    let img = NSImage(size: NSSize(width: 22, height: 16), flipped: true) { _ in
        NSColor.black.setStroke(); NSColor.black.setFill()
        let lw: CGFloat = 1.4
        let screen = NSBezierPath(roundedRect: NSRect(x: 1, y: 1.5, width: 13, height: 8.6), xRadius: 1.4, yRadius: 1.4)
        screen.lineWidth = lw; screen.stroke()
        let stand = NSBezierPath(); stand.lineWidth = lw; stand.lineCapStyle = .round
        stand.move(to: NSPoint(x: 7.5, y: 10.4)); stand.line(to: NSPoint(x: 7.5, y: 13.2))
        stand.move(to: NSPoint(x: 4.6, y: 13.6)); stand.line(to: NSPoint(x: 10.4, y: 13.6)); stand.stroke()
        let lid = NSBezierPath(roundedRect: NSRect(x: 15.6, y: 7.6, width: 5.4, height: 4.4), xRadius: 0.9, yRadius: 0.9)
        lid.lineWidth = 1.2; lid.stroke()
        NSBezierPath(roundedRect: NSRect(x: 14.4, y: 12.7, width: 7.6, height: 1.5), xRadius: 0.75, yRadius: 0.75).fill()
        return true
    }
    img.isTemplate = true
    img.accessibilityDescription = "Displace"
    return img
}

final class App: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    let menu = NSMenu()
    let mouse = ProportionalMouse()

    func applicationDidFinishLaunching(_ n: Notification) {
        item.button?.image = menuBarIcon()
        menu.delegate = self
        item.menu = menu
        // Without this, macOS freezes the cursor for 0.25 s after every warp
        CGEventSource(stateID: .combinedSessionState)?.localEventsSuppressionInterval = 0
        mouse.refresh()
        CGDisplayRegisterReconfigurationCallback({ _, flags, ctx in
            guard !flags.contains(.beginConfigurationFlag), let ctx else { return }
            let me = Unmanaged<App>.fromOpaque(ctx).takeUnretainedValue()
            DispatchQueue.main.async { me.mouse.refresh() }
        }, Unmanaged.passUnretained(self).toOpaque())
        NSEvent.addGlobalMonitorForEvents(matching: [.mouseMoved, .leftMouseDragged, .rightMouseDragged]) { [weak self] in self?.mouse.move($0) }
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        if displays() == nil {
            menu.addItem(NSMenuItem(title: tr("No external display", "Nenhum monitor conectado"), action: nil, keyEquivalent: ""))
        } else {
            let now = currentSide()
            for side in Side.allCases {
                let i = NSMenuItem(title: "\(side.arrow)  \(side.title)", action: #selector(choose(_:)), keyEquivalent: "")
                i.target = self; i.representedObject = side.rawValue
                i.state = side == now ? .on : .off
                menu.addItem(i)
            }
        }
        menu.addItem(.separator())
        let prop = NSMenuItem(title: tr("Proportional mouse", "Mouse proporcional"), action: #selector(toggleProportional), keyEquivalent: "")
        prop.target = self
        prop.state = mouse.enabled ? .on : .off
        menu.addItem(prop)
        let login = NSMenuItem(title: tr("Open at login", "Abrir ao ligar o Mac"), action: #selector(toggleLogin), keyEquivalent: "")
        login.target = self
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        menu.addItem(login)
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: tr("Quit Displace", "Sair do Displace"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
    }

    @objc func choose(_ s: NSMenuItem) {
        if let r = s.representedObject as? String, let side = Side(rawValue: r) { apply(side) }
    }

    @objc func toggleProportional() {
        let d = UserDefaults.standard
        d.set(!d.bool(forKey: "proportionalOff"), forKey: "proportionalOff")
    }

    @objc func toggleLogin() {
        let s = SMAppService.mainApp
        try? (s.status == .enabled ? s.unregister() : s.register())
    }
}

let app = NSApplication.shared
let delegate = App()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
