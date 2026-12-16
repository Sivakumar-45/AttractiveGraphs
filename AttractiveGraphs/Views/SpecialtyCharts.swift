import UIKit

class GaugeChartView: BaseChartView {
    override func draw(_ rect: CGRect) {
        let center = CGPoint(x: rect.width/2, y: rect.height - 30)
        let radius = min(rect.width, rect.height) - 40

        // Background track
        let trackPath = UIBezierPath(arcCenter: center, radius: radius, startAngle: .pi, endAngle: 0, clockwise: true)
        UIColor.systemGray5.setStroke()
        trackPath.lineWidth = 20
        trackPath.lineCapStyle = .round
        trackPath.stroke()

        // Value track
        guard let val = dataPoints.first?.value else { return }
        let endAngle = .pi + ((val / 100) * .pi) // assuming 100 is max

        let valuePath = UIBezierPath(arcCenter: center, radius: radius, startAngle: .pi, endAngle: endAngle, clockwise: true)
        themeColor.setStroke()
        valuePath.lineWidth = 20
        valuePath.lineCapStyle = .round
        valuePath.stroke()

        // Label
        let attrs: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 24), .foregroundColor: UIColor.label]
        let txt = "\(Int(val))%"
        let size = txt.size(withAttributes: attrs)
        txt.draw(at: CGPoint(x: center.x - size.width/2, y: center.y - 20), withAttributes: attrs)
    }
}

class HeatmapView: BaseChartView {
    override func draw(_ rect: CGRect) {
        let rows = 3
        let cols = 4
        let padding: CGFloat = 16

        let w = (rect.width - padding*2) / CGFloat(cols)
        let h = (rect.height - padding*2) / CGFloat(rows)

        var i = 0
        for r in 0..<rows {
            for c in 0..<cols {
                guard i < dataPoints.count else { return }
                let point = dataPoints[i]

                let cellRect = CGRect(x: padding + CGFloat(c)*w, y: padding + CGFloat(r)*h, width: w-2, height: h-2)
                let path = UIBezierPath(roundedRect: cellRect, cornerRadius: 4)

                let maxVal: CGFloat = 100
                let alpha = max(0.1, min(1.0, point.value / maxVal))

                themeColor.withAlphaComponent(alpha).setFill()
                path.fill()
                i += 1
            }
        }
    }
}
