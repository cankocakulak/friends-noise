import AppKit
import Foundation

struct Theme {
    let backgroundTop: NSColor
    let backgroundBottom: NSColor
    let accent: NSColor
    let accentSoft: NSColor
    let secondary: NSColor
    let secondarySoft: NSColor
}

struct Slide {
    let fileName: String
    let screenshotName: String
    let eyebrow: String
    let headline: String
    let subhead: String
    let chip: String
    let noteLeft: String
    let noteRight: String
    let theme: Theme
}

let builtInTheme = Theme(
    backgroundTop: NSColor(calibratedRed: 1.0, green: 0.972, blue: 0.925, alpha: 1),
    backgroundBottom: NSColor(calibratedRed: 0.961, green: 0.937, blue: 0.902, alpha: 1),
    accent: NSColor(calibratedRed: 1.0, green: 0.357, blue: 0.216, alpha: 1),
    accentSoft: NSColor(calibratedRed: 1.0, green: 0.357, blue: 0.216, alpha: 0.18),
    secondary: NSColor(calibratedRed: 0.176, green: 0.733, blue: 0.514, alpha: 1),
    secondarySoft: NSColor(calibratedRed: 0.176, green: 0.733, blue: 0.514, alpha: 0.16)
)

let recordingTheme = Theme(
    backgroundTop: NSColor(calibratedRed: 0.995, green: 0.963, blue: 0.933, alpha: 1),
    backgroundBottom: NSColor(calibratedRed: 0.948, green: 0.922, blue: 0.897, alpha: 1),
    accent: NSColor(calibratedRed: 1.0, green: 0.31, blue: 0.25, alpha: 1),
    accentSoft: NSColor(calibratedRed: 1.0, green: 0.31, blue: 0.25, alpha: 0.18),
    secondary: NSColor(calibratedRed: 1.0, green: 0.72, blue: 0.28, alpha: 1),
    secondarySoft: NSColor(calibratedRed: 1.0, green: 0.72, blue: 0.28, alpha: 0.18)
)

let playbackTheme = Theme(
    backgroundTop: NSColor(calibratedRed: 0.958, green: 0.979, blue: 1.0, alpha: 1),
    backgroundBottom: NSColor(calibratedRed: 0.931, green: 0.955, blue: 0.986, alpha: 1),
    accent: NSColor(calibratedRed: 0.18, green: 0.56, blue: 1.0, alpha: 1),
    accentSoft: NSColor(calibratedRed: 0.18, green: 0.56, blue: 1.0, alpha: 0.16),
    secondary: NSColor(calibratedRed: 0.09, green: 0.74, blue: 0.5, alpha: 1),
    secondarySoft: NSColor(calibratedRed: 0.09, green: 0.74, blue: 0.5, alpha: 0.16)
)

let favoritesTheme = Theme(
    backgroundTop: NSColor(calibratedRed: 1.0, green: 0.959, blue: 0.968, alpha: 1),
    backgroundBottom: NSColor(calibratedRed: 0.983, green: 0.939, blue: 0.941, alpha: 1),
    accent: NSColor(calibratedRed: 1.0, green: 0.353, blue: 0.49, alpha: 1),
    accentSoft: NSColor(calibratedRed: 1.0, green: 0.353, blue: 0.49, alpha: 0.15),
    secondary: NSColor(calibratedRed: 1.0, green: 0.745, blue: 0.333, alpha: 1),
    secondarySoft: NSColor(calibratedRed: 1.0, green: 0.745, blue: 0.333, alpha: 0.14)
)

let recentTheme = Theme(
    backgroundTop: NSColor(calibratedRed: 0.953, green: 0.978, blue: 1.0, alpha: 1),
    backgroundBottom: NSColor(calibratedRed: 0.938, green: 0.953, blue: 0.984, alpha: 1),
    accent: NSColor(calibratedRed: 0.165, green: 0.52, blue: 1.0, alpha: 1),
    accentSoft: NSColor(calibratedRed: 0.165, green: 0.52, blue: 1.0, alpha: 0.15),
    secondary: NSColor(calibratedRed: 0.956, green: 0.643, blue: 0.239, alpha: 1),
    secondarySoft: NSColor(calibratedRed: 0.956, green: 0.643, blue: 0.239, alpha: 0.14)
)

