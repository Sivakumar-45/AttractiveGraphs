import UIKit

class BarChartView: BaseChartView {
    override func draw(_ rect: CGRect) {
        guard !dataPoints.isEmpty else { return }

        let context = UIGraphicsGetCurrentContext()
        let maxVal = dataPoints.map { $0.value }.max() ?? 1

        let padding: CGFloat = 20
        let bottomPadding: CGFloat = 30
        let drawingArea = CGRect(x: padding, y: padding, width: rect.width - (padding * 2), height: rect.height - bottomPadding - padding)

        let barWidth = drawingArea.width / CGFloat(dataPoints.count) * 0.6
        let spacing = drawingArea.width / CGFloat(dataPoints.count) * 0.4

        var currentX = drawingArea.origin.x + (spacing / 2)

        for point in dataPoints {
            let normalizedHeight = (point.value / maxVal) * drawingArea.height
            let barRect = CGRect(
                x: currentX,
                y: drawingArea.maxY - normalizedHeight,
                width: barWidth,
                height: normalizedHeight
            )

            let path = UIBezierPath(roundedRect: barRect, byRoundingCorners: [.topLeft, .topRight], cornerRadii: CGSize(width: 4, height: 4))
            themeColor.setFill()
            path.fill()

            // Draw Label
            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.alignment = .center
            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 10, weight: .semibold),
                .foregroundColor: UIColor.secondaryLabel,
                .paragraphStyle: paragraphStyle
            ]
            let labelSize = point.label.size(withAttributes: attrs)
            let labelRect = CGRect(x: currentX + (barWidth/2) - (labelSize.width/2), y: drawingArea.maxY + 5, width: labelSize.width, height: labelSize.height)
            point.label.draw(in: labelRect, withAttributes: attrs)

            currentX += (barWidth + spacing)
        }
    }
}
