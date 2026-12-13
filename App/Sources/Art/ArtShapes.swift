import SwiftUI

// Original vector shapes for Poopsweeper. Every shape is laid out in a unit square
// (0…1 on both axes, y pointing down) and scales to whatever rect SwiftUI gives it.

extension CGRect {
    /// A point at unit coordinates inside this rect.
    func unit(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
        CGPoint(x: minX + x * width, y: minY + y * height)
    }

    /// A rect centered at unit coordinates with a unit-relative size.
    func unitBox(_ centerX: CGFloat, _ centerY: CGFloat, _ boxWidth: CGFloat, _ boxHeight: CGFloat) -> CGRect {
        CGRect(
            x: minX + (centerX - boxWidth / 2) * width,
            y: minY + (centerY - boxHeight / 2) * height,
            width: boxWidth * width,
            height: boxHeight * height
        )
    }
}

extension Path {
    /// An ellipse rotated about its own center.
    mutating func addEllipse(in rect: CGRect, rotation: Angle) {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let local = CGRect(x: -rect.width / 2, y: -rect.height / 2, width: rect.width, height: rect.height)
        let transform = CGAffineTransform(translationX: center.x, y: center.y).rotated(by: rotation.radians)
        addPath(Path(ellipseIn: local), transform: transform)
    }

    /// Part of an ellipse outline. Angles are measured clockwise on screen from 3 o'clock.
    static func ellipseArc(in rect: CGRect, from start: Double, to end: Double, steps: Int = 24) -> Path {
        var path = Path()
        for step in 0...steps {
            let angle = CGFloat((start + (end - start) * Double(step) / Double(steps)) * .pi / 180)
            let point = CGPoint(
                x: rect.midX + rect.width / 2 * cos(angle),
                y: rect.midY + rect.height / 2 * sin(angle)
            )
            if step == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        return path
    }
}

/// Three soft, stacked tiers with a little curl on top.
struct PoopShape: Shape {
    func path(in rect: CGRect) -> Path {
        var tiers = Path()
        tiers.addEllipse(in: rect.unitBox(0.50, 0.78, 0.86, 0.34))
        tiers.addEllipse(in: rect.unitBox(0.50, 0.56, 0.68, 0.30))
        tiers.addEllipse(in: rect.unitBox(0.50, 0.37, 0.48, 0.25))

        var curl = Path()
        curl.move(to: rect.unit(0.38, 0.32))
        curl.addQuadCurve(to: rect.unit(0.58, 0.08), control: rect.unit(0.40, 0.12))
        curl.addQuadCurve(to: rect.unit(0.64, 0.33), control: rect.unit(0.70, 0.18))
        curl.closeSubpath()

        return Path(tiers.cgPath.union(curl.cgPath))
    }
}

/// The creases between tiers, drawn as strokes over `PoopShape`.
struct PoopCreases: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addPath(.ellipseArc(in: rect.unitBox(0.50, 0.56, 0.68, 0.30), from: 25, to: 155))
        path.addPath(.ellipseArc(in: rect.unitBox(0.50, 0.37, 0.48, 0.25), from: 30, to: 150))
        return path
    }
}

/// A cat paw print: one main pad and four toe beans.
struct PawShape: Shape {
    func path(in rect: CGRect) -> Path {
        var pad = Path()
        // Main pad: a rounded, slightly heart-shaped blob.
        pad.move(to: rect.unit(0.50, 0.50))
        pad.addCurve(to: rect.unit(0.78, 0.80), control1: rect.unit(0.66, 0.48), control2: rect.unit(0.84, 0.66))
        pad.addCurve(to: rect.unit(0.50, 0.86), control1: rect.unit(0.72, 0.92), control2: rect.unit(0.58, 0.84))
        pad.addCurve(to: rect.unit(0.22, 0.80), control1: rect.unit(0.42, 0.84), control2: rect.unit(0.28, 0.92))
        pad.addCurve(to: rect.unit(0.50, 0.50), control1: rect.unit(0.16, 0.66), control2: rect.unit(0.34, 0.48))
        pad.closeSubpath()

        pad.addEllipse(in: rect.unitBox(0.20, 0.44, 0.16, 0.21), rotation: .degrees(-28))
        pad.addEllipse(in: rect.unitBox(0.38, 0.24, 0.17, 0.23), rotation: .degrees(-10))
        pad.addEllipse(in: rect.unitBox(0.62, 0.24, 0.17, 0.23), rotation: .degrees(10))
        pad.addEllipse(in: rect.unitBox(0.80, 0.44, 0.16, 0.21), rotation: .degrees(28))
        return pad
    }
}

