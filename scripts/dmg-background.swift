// Dessine le fond de la fenêtre du .dmg : une flèche de l'app vers Applications.
// swift scripts/dmg-background.swift <sortie.png> <échelle 1|2>
import AppKit

let out = CommandLine.arguments[1]
let scale = CGFloat(Double(CommandLine.arguments[2]) ?? 1)
let size = NSSize(width: 600, height: 380)
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size.width * scale), pixelsHigh: Int(size.height * scale),
                           bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
rep.size = size
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

NSGradient(starting: NSColor(white: 0.98, alpha: 1), ending: NSColor(white: 0.92, alpha: 1))!
    .draw(in: NSRect(origin: .zero, size: size), angle: -90)

// Flèche entre les deux icônes (centres à x 160 et 440, y 190 depuis le haut).
let y = size.height - 190
let arrow = NSBezierPath()
arrow.move(to: NSPoint(x: 245, y: y)); arrow.line(to: NSPoint(x: 345, y: y))
arrow.move(to: NSPoint(x: 330, y: y + 13)); arrow.line(to: NSPoint(x: 347, y: y)); arrow.line(to: NSPoint(x: 330, y: y - 13))
arrow.lineWidth = 5; arrow.lineCapStyle = .round; arrow.lineJoinStyle = .round
NSColor(white: 0.55, alpha: 1).setStroke(); arrow.stroke()

let text = "Glisse PillChat dans Applications" as NSString
let style = NSMutableParagraphStyle(); style.alignment = .center
text.draw(in: NSRect(x: 0, y: 60, width: size.width, height: 24), withAttributes: [
    .font: NSFont.systemFont(ofSize: 15, weight: .medium), .foregroundColor: NSColor(white: 0.4, alpha: 1), .paragraphStyle: style])

NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
