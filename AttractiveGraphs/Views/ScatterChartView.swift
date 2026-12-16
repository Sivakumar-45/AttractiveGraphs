import UIKit

class ScatterChartView: BaseChartView {
    var isBubble = false

    override func draw(_ rect: CGRect) {
        guard !dataPoints.isEmpty else { return }

        let maxX = CGFloat(dataPoints.count)
        let maxY = dataPoints.map { $0.value }.max() ?? 1

        let leftPadding: CGFloat = 35
        let bottomPadding: CGFloat = 30
        let rightPadding: CGFloat = 20
        let topPadding: CGFloat = 20
        let drawingArea = CGRect(x: leftPadding, y: topPadding, width: rect.width - leftPadding - rightPadding, height: rect.height - bottomPadding - topPadding)

        drawAxes(drawingArea: drawingArea, maxVal: maxY)

        hitPoints.removeAll()

        let context = UIGraphicsGetCurrentContext()
        context?.saveGState()
        context?.clip(to: CGRect(x: drawingArea.minX, y: 0, width: drawingArea.width, height: rect.height))

        let totalWidth = drawingArea.width * scale
        let textAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 10), .foregroundColor: UIColor.secondaryLabel]

        for (index, point) in dataPoints.enumerated() {
            let x = drawingArea.origin.x + ((CGFloat(index) / maxX) * totalWidth) + panOffset.x + (totalWidth/maxX)/2
            let y = drawingArea.maxY - ((point.value / maxY) * drawingArea.height)

            let radius: CGFloat = isBubble ? (point.secondaryValue ?? 10) * scale : 6 * scale
            let pt = CGPoint(x: x, y: y)

            let circle = UIBezierPath(arcCenter: pt, radius: radius, startAngle: 0, endAngle: .pi * 2, clockwise: true)
            themeColor.withAlphaComponent(isBubble ? 0.6 : 1.0).setFill()
            circle.fill()

            let hitRect = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
            hitPoints.append((rect: hitRect, point: point))

            // X-Axis Label
            let labelSize = point.label.size(withAttributes: textAttrs)
            point.label.draw(at: CGPoint(x: pt.x - labelSize.width/2, y: drawingArea.maxY + 8), withAttributes: textAttrs)
        }

        context?.restoreGState()
    }
}