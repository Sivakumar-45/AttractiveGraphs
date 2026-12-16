import UIKit

class PieChartView: BaseChartView {
    var isDonut = false

    override func draw(_ rect: CGRect) {
        guard !dataPoints.isEmpty else { return }

        let total = dataPoints.map { $0.value }.reduce(0, +)
        let center = CGPoint(x: rect.width/2, y: rect.height/2)
        let radius = min(rect.width, rect.height) / 2 - 20

        var currentAngle: CGFloat = -.pi / 2

        let colors: [UIColor] = [themeColor, themeColor.withAlphaComponent(0.8), themeColor.withAlphaComponent(0.6), themeColor.withAlphaComponent(0.4), themeColor.withAlphaComponent(0.2)]

        for (index, point) in dataPoints.enumerated() {
            let angle = (point.value / total) * (.pi * 2)
            let path = UIBezierPath()
            path.move(to: center)
            path.addArc(withCenter: center, radius: radius, startAngle: currentAngle, endAngle: currentAngle + angle, clockwise: true)
            path.close()

            colors[index % colors.count].setFill()
            path.fill()

            UIColor.white.setStroke()
            path.lineWidth = 2
            path.stroke()

            currentAngle += angle
        }

        if isDonut {
            let innerPath = UIBezierPath(arcCenter: center, radius: radius * 0.6, startAngle: 0, endAngle: .pi * 2, clockwise: true)
            self.backgroundColor?.setFill()
            innerPath.fill()
        }
    }
}
