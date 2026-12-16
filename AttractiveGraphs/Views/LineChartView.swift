import UIKit

class LineChartView: BaseChartView {
    var isAreaChart = false

    override func draw(_ rect: CGRect) {
        guard dataPoints.count > 1 else { return }

        let maxVal = dataPoints.map { $0.value }.max() ?? 1
        let padding: CGFloat = 20
        let bottomPadding: CGFloat = 30
        let drawingArea = CGRect(x: padding, y: padding, width: rect.width - (padding * 2), height: rect.height - bottomPadding - padding)

        let stepX = drawingArea.width / CGFloat(dataPoints.count - 1)

        let path = UIBezierPath()
        var points: [CGPoint] = []

        for (index, point) in dataPoints.enumerated() {
            let normalizedHeight = (point.value / maxVal) * drawingArea.height
            let pt = CGPoint(x: drawingArea.origin.x + (CGFloat(index) * stepX), y: drawingArea.maxY - normalizedHeight)
            points.append(pt)

            if index == 0 {
                path.move(to: pt)
            } else {
                path.addLine(to: pt)
            }

            // X-axis Labels
            let attrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 10), .foregroundColor: UIColor.secondaryLabel]
            let labelSize = point.label.size(withAttributes: attrs)
            point.label.draw(at: CGPoint(x: pt.x - labelSize.width/2, y: drawingArea.maxY + 5), withAttributes: attrs)
        }

        if isAreaChart {
            let areaPath = UIBezierPath(cgPath: path.cgPath)
            areaPath.addLine(to: CGPoint(x: points.last!.x, y: drawingArea.maxY))
            areaPath.addLine(to: CGPoint(x: points.first!.x, y: drawingArea.maxY))
            areaPath.close()

            themeColor.withAlphaComponent(0.3).setFill()
            areaPath.fill()
        }

        themeColor.setStroke()
        path.lineWidth = 3
        path.lineJoinStyle = .round
        path.stroke()

        // Draw dots
        for pt in points {
            let dot = UIBezierPath(arcCenter: pt, radius: 4, startAngle: 0, endAngle: .pi * 2, clockwise: true)
            UIColor.white.setFill()
            dot.fill()
            themeColor.setStroke()
            dot.lineWidth = 2
            dot.stroke()
        }
    }
}
