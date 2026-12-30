// swift Icon/icon.swift OUT.png : draws the 1024 px app icon
import AppKit
let n = 1024.0
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1024, pixelsHigh: 1024, bitsPerSample: 8, samplesPerPixel: 4,
                           hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
func c(_ r: Double, _ g: Double, _ b: Double, _ a: Double = 1) -> NSColor { NSColor(deviceRed: r, green: g, blue: b, alpha: a) }
let body = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: n - 200, height: n - 200), xRadius: 185, yRadius: 185)
NSGradient(starting: c(0.99, 0.36, 0.45), ending: c(0.93, 0.10, 0.30))!.draw(in: body, angle: -90)
// the note
let img = NSImage(systemSymbolName: "music.note", accessibilityDescription: nil)!
    .withSymbolConfiguration(.init(pointSize: 330, weight: .semibold).applying(.init(paletteColors: [.white])))!
let h = 400.0, w = h * img.size.width / img.size.height
img.draw(in: NSRect(x: (n - w) / 2, y: 440, width: w, height: h))
// the Touch Bar with its progress line
c(0.07, 0.07, 0.09).setFill()
NSBezierPath(roundedRect: NSRect(x: 190, y: 235, width: 644, height: 130), xRadius: 42, yRadius: 42).fill()
c(1, 1, 1, 0.28).setFill()
NSBezierPath(roundedRect: NSRect(x: 240, y: 288, width: 544, height: 24), xRadius: 12, yRadius: 12).fill()
NSColor.white.setFill()
NSBezierPath(roundedRect: NSRect(x: 240, y: 288, width: 320, height: 24), xRadius: 12, yRadius: 12).fill()
NSBezierPath(ovalIn: NSRect(x: 535, y: 275, width: 50, height: 50)).fill()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
