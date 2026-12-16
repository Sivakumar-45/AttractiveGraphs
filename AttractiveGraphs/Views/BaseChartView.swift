import UIKit

class BaseChartView: UIView {
    var dataPoints: [ChartDataPoint] = []
    var themeColor: UIColor = .systemBlue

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
    }

    func configure(with data: [ChartDataPoint], color: UIColor) {
        self.dataPoints = data
        self.themeColor = color
        self.setNeedsDisplay()
    }
}
