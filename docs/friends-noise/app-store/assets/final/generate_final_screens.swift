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
        fileName: "final-01-built-in.png",
        screenshotName: "real-main-all.png",
        eyebrow: "BUILT-IN REACTIONS",
        headline: "Start with a pocket full of reactions",
        subhead: "Air horn, laugh, applause, rimshot, fail buzzer, and more from the first launch.",
        chip: "Built-In Library",
        noteLeft: "Ready-to-play sound set",
        noteRight: "No signup, just tap",
        theme: builtInTheme
    ),
    Slide(
        fileName: "final-02-recording.png",
        screenshotName: "real-recording.png",
        eyebrow: "RECORDING FLOW",
        headline: "Record a moment. Make it a button.",
        subhead: "Turn inside jokes, voice clips, and live reactions into playable sound tiles in seconds.",
        chip: "Quick Recording",
        noteLeft: "One tap to start",
        noteRight: "On-device capture",
        theme: recordingTheme
    ),
    Slide(
        fileName: "final-03-playback.png",
        screenshotName: "real-playback.png",
        eyebrow: "TIMING",
        headline: "Tap once for perfect timing",
        subhead: "Fast playback keeps the joke, punchline, or reaction right on cue when the room needs it.",
        chip: "Instant Playback",
        noteLeft: "Low-friction reactions",
        noteRight: "Feels instant in hand",
        theme: playbackTheme
    ),
    Slide(
        fileName: "final-04-favorites.png",
        screenshotName: "real-favorites.png",
        eyebrow: "SAVED PICKS",
        headline: "Keep your best bits close",
        subhead: "Save go-to sounds in Favorites so your most reliable reactions stay one tap away.",
        chip: "Favorites",
        noteLeft: "Your go-to lineup",
        noteRight: "Jump in faster next time",
        theme: favoritesTheme
    ),
    Slide(
        fileName: "final-05-recent.png",
        screenshotName: "real-recent.png",
        eyebrow: "LAST USED",
        headline: "Replay what just landed",
        subhead: "Recents keeps the last sounds you used within reach, so you do not have to go hunting mid-joke.",
        chip: "Recents",
        noteLeft: "Reopen the last laughs",
        noteRight: "No digging through the grid",
        theme: recentTheme
    ),
    Slide(
        fileName: "final-06-share.png",
        screenshotName: "real-share.png",
        eyebrow: "SHARING",
        headline: "Send the clip. Keep the chaos going.",
        subhead: "Push a favorite reaction into the iOS share sheet whenever a sound deserves a bigger audience.",
        chip: "Share",
        noteLeft: "Share with native iOS actions",
        noteRight: "Built around the system sheet",
        theme: shareTheme
    )
]

let canvasSize = NSSize(width: 1320, height: 2868)
let scriptDirectory = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
let exportDirectory = scriptDirectory.deletingLastPathComponent().appendingPathComponent("export")

func font(named name: String, size: CGFloat, fallback: NSFont) -> NSFont {
    NSFont(name: name, size: size) ?? fallback
}

let brandFont = font(named: "AvenirNext-Bold", size: 30, fallback: .boldSystemFont(ofSize: 30))
let chipFont = font(named: "AvenirNext-DemiBold", size: 24, fallback: .systemFont(ofSize: 24, weight: .semibold))
let eyebrowFont = font(named: "AvenirNext-Bold", size: 28, fallback: .boldSystemFont(ofSize: 28))
let headlineFont = font(named: "Futura-Bold", size: 116, fallback: .boldSystemFont(ofSize: 116))
let subheadFont = font(named: "GillSans", size: 42, fallback: .systemFont(ofSize: 42, weight: .regular))
let noteFont = font(named: "AvenirNext-DemiBold", size: 24, fallback: .systemFont(ofSize: 24, weight: .semibold))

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
    drawShadow(color(0, alpha: 0.08), blur: 24, offset: NSSize(width: 0, height: -8)).set()
    roundedRect(rect, radius: 28, fill: color(1, alpha: 0.84), stroke: color(0.08, alpha: 0.06))
    NSGraphicsContext.current?.saveGraphicsState()
    drawShadow(.clear, blur: 0, offset: .zero).set()
    theme.accent.setFill()
    NSBezierPath(ovalIn: NSRect(x: rect.minX + 24, y: rect.midY - 7, width: 14, height: 14)).fill()
    theme.secondary.setFill()
    NSBezierPath(ovalIn: NSRect(x: rect.minX + 46, y: rect.midY - 7, width: 14, height: 14)).fill()
    let noteString = attributed(text, font: noteFont, color: color(0.14), lineHeight: 30)
    drawText(noteString, in: NSRect(x: rect.minX + 72, y: rect.minY + 16, width: rect.width - 88, height: rect.height - 20))
    NSGraphicsContext.current?.restoreGraphicsState()
}

