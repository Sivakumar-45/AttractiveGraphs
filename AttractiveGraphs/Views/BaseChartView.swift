import UIKit

class BaseChartView: UIView {
    var dataPoints: [ChartDataPoint] = []
    var themeColor: UIColor = .systemBlue

    // Zoom & Pan state
    var scale: CGFloat = 1.0
    var panOffset: CGPoint = .zero

    // Tooltip state
    let tooltipLabel = UILabel()
    var hitPoints: [(rect: CGRect, point: ChartDataPoint)] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    func setupView() {
        self.backgroundColor = .systemBackground
        self.layer.cornerRadius = 16
        self.layer.shadowColor = UIColor.black.cgColor
        self.layer.shadowOpacity = 0.1
        self.layer.shadowOffset = CGSize(width: 0, height: 4)
        self.layer.shadowRadius = 8
        self.clipsToBounds = true // Essential for zooming/panning overlap

        // Setup Tooltip
        tooltipLabel.backgroundColor = UIColor.label.withAlphaComponent(0.85)
        tooltipLabel.textColor = .systemBackground
        tooltipLabel.font = .systemFont(ofSize: 12, weight: .bold)
        tooltipLabel.textAlignment = .center
        tooltipLabel.layer.cornerRadius = 6
        tooltipLabel.layer.masksToBounds = true
        tooltipLabel.alpha = 0
        addSubview(tooltipLabel)

        // Gestures
        let pinch = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
        addGestureRecognizer(pinch)

        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        addGestureRecognizer(pan)

        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        addGestureRecognizer(tap)
    }

    @objc func handlePinch(_ gesture: UIPinchGestureRecognizer) {
        if gesture.state == .changed || gesture.state == .ended {
            // Constrain zoom between 1x and 5x
            scale = max(1.0, min(scale * gesture.scale, 5.0))
            gesture.scale = 1.0
            limitPan()
            setNeedsDisplay()
            hideTooltip()
        }
    }

    @objc func handlePan(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: self)
        if gesture.state == .changed || gesture.state == .ended {
            panOffset.x += translation.x
            limitPan()
            gesture.setTranslation(.zero, in: self)
            setNeedsDisplay()
            hideTooltip()
        }
    }

    func limitPan() {
        // Prevent panning outside of the scaled bounds
        let drawingWidth = bounds.width - 55 // Rough drawing area width
        let maxPan = -(drawingWidth * scale - drawingWidth)
        panOffset.x = min(0, max(maxPan, panOffset.x))
        panOffset.y = 0 // Horizontal pan only
    }

    @objc func handleTap(_ gesture: UITapGestureRecognizer) {
        let loc = gesture.location(in: self)

        // Hit test against stored coordinates (expanded by 15px for easy tapping)
        if let hit = hitPoints.first(where: { $0.rect.insetBy(dx: -15, dy: -15).contains(loc) }) {
            showTooltip(for: hit.point, at: CGPoint(x: hit.rect.midX, y: hit.rect.minY))
        } else {
            hideTooltip()
        }
    }

    func showTooltip(for point: ChartDataPoint, at loc: CGPoint) {
        tooltipLabel.text = " \(point.label): \(String(format: "%.0f", point.value)) "
        tooltipLabel.sizeToFit()
        tooltipLabel.frame.size.width += 16
        tooltipLabel.frame.size.height += 12
        tooltipLabel.center = CGPoint(x: loc.x, y: max(20, loc.y - 20))
        bringSubviewToFront(tooltipLabel)

        UIView.animate(withDuration: 0.2) { self.tooltipLabel.alpha = 1 }
    }

    func hideTooltip() {
        UIView.animate(withDuration: 0.2) { self.tooltipLabel.alpha = 0 }
    }

    func configure(with data: [ChartDataPoint], color: UIColor) {
        self.dataPoints = data
        self.themeColor = color
        self.setNeedsDisplay()
    }

    func drawAxes(drawingArea: CGRect, maxVal: CGFloat) {
        let path = UIBezierPath()
        // Y Axis
        path.move(to: CGPoint(x: drawingArea.minX, y: drawingArea.minY))
        path.addLine(to: CGPoint(x: drawingArea.minX, y: drawingArea.maxY))
        // X Axis
        path.addLine(to: CGPoint(x: drawingArea.maxX, y: drawingArea.maxY))

        UIColor.systemGray3.setStroke()
        path.lineWidth = 1
        path.stroke()

        // Draw Y-Axis labels (min, mid, max)
        let attrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 10), .foregroundColor: UIColor.secondaryLabel]
        let texts = ["0", "\(Int(maxVal/2))", "\(Int(maxVal))"]
        let ys = [drawingArea.maxY, drawingArea.midY, drawingArea.minY]

        for i in 0..<3 {
            let txt = texts[i]
            let size = txt.size(withAttributes: attrs)
            txt.draw(at: CGPoint(x: drawingArea.minX - size.width - 6, y: ys[i] - size.height/2), withAttributes: attrs)
        }
    }
}