/// A slotted litter scoop, tilted as if mid-scoop. Use with `eoFill` so the slots are holes.
struct ScoopShape: Shape {
    func path(in rect: CGRect) -> Path {
        // Built upright in a unit square, then rotated about the center.
        let unit = CGRect(x: 0, y: 0, width: 1, height: 1)
        var path = Path()
        path.addRoundedRect(in: unit.unitBox(0.50, 0.30, 0.58, 0.50), cornerSize: CGSize(width: 0.13, height: 0.13))
        for slotX in [0.36, 0.50, 0.64] {
            path.addRoundedRect(
                in: unit.unitBox(slotX, 0.28, 0.07, 0.30),
                cornerSize: CGSize(width: 0.035, height: 0.035)
            )
        }
        // Neck and handle start exactly where the head ends, so even-odd filling leaves no gaps.
        path.move(to: CGPoint(x: 0.40, y: 0.55))
        path.addLine(to: CGPoint(x: 0.60, y: 0.55))
        path.addLine(to: CGPoint(x: 0.56, y: 0.64))
        path.addLine(to: CGPoint(x: 0.44, y: 0.64))
        path.closeSubpath()
        path.addRoundedRect(in: CGRect(x: 0.44, y: 0.64, width: 0.12, height: 0.32), cornerSize: CGSize(width: 0.06, height: 0.06))
        path.addRoundedRect(in: unit.unitBox(0.50, 0.86, 0.04, 0.08), cornerSize: CGSize(width: 0.02, height: 0.02))

        let transform = CGAffineTransform(translationX: -0.5, y: -0.5)
            .concatenating(CGAffineTransform(rotationAngle: -.pi / 5))
            .concatenating(CGAffineTransform(scaleX: 0.92, y: 0.92))
            .concatenating(CGAffineTransform(translationX: 0.5, y: 0.5))
            .concatenating(CGAffineTransform(scaleX: rect.width, y: rect.height))
            .concatenating(CGAffineTransform(translationX: rect.minX, y: rect.minY))
        return path.applying(transform)
    }
}

/// An irregular, rounded splat for the stepped-in poop.
struct SplatShape: Shape {
    func path(in rect: CGRect) -> Path {
        let radii: [CGFloat] = [0.47, 0.33, 0.44, 0.31, 0.48, 0.34, 0.42, 0.30, 0.46, 0.32, 0.43, 0.31]
        let points = radii.enumerated().map { index, radius in
            let angle = CGFloat(index) / CGFloat(radii.count) * 2 * .pi - .pi / 2
            return rect.unit(0.5 + radius * cos(angle), 0.5 + radius * sin(angle))
        }
        func midpoint(_ a: CGPoint, _ b: CGPoint) -> CGPoint { CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2) }

        var path = Path()
        path.move(to: midpoint(points[points.count - 1], points[0]))
        for index in points.indices {
            let next = points[(index + 1) % points.count]
            path.addQuadCurve(to: midpoint(points[index], next), control: points[index])
        }
        path.closeSubpath()
        // Droplets.
        path.addEllipse(in: rect.unitBox(0.92, 0.18, 0.09, 0.09))
        path.addEllipse(in: rect.unitBox(0.08, 0.86, 0.08, 0.08))
        path.addEllipse(in: rect.unitBox(0.90, 0.88, 0.06, 0.06))
        return path
    }
}

/// Little grains scattered on a litter tile. `variant` picks one of four layouts so a
/// board doesn't look tiled.
struct LitterSpeckles: Shape {
    var variant: Int

    private static let layouts: [[(CGFloat, CGFloat, CGFloat)]] = [
        [(0.25, 0.30, 0.07), (0.70, 0.22, 0.06), (0.55, 0.60, 0.07), (0.28, 0.76, 0.06), (0.78, 0.72, 0.05)],
        [(0.20, 0.55, 0.06), (0.45, 0.25, 0.06), (0.72, 0.45, 0.07), (0.50, 0.80, 0.06), (0.82, 0.18, 0.05)],
        [(0.32, 0.20, 0.06), (0.62, 0.35, 0.07), (0.22, 0.80, 0.06), (0.68, 0.78, 0.06), (0.45, 0.55, 0.05)],
        [(0.18, 0.28, 0.06), (0.50, 0.42, 0.06), (0.80, 0.60, 0.07), (0.35, 0.65, 0.06), (0.60, 0.15, 0.05)],
    ]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let layout = Self.layouts[((variant % 4) + 4) % 4]
        for (x, y, diameter) in layout {
            path.addEllipse(in: rect.unitBox(x, y, diameter, diameter * 0.85), rotation: .degrees(Double(x * 90)))
        }
        return path
    }
}

/// A four-point twinkle used for "clean!" sparkles.
struct SparkleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = rect.unit(0.5, 0.5)
        path.move(to: rect.unit(0.5, 0))
        path.addQuadCurve(to: rect.unit(1, 0.5), control: center)
        path.addQuadCurve(to: rect.unit(0.5, 1), control: center)
        path.addQuadCurve(to: rect.unit(0, 0.5), control: center)
        path.addQuadCurve(to: rect.unit(0.5, 0), control: center)
        path.closeSubpath()
        return path
    }
}

/// The front of a plastic litter tub: a trapezoid with rounded corners.
struct TubShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: rect.unit(0.02, 0))
        path.addLine(to: rect.unit(0.98, 0))
        path.addLine(to: rect.unit(0.90, 0.82))
        path.addQuadCurve(to: rect.unit(0.78, 1), control: rect.unit(0.88, 1))
        path.addLine(to: rect.unit(0.22, 1))
        path.addQuadCurve(to: rect.unit(0.10, 0.82), control: rect.unit(0.12, 1))
        path.closeSubpath()
        return path
    }
}
