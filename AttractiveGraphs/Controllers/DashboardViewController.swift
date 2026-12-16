import UIKit
import SwiftUI

class DashboardViewController: UIViewController {
    let segmentedControl = UISegmentedControl(items: ["UIKit Graphs", "SwiftUI Graphs"])

    // Container for UIKit charts
    let uikitScrollView = UIScrollView()
    let uikitStackView = UIStackView()

    // Container for SwiftUI charts
    var swiftUIHost: UIHostingController<SwiftUIChartsView>!

    // Master Sample Data
    let sampleData = [
        ChartDataPoint(label: "Mon", value: 30),
        ChartDataPoint(label: "Tue", value: 70),
        ChartDataPoint(label: "Wed", value: 45),
        ChartDataPoint(label: "Thu", value: 90),
        ChartDataPoint(label: "Fri", value: 60)
    ]

    let bubbleData = [
        ChartDataPoint(label: "1", value: 20, secondaryValue: 1.5),
        ChartDataPoint(label: "2", value: 80, secondaryValue: 3.0),
        ChartDataPoint(label: "3", value: 40, secondaryValue: 1.0),
        ChartDataPoint(label: "4", value: 90, secondaryValue: 2.5),
        ChartDataPoint(label: "5", value: 50, secondaryValue: 2.0)
    ]

    let heatmapData = (0..<12).map { ChartDataPoint(label: "\($0)", value: CGFloat.random(in: 10...100)) }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Attractive Graphs"
        view.backgroundColor = .systemGroupedBackground

        setupSegmentedControl()
        setupUIKitLayout()
        setupSwiftUILayout()

        addUIKitCharts()
        updateVisibility() // Display chosen segment
    }

    func setupSegmentedControl() {
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.addTarget(self, action: #selector(segmentChanged), for: .valueChanged)
        navigationItem.titleView = segmentedControl
    }

    @objc func segmentChanged() {
        updateVisibility()
    }

    func updateVisibility() {
        let isUIKit = segmentedControl.selectedSegmentIndex == 0
        uikitScrollView.isHidden = !isUIKit
        swiftUIHost.view.isHidden = isUIKit
    }

    // MARK: - UIKit Layout
    func setupUIKitLayout() {
        view.addSubview(uikitScrollView)
        uikitScrollView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            uikitScrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            uikitScrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            uikitScrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            uikitScrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        uikitScrollView.addSubview(uikitStackView)
        uikitStackView.axis = .vertical
        uikitStackView.spacing = 24
        uikitStackView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            uikitStackView.topAnchor.constraint(equalTo: uikitScrollView.topAnchor, constant: 20),
            uikitStackView.bottomAnchor.constraint(equalTo: uikitScrollView.bottomAnchor, constant: -20),
            uikitStackView.leadingAnchor.constraint(equalTo: uikitScrollView.leadingAnchor, constant: 20),
            uikitStackView.trailingAnchor.constraint(equalTo: uikitScrollView.trailingAnchor, constant: -20),
            uikitStackView.widthAnchor.constraint(equalTo: uikitScrollView.widthAnchor, constant: -40)
        ])
    }

    // MARK: - SwiftUI Layout
    func setupSwiftUILayout() {
        let chartsView = SwiftUIChartsView(sampleData: sampleData, bubbleData: bubbleData, heatmapData: heatmapData)
        swiftUIHost = UIHostingController(rootView: chartsView)

        addChild(swiftUIHost)
        view.addSubview(swiftUIHost.view)
        swiftUIHost.view.translatesAutoresizingMaskIntoConstraints = false
        swiftUIHost.view.backgroundColor = .clear

        NSLayoutConstraint.activate([
            swiftUIHost.view.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            swiftUIHost.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            swiftUIHost.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            swiftUIHost.view.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        swiftUIHost.didMove(toParent: self)
    }

    // MARK: - Add UIKit Charts to Stack
    func addUIKitCharts() {
        addChartSection(title: "Column / Bar Chart", view: BarChartView(), data: sampleData, color: .systemBlue)
        addChartSection(title: "Line Chart", view: LineChartView(), data: sampleData, color: .systemRed)

        let areaChart = LineChartView()
        areaChart.isAreaChart = true
        addChartSection(title: "Area Chart", view: areaChart, data: sampleData, color: .systemIndigo)

        addChartSection(title: "Pie Chart", view: PieChartView(), data: sampleData, color: .systemOrange)

        let donutChart = PieChartView()
        donutChart.isDonut = true
        addChartSection(title: "Donut Chart", view: donutChart, data: sampleData, color: .systemTeal)

        addChartSection(title: "Scatter Chart", view: ScatterChartView(), data: bubbleData, color: .systemPurple)

        let bubbleChart = ScatterChartView()
        bubbleChart.isBubble = true
        addChartSection(title: "Bubble Chart", view: bubbleChart, data: bubbleData, color: .systemPink)

        addChartSection(title: "Heatmap Chart", view: HeatmapView(), data: heatmapData, color: .systemGreen)

        let gaugeData = [ChartDataPoint(label: "Score", value: 78)]
        addChartSection(title: "Gauge Chart", view: GaugeChartView(), data: gaugeData, color: .systemMint, height: 180)
    }

    func addChartSection(title: String, view: BaseChartView, data: [ChartDataPoint], color: UIColor, height: CGFloat = 220) {
        let label = UILabel()
        label.text = title
        label.font = .systemFont(ofSize: 18, weight: .bold)

        view.configure(with: data, color: color)
        view.heightAnchor.constraint(equalToConstant: height).isActive = true

        uikitStackView.addArrangedSubview(label)
        uikitStackView.addArrangedSubview(view)
    }
}
