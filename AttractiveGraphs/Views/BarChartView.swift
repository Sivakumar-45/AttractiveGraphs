import UIKit

class BarChartView: BaseChartView {
    override func draw(_ rect: CGRect) {
        guard !dataPoints.isEmpty else { return }

        let maxVal = dataPoints.map { $0.value }.max() ?? 1

        // Layout padding to fit axes and labels
        let leftPadding: CGFloat = 35
        let bottomPadding: CGFloat = 30
        let rightPadding: CGFloat = 20
        let topPadding: CGFloat = 20
        let drawingArea = CGRect(x: leftPadding, y: topPadding, width: rect.width - leftPadding - rightPadding, height: rect.height - bottomPadding - topPadding)

        // 1. Draw Axes first so they are under the chart data
        drawAxes(drawingArea: drawingArea, maxVal: maxVal)

        hitPoints.removeAll()

        // 2. Clip drawing to the graph area so panning doesn't spill over axes
        let context = UIGraphicsGetCurrentContext()
        context?.saveGState()
        context?.clip(to: CGRect(x: drawingArea.minX, y: 0, width: drawingArea.width, height: rect.height))

        let totalWidth = drawingArea.width * scale
        let barWidth = (totalWidth / CGFloat(dataPoints.count)) * 0.6
        let spacing = (totalWidth / CGFloat(dataPoints.count)) * 0.4

        var currentX = drawingArea.origin.x + (spacing / 2) + panOffset.x
        let textAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 10), .foregroundColor: UIColor.secondaryLabel]

        // 3. Draw Bars
        for point in dataPoints {
            let normalizedHeight = (point.value / maxVal) * drawingArea.height
            let barRect = CGRect(x: currentX, y: drawingArea.maxY - normalizedHeight, width: barWidth, height: normalizedHeight)

            let path = UIBezierPath(roundedRect: barRect, byRoundingCorners: [.topLeft, .topRight], cornerRadii: CGSize(width: 4, height: 4))
            themeColor.setFill()
            path.fill()

            // Register hitbox for tooltip tap
            hitPoints.append((rect: barRect, point: point))

            // X-Axis Label
            let labelSize = point.label.size(withAttributes: textAttrs)
            let labelRect = CGRect(x: currentX + (barWidth/2) - (labelSize.width/2), y: drawingArea.maxY + 8, width: labelSize.width, height: labelSize.height)
            point.label.draw(in: labelRect, withAttributes: textAttrs)

            currentX += (barWidth + spacing)
        }

        context?.restoreGState()
    }
}