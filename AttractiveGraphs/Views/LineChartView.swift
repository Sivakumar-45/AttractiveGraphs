import UIKit

class LineChartView: BaseChartView {
    var isAreaChart = false

    override func draw(_ rect: CGRect) {
        guard dataPoints.count > 1 else { return }

        let maxVal = dataPoints.map { $0.value }.max() ?? 1

        let leftPadding: CGFloat = 35
        let bottomPadding: CGFloat = 30
        let rightPadding: CGFloat = 20
        let topPadding: CGFloat = 20
        let drawingArea = CGRect(x: leftPadding, y: topPadding, width: rect.width - leftPadding - rightPadding, height: rect.height - bottomPadding - topPadding)

        drawAxes(drawingArea: drawingArea, maxVal: maxVal)

        hitPoints.removeAll()

        let context = UIGraphicsGetCurrentContext()
        context?.saveGState()
        context?.clip(to: CGRect(x: drawingArea.minX, y: 0, width: drawingArea.width, height: rect.height))

        let totalWidth = drawingArea.width * scale
        let stepX = totalWidth / CGFloat(dataPoints.count - 1)

        let path = UIBezierPath()
        var points: [CGPoint] = []
        let textAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 10), .foregroundColor: UIColor.secondaryLabel]

        for (index, point) in dataPoints.enumerated() {
            let normalizedHeight = (point.value / maxVal) * drawingArea.height
            let pt = CGPoint(x: drawingArea.origin.x + (CGFloat(index) * stepX) + panOffset.x, y: drawingArea.maxY - normalizedHeight)
            points.append(pt)

            if index == 0 {
                path.move(to: pt)
            } else {
                path.addLine(to: pt)
            }

            // Hitbox for point
            let hitRect = CGRect(x: pt.x - 5, y: pt.y - 5, width: 10, height: 10)
            hitPoints.append((rect: hitRect, point: point))

            // X-Axis Label
            let labelSize = point.label.size(withAttributes: textAttrs)
            point.label.draw(at: CGPoint(x: pt.x - labelSize.width/2, y: drawingArea.maxY + 8), withAttributes: textAttrs)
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

        for pt in points {
            let dot = UIBezierPath(arcCenter: pt, radius: 4, startAngle: 0, endAngle: .pi * 2, clockwise: true)
            UIColor.white.setFill()
            dot.fill()
            themeColor.setStroke()
            dot.lineWidth = 2
            dot.stroke()
        }

        context?.restoreGState()
    }
}