import AppKit
import ClaudeBarCore
import SwiftUI

struct MenuBarLabel: View {
    let model: AppModel

    var body: some View {
        let figure = model.menuBarFigure
        let waiting = model.waitingCount
        // Date(), not model.now: that stands still while the panel is closed.
        let description = model.texts.menuBarDescription(figure, waiting: waiting, now: Date(), calendar: model.calendar)
        // A menu bar extra's label shows one image and one text; any further view is dropped
        // without a word. So the waiting dot is drawn into the mark's image.
        HStack(spacing: 4) {
            if waiting > 0 {
                // The dot is the only sign of a wait, and the status button reads the image's own
                // description, not SwiftUI's accessibility label.
                let _ = Self.markWithDotImage.accessibilityDescription = description
                Image(nsImage: Self.markWithDotImage)
                    .renderingMode(.original)
            } else {
                Self.claudeMark
            }
            if let figure {
                Text(figure.percent)
                    .monospacedDigit()
            }
        }
        .accessibilityLabel(description)
    }

    private static let markSize = NSSize(width: 16, height: 16)

    /// The Claude mark; outside the app bundle (`swift run`, `--snapshot` from a debug build)
    /// an SF Symbol stands in.
    private static let markImage: NSImage = {
        let image = Bundle.main.url(forResource: "claude", withExtension: "pdf").flatMap(NSImage.init(contentsOf:))
            ?? NSImage(systemSymbolName: "asterisk", accessibilityDescription: nil)
            ?? NSImage(size: markSize)
        image.size = markSize
        return image
    }()

    /// A template image, so the mark follows the menu bar's light or dark look.
    static let claudeMark: Image = {
        let image = markImage.copy() as? NSImage ?? markImage
        image.isTemplate = true
        return Image(nsImage: image)
    }()

    /// The mark with an amber dot in its corner, the only colour in the menu bar, while a session
    /// waits for the user. A template would turn the dot grey, so the mark is painted here instead:
    /// the drawing handler runs at draw time, when the label colour matches the menu bar's look.
    static let markWithDotImage: NSImage = {
        let dotDiameter: CGFloat = 7
        let image = NSImage(size: markSize, flipped: false) { rect in
            markImage.draw(in: rect)
            // Opaque, like the template mark; labelColor itself is slightly translucent.
            NSColor.labelColor.withAlphaComponent(1).setFill()
            rect.fill(using: .sourceAtop)
            let dot = NSRect(x: rect.maxX - dotDiameter, y: rect.minY, width: dotDiameter, height: dotDiameter)
            // A thin gap around the dot keeps it apart from the mark's rays.
            NSGraphicsContext.current?.compositingOperation = .clear
            NSBezierPath(ovalIn: dot.insetBy(dx: -1.5, dy: -1.5)).fill()
            NSGraphicsContext.current?.compositingOperation = .sourceOver
            NSColor(rgb: 0xF2A93B).setFill()
            NSBezierPath(ovalIn: dot).fill()
            return true
        }
        image.isTemplate = false
        return image
    }()
}
