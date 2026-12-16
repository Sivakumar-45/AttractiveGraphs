import UIKit

class DashboardViewController: UIViewController {
    let scrollView = UIScrollView()
    let stackView = UIStackView()

    let sampleData = [
        ChartDataPoint(label: "Mon", value: 30),
        ChartDataPoint(label: "Tue", value: 70),
        ChartDataPoint(label: "Wed", value: 45),
        ChartDataPoint(label: "Thu", value: 90),
        ChartDataPoint(label: "Fri", value: 60)
    ]

    let bubbleData = [
        ChartDataPoint(label: "1", value: 20, secondaryValue: 15),
        ChartDataPoint(label: "2", value: 80, secondaryValue: 30),
        ChartDataPoint(label: "3", value: 40, secondaryValue: 10),
        ChartDataPoint(label: "4", value: 90, secondaryValue: 25),
        ChartDataPoint(label: "5", value: 50, secondaryValue: 20)
    ]

    let heatmapData = (0..<12).map { ChartDataPoint(label: "\($0)", value: CGFloat.random(in: 10...100)) }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Attractive Graphs"
        view.backgroundColor = .systemGroupedBackground

        setupLayout()
        addCharts()
    }

    func setupLayout() {
        view.addSubview(scrollView)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        scrollView.addSubview(stackView)
        stackView.axis = .vertical
        stackView.spacing = 24
        stackView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 20),
            stackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -20),
            stackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            stackView.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40)
        ])
    }

    func addCharts() {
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

        stackView.addArrangedSubview(label)
        stackView.addArrangedSubview(view)
    }
}
