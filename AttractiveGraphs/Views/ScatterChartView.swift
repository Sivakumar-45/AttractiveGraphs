import UIKit

class ScatterChartView: BaseChartView {
    var isBubble = false

    override func draw(_ rect: CGRect) {
        guard !dataPoints.isEmpty else { return }

        let maxX = CGFloat(dataPoints.count) // Assuming evenly spaced X for simplicity of data model
        let maxY = dataPoints.map { $0.value }.max() ?? 1

        let padding: CGFloat = 20
        let drawingArea = CGRect(x: padding, y: padding, width: rect.width - (padding * 2), height: rect.height - (padding * 2))

        for (index, point) in dataPoints.enumerated() {
            let x = drawingArea.origin.x + (CGFloat(index) / maxX) * drawingArea.width
            let y = drawingArea.maxY - ((point.value / maxY) * drawingArea.height)

            let radius: CGFloat = isBubble ? (point.secondaryValue ?? 10) : 6
            let pt = CGPoint(x: x, y: y)

            let circle = UIBezierPath(arcCenter: pt, radius: radius, startAngle: 0, endAngle: .pi * 2, clockwise: true)
            themeColor.withAlphaComponent(isBubble ? 0.6 : 1.0).setFill()
            circle.fill()
        }
    }
}
