import HADashboardTVKit
import UIKit

/// Stands in for the pictures a server would have: a floor plan, or a wash of colour.
enum DemoPicture {
    static func data(for source: DashboardImageSource) -> Data? {
        guard case let .serverPath(path) = source else {
            return nil
        }
        let size = CGSize(width: 1600, height: 900)
        return UIGraphicsImageRenderer(size: size).pngData { context in
            if path.contains("floorplan") {
                drawPlan(in: context.cgContext, size: size)
            } else {
                drawWash(
                    path.contains("porch") ? [.systemIndigo, .systemOrange] : [.systemBlue, .systemGreen],
                    in: context.cgContext,
                    size: size
                )
            }
        }
    }

    private static func drawPlan(in context: CGContext, size: CGSize) {
        UIColor(white: 0.16, alpha: 1).setFill()
        context.fill(CGRect(origin: .zero, size: size))
        UIColor(white: 0.45, alpha: 1).setStroke()
        context.setLineWidth(12)
        for room in [
            CGRect(x: 60, y: 50, width: 760, height: 420),
            CGRect(x: 820, y: 50, width: 720, height: 420),
            CGRect(x: 60, y: 470, width: 480, height: 380),
            CGRect(x: 540, y: 470, width: 1000, height: 380),
        ] {
            context.stroke(room)
        }
    }

    private static func drawWash(_ colors: [UIColor], in context: CGContext, size: CGSize) {
        guard let gradient = CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: colors.map(\.cgColor) as CFArray,
            locations: nil
        ) else {
            return
        }
        context.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: 0, y: size.height), options: [])
    }
}