let shareTheme = Theme(
    backgroundTop: NSColor(calibratedRed: 0.972, green: 0.972, blue: 0.975, alpha: 1),
    backgroundBottom: NSColor(calibratedRed: 0.934, green: 0.939, blue: 0.95, alpha: 1),
    accent: NSColor(calibratedRed: 0.082, green: 0.075, blue: 0.067, alpha: 1),
    accentSoft: NSColor(calibratedRed: 0.082, green: 0.075, blue: 0.067, alpha: 0.1),
    secondary: NSColor(calibratedRed: 0.482, green: 0.5, blue: 0.553, alpha: 1),
    secondarySoft: NSColor(calibratedRed: 0.482, green: 0.5, blue: 0.553, alpha: 0.14)
)

let slides: [Slide] = [
    Slide(
        fileName: "ipad-final-01-built-in.png",
        screenshotName: "Simulator Screenshot - iPad Air 13-inch (M3) - 2026-04-03 at 18.41.03.png",
        eyebrow: "BUILT-IN REACTIONS",
        headline: "Start with a pocket full of reactions",
        subhead: "Air horn, laugh, applause, rimshot, fail buzzer, and more from the first launch.",
        chip: "Built-In Library",
        noteLeft: "Wide board for faster taps",
        noteRight: "Great for shared screens",
        theme: builtInTheme
    ),
    Slide(
        fileName: "ipad-final-02-recording.png",
        screenshotName: "Simulator Screenshot - iPad Air 13-inch (M3) - 2026-04-03 at 18.41.14.png",
        eyebrow: "RECORDING FLOW",
        headline: "Record a moment. Make it a button.",
        subhead: "Capture voice clips and inside jokes on-device, then turn them into playable tiles in seconds.",
        chip: "Quick Recording",
        noteLeft: "One tap to start",
        noteRight: "Big-screen recording overlay",
        theme: recordingTheme
    ),
    Slide(
        fileName: "ipad-final-03-playback.png",
        screenshotName: "Simulator Screenshot - iPad Air 13-inch (M3) - 2026-04-03 at 18.42.59.png",
        eyebrow: "TIMING",
        headline: "Tap once for perfect timing",
        subhead: "The larger iPad layout keeps your reactions visible and ready when the room needs a fast punchline.",
        chip: "Instant Playback",
        noteLeft: "Visible, easy-to-hit tiles",
        noteRight: "Playback stays front and center",
        theme: playbackTheme
    ),
    Slide(
        fileName: "ipad-final-04-favorites.png",
        screenshotName: "Simulator Screenshot - iPad Air 13-inch (M3) - 2026-04-03 at 18.42.05.png",
        eyebrow: "SAVED PICKS",
        headline: "Keep your best bits close",
        subhead: "Favorites gives your strongest reactions a dedicated lane for quick reuse.",
        chip: "Favorites",
        noteLeft: "Curate your best sounds",
        noteRight: "Less hunting, more timing",
        theme: favoritesTheme
    ),
    Slide(
        fileName: "ipad-final-05-recent.png",
        screenshotName: "Simulator Screenshot - iPad Air 13-inch (M3) - 2026-04-03 at 18.42.14.png",
        eyebrow: "LAST USED",
        headline: "Replay what just landed",
        subhead: "Recents surfaces the last clips you fired so the next laugh is never far away.",
        chip: "Recents",
        noteLeft: "Jump back into the moment",
        noteRight: "Recent hits stay visible",
        theme: recentTheme
    ),
    Slide(
        fileName: "ipad-final-06-share.png",
        screenshotName: "Simulator Screenshot - iPad Air 13-inch (M3) - 2026-04-03 at 18.42.37.png",
        eyebrow: "SHARING",
        headline: "Send the clip. Keep the chaos going.",
        subhead: "Push a reaction into the iOS share sheet whenever a sound deserves a bigger audience.",
        chip: "Share",
        noteLeft: "Native iPad share flow",
        noteRight: "System sheet, no custom friction",
        theme: shareTheme
    )
]

let canvasSize = NSSize(width: 2048, height: 2732)
let scriptDirectory = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
let sourceDirectory = scriptDirectory.deletingLastPathComponent()

func font(named name: String, size: CGFloat, fallback: NSFont) -> NSFont {
    NSFont(name: name, size: size) ?? fallback
}