func saveImage(_ image: NSImage, to url: URL) throws {
    guard let tiff = image.tiffRepresentation,
          let bitmap = NSBitmapImageRep(data: tiff),
          let png = bitmap.representation(using: .png, properties: [:]) else {
        throw NSError(domain: "generate_final_screens", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to encode PNG"])
    }
    try png.write(to: url)
}

for slide in slides {
    let outputURL = scriptDirectory.appendingPathComponent(slide.fileName)
    let screenshotURL = exportDirectory.appendingPathComponent(slide.screenshotName)
    guard let screenshot = NSImage(contentsOf: screenshotURL) else {
        fputs("Missing screenshot: \(screenshotURL.path)\n", stderr)
        exit(1)
    }

    let image = NSImage(size: canvasSize)
    image.lockFocus()

    NSGraphicsContext.current?.imageInterpolation = .high

    let fullRect = NSRect(origin: .zero, size: canvasSize)
    let backgroundGradient = NSGradient(starting: slide.theme.backgroundTop, ending: slide.theme.backgroundBottom)
    backgroundGradient?.draw(in: fullRect, angle: -90)

    radialBlob(center: NSPoint(x: 170, y: 2550), radius: 210, color: NSColor(calibratedRed: 1, green: 0.83, blue: 0.38, alpha: 0.42))
    radialBlob(center: NSPoint(x: 1100, y: 2480), radius: 170, color: slide.theme.secondarySoft)
    radialBlob(center: NSPoint(x: 1180, y: 1660), radius: 260, color: slide.theme.accentSoft)
    radialBlob(center: NSPoint(x: 120, y: 460), radius: 220, color: NSColor(calibratedRed: 0.42, green: 0.35, blue: 0.72, alpha: 0.08))

    drawShadow(color(0, alpha: 0.08), blur: 36, offset: NSSize(width: 0, height: -10)).set()
    roundedRect(NSRect(x: 84, y: 2670, width: 430, height: 98), radius: 49, fill: color(1, alpha: 0.76), stroke: color(0.08, alpha: 0.06))
    drawShadow(.clear, blur: 0, offset: .zero).set()
    roundedRect(NSRect(x: 102, y: 2688, width: 62, height: 62), radius: 20, fill: slide.theme.accent)
    let fn = attributed("FN", font: font(named: "Futura-Bold", size: 30, fallback: .boldSystemFont(ofSize: 30)), color: .white)
    drawText(fn, in: NSRect(x: 116, y: 2700, width: 40, height: 40))
    drawText(attributed("Friends Noise", font: brandFont, color: color(0.08)), in: NSRect(x: 188, y: 2697, width: 260, height: 40))

    roundedRect(NSRect(x: 1008, y: 2680, width: 228, height: 78), radius: 39, fill: color(1, alpha: 0.64), stroke: color(0.08, alpha: 0.06))
    let chip = attributed(slide.chip, font: chipFont, color: color(0.33))
    drawText(chip, in: NSRect(x: 1040, y: 2701, width: 180, height: 30))

    let eyebrow = attributed(slide.eyebrow, font: eyebrowFont, color: slide.theme.accent, kern: 6)
    drawText(eyebrow, in: NSRect(x: 86, y: 2460, width: 800, height: 40))

    let headline = attributed(slide.headline, font: headlineFont, color: color(0.08), kern: -1.2, lineHeight: 106)
    drawText(headline, in: NSRect(x: 82, y: 2100, width: 1060, height: 340))

    let subhead = attributed(slide.subhead, font: subheadFont, color: color(0.36), lineHeight: 52)
    drawText(subhead, in: NSRect(x: 90, y: 1920, width: 930, height: 170))

    let frameWidth: CGFloat = 850
    let framePadding: CGFloat = 22
    let innerWidth = frameWidth - (framePadding * 2)
    let imageRatio = screenshot.size.height / screenshot.size.width
    let innerHeight = innerWidth * imageRatio
    let frameHeight = innerHeight + (framePadding * 2)
    let frameRect = NSRect(
        x: (canvasSize.width - frameWidth) / 2,
        y: 78,
        width: frameWidth,
        height: frameHeight
    )

    NSGraphicsContext.current?.saveGraphicsState()
    let transform = NSAffineTransform()
    transform.translateX(by: canvasSize.width / 2, yBy: frameRect.midY)
    transform.rotate(byDegrees: -3.5)
    transform.translateX(by: -(canvasSize.width / 2), yBy: -frameRect.midY)
    transform.concat()
    roundedRect(frameRect.insetBy(dx: -42, dy: -46), radius: 74, fill: color(1, alpha: 0.56), stroke: color(1, alpha: 0.42))
    NSGraphicsContext.current?.restoreGraphicsState()

    drawShadow(color(0, alpha: 0.14), blur: 60, offset: NSSize(width: 0, height: -18)).set()
    roundedRect(frameRect, radius: 78, fill: color(1, alpha: 0.74), stroke: color(1, alpha: 0.7))
    drawShadow(.clear, blur: 0, offset: .zero).set()

    let innerRect = frameRect.insetBy(dx: framePadding, dy: framePadding)
    let clipPath = NSBezierPath(roundedRect: innerRect, xRadius: 58, yRadius: 58)
    NSGraphicsContext.current?.saveGraphicsState()
    clipPath.addClip()
    screenshot.draw(in: innerRect, from: .zero, operation: .sourceOver, fraction: 1)
    NSGraphicsContext.current?.restoreGraphicsState()

    image.unlockFocus()
    try saveImage(image, to: outputURL)
    print("Wrote \(outputURL.path)")
}
