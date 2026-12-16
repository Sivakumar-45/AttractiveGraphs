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

            // Draw Data Text (Percentage) directly inside the slice!
            let midAngle = currentAngle + (angle / 2)
            let textRadius = radius * (isDonut ? 0.75 : 0.6)
            let textX = center.x + cos(midAngle) * textRadius
            let textY = center.y + sin(midAngle) * textRadius

            let percentText = "\(Int((point.value / total) * 100))%"
            let attrs: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 12), .foregroundColor: UIColor.white]
            let size = percentText.size(withAttributes: attrs)
            percentText.draw(at: CGPoint(x: textX - size.width/2, y: textY - size.height/2), withAttributes: attrs)

            currentAngle += angle
        }

        if isDonut {
            let innerPath = UIBezierPath(arcCenter: center, radius: radius * 0.6, startAngle: 0, endAngle: .pi * 2, clockwise: true)
            self.backgroundColor?.setFill()
            innerPath.fill()
        }
    }

    override func handleTap(_ gesture: UITapGestureRecognizer) {
        let loc = gesture.location(in: self)
        let total = dataPoints.map { $0.value }.reduce(0, +)
        let center = CGPoint(x: bounds.width/2, y: bounds.height/2)
        let radius = min(bounds.width, bounds.height) / 2 - 20

        let dx = loc.x - center.x
        let dy = loc.y - center.y
        let distance = sqrt(dx*dx + dy*dy)

        // Ensure tap is within the pie slice boundary
        if distance <= radius && (!isDonut || distance >= radius * 0.6) {
            var tapAngle = atan2(dy, dx)
            if tapAngle < -.pi/2 { tapAngle += 2 * .pi } // Normalize to match drawing angles

            var currentAngle: CGFloat = -.pi / 2
            for point in dataPoints {
                let angle = (point.value / total) * (.pi * 2)
                let endAngle = currentAngle + angle

                // Show tooltip if tap angle falls inside this slice
                if tapAngle >= currentAngle && tapAngle <= endAngle {
                    showTooltip(for: point, at: loc)
                    return
                }
                currentAngle += angle
            }
        }
        hideTooltip()
    }
}