let brandFont = font(named: "AvenirNext-Bold", size: 38, fallback: .boldSystemFont(ofSize: 38))
let chipFont = font(named: "AvenirNext-DemiBold", size: 28, fallback: .systemFont(ofSize: 28, weight: .semibold))
let eyebrowFont = font(named: "AvenirNext-Bold", size: 30, fallback: .boldSystemFont(ofSize: 30))
let headlineFont = font(named: "Futura-Bold", size: 130, fallback: .boldSystemFont(ofSize: 130))
let subheadFont = font(named: "GillSans", size: 42, fallback: .systemFont(ofSize: 42, weight: .regular))
let noteFont = font(named: "AvenirNext-DemiBold", size: 28, fallback: .systemFont(ofSize: 28, weight: .semibold))

func color(_ white: CGFloat, alpha: CGFloat = 1.0) -> NSColor {
    NSColor(calibratedWhite: white, alpha: alpha)
}

func roundedRect(_ rect: NSRect, radius: CGFloat, fill: NSColor, stroke: NSColor? = nil, lineWidth: CGFloat = 1) {
    let path = NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius)
    fill.setFill()
    path.fill()
    if let stroke {
        stroke.setStroke()
        path.lineWidth = lineWidth
        path.stroke()
    }
}

func attributed(_ text: String, font: NSFont, color: NSColor, kern: CGFloat = 0, lineHeight: CGFloat? = nil) -> NSAttributedString {
    let paragraph = NSMutableParagraphStyle()
    paragraph.alignment = .left
    if let lineHeight {
        paragraph.minimumLineHeight = lineHeight
        paragraph.maximumLineHeight = lineHeight
    }
    return NSAttributedString(string: text, attributes: [
        .font: font,
        .foregroundColor: color,
        .kern: kern,
        .paragraphStyle: paragraph
    ])
}

func drawText(_ text: NSAttributedString, in rect: NSRect) {
    text.draw(with: rect, options: [.usesLineFragmentOrigin, .usesFontLeading])
}

func radialBlob(center: NSPoint, radius: CGFloat, color: NSColor) {
    let rect = NSRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
    let path = NSBezierPath(ovalIn: rect)
    color.setFill()
    path.fill()
}

func drawShadow(_ color: NSColor = NSColor(calibratedWhite: 0, alpha: 0.12), blur: CGFloat, offset: NSSize) -> NSShadow {
    let shadow = NSShadow()
    shadow.shadowColor = color
    shadow.shadowBlurRadius = blur
    shadow.shadowOffset = offset
    return shadow
}

func drawNote(text: String, rect: NSRect, theme: Theme) {
    drawShadow(color(0, alpha: 0.08), blur: 26, offset: NSSize(width: 0, height: -10)).set()
    roundedRect(rect, radius: 30, fill: color(1, alpha: 0.85), stroke: color(0.08, alpha: 0.06))
    NSGraphicsContext.current?.saveGraphicsState()
    drawShadow(.clear, blur: 0, offset: .zero).set()
    theme.accent.setFill()
    NSBezierPath(ovalIn: NSRect(x: rect.minX + 28, y: rect.midY - 8, width: 16, height: 16)).fill()
    theme.secondary.setFill()
    NSBezierPath(ovalIn: NSRect(x: rect.minX + 54, y: rect.midY - 8, width: 16, height: 16)).fill()
    drawText(attributed(text, font: noteFont, color: color(0.14), lineHeight: 34), in: NSRect(x: rect.minX + 86, y: rect.minY + 18, width: rect.width - 102, height: rect.height - 18))
    NSGraphicsContext.current?.restoreGraphicsState()
}

func saveImage(_ image: NSImage, to url: URL) throws {
    guard let tiff = image.tiffRepresentation,
          let bitmap = NSBitmapImageRep(data: tiff),
          let png = bitmap.representation(using: .png, properties: [:]) else {
        throw NSError(domain: "generate_ipad_final_screens", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to encode PNG"])
    }
    try png.write(to: url)
}

for slide in slides {
    let screenshotURL = sourceDirectory.appendingPathComponent(slide.screenshotName)
    let outputURL = scriptDirectory.appendingPathComponent(slide.fileName)
    guard let screenshot = NSImage(contentsOf: screenshotURL) else {
        fputs("Missing screenshot: \(screenshotURL.path)\n", stderr)
        exit(1)
    }

    let image = NSImage(size: canvasSize)
    image.lockFocus()
    NSGraphicsContext.current?.imageInterpolation = .high

    let fullRect = NSRect(origin: .zero, size: canvasSize)
    NSGradient(starting: slide.theme.backgroundTop, ending: slide.theme.backgroundBottom)?.draw(in: fullRect, angle: -90)

    radialBlob(center: NSPoint(x: 240, y: 2450), radius: 240, color: NSColor(calibratedRed: 1, green: 0.84, blue: 0.38, alpha: 0.42))
    radialBlob(center: NSPoint(x: 1770, y: 2400), radius: 220, color: slide.theme.secondarySoft)
    radialBlob(center: NSPoint(x: 1850, y: 1200), radius: 300, color: slide.theme.accentSoft)
    radialBlob(center: NSPoint(x: 190, y: 420), radius: 240, color: NSColor(calibratedRed: 0.42, green: 0.35, blue: 0.72, alpha: 0.08))

    drawShadow(color(0, alpha: 0.08), blur: 34, offset: NSSize(width: 0, height: -8)).set()
    roundedRect(NSRect(x: 90, y: 2598, width: 470, height: 96), radius: 48, fill: color(1, alpha: 0.76), stroke: color(0.08, alpha: 0.06))
    drawShadow(.clear, blur: 0, offset: .zero).set()
    roundedRect(NSRect(x: 110, y: 2616, width: 58, height: 58), radius: 18, fill: slide.theme.accent)
    drawText(attributed("FN", font: font(named: "Futura-Bold", size: 28, fallback: .boldSystemFont(ofSize: 28)), color: .white), in: NSRect(x: 124, y: 2628, width: 36, height: 34))
    drawText(attributed("Friends Noise", font: brandFont, color: color(0.08)), in: NSRect(x: 194, y: 2622, width: 280, height: 40))

    roundedRect(NSRect(x: 1700, y: 2606, width: 240, height: 76), radius: 38, fill: color(1, alpha: 0.68), stroke: color(0.08, alpha: 0.06))
    drawText(attributed(slide.chip, font: chipFont, color: color(0.32)), in: NSRect(x: 1738, y: 2625, width: 180, height: 30))

    drawText(attributed(slide.eyebrow, font: eyebrowFont, color: slide.theme.accent, kern: 6), in: NSRect(x: 96, y: 2320, width: 1000, height: 40))
    drawText(attributed(slide.headline, font: headlineFont, color: color(0.08), kern: -1.4, lineHeight: 118), in: NSRect(x: 90, y: 1930, width: 1240, height: 360))
    drawText(attributed(slide.subhead, font: subheadFont, color: color(0.36), lineHeight: 54), in: NSRect(x: 100, y: 1770, width: 980, height: 150))

    let frameWidth: CGFloat = 1290
    let framePadding: CGFloat = 26
    let innerWidth = frameWidth - (framePadding * 2)
    let imageRatio = screenshot.size.height / screenshot.size.width
    let innerHeight = innerWidth * imageRatio
    let frameHeight = innerHeight + (framePadding * 2)
    let frameRect = NSRect(
        x: (canvasSize.width - frameWidth) / 2,
        y: 70,
        width: frameWidth,
        height: frameHeight
    )

    NSGraphicsContext.current?.saveGraphicsState()
    let transform = NSAffineTransform()
    transform.translateX(by: canvasSize.width / 2, yBy: frameRect.midY)
    transform.rotate(byDegrees: -2.6)
    transform.translateX(by: -(canvasSize.width / 2), yBy: -frameRect.midY)
    transform.concat()
    roundedRect(frameRect.insetBy(dx: -52, dy: -54), radius: 88, fill: color(1, alpha: 0.54), stroke: color(1, alpha: 0.42))
    NSGraphicsContext.current?.restoreGraphicsState()

    drawNote(text: slide.noteLeft, rect: NSRect(x: 36, y: 1320, width: 318, height: 86), theme: slide.theme)
    drawNote(text: slide.noteRight, rect: NSRect(x: 1690, y: 360, width: 310, height: 86), theme: slide.theme)

    drawShadow(color(0, alpha: 0.14), blur: 64, offset: NSSize(width: 0, height: -18)).set()
    roundedRect(frameRect, radius: 90, fill: color(1, alpha: 0.74), stroke: color(1, alpha: 0.7))
    drawShadow(.clear, blur: 0, offset: .zero).set()

    let innerRect = frameRect.insetBy(dx: framePadding, dy: framePadding)
    let clipPath = NSBezierPath(roundedRect: innerRect, xRadius: 64, yRadius: 64)
    NSGraphicsContext.current?.saveGraphicsState()
    clipPath.addClip()
    screenshot.draw(in: innerRect, from: .zero, operation: .sourceOver, fraction: 1)
    NSGraphicsContext.current?.restoreGraphicsState()

    image.unlockFocus()
    try saveImage(image, to: outputURL)
    print("Wrote \(outputURL.path)")
}
