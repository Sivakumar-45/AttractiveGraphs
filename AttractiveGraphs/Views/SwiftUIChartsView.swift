import SwiftUI
import Charts

struct SwiftUIChartsView: View {
    let sampleData: [ChartDataPoint]
    let bubbleData: [ChartDataPoint]
    let heatmapData: [ChartDataPoint]
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                ChartSection(title: "Bar Chart") {
                    Chart(sampleData) { point in
                        BarMark(
                            x: .value("Day", point.label),
                            y: .value("Value", Double(point.value))
                        )
                        .foregroundStyle(Color.blue.gradient)
                        .annotation(position: .top) {
                            Text("\(Int(point.value))")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                    .frame(height: 200)
                }

                ChartSection(title: "Line Chart") {
                    Chart(sampleData) { point in
                        LineMark(
                            x: .value("Day", point.label),
                            y: .value("Value", Double(point.value))
                        )
                        .symbol(Circle())
                        .foregroundStyle(Color.red.gradient)
                        .annotation(position: .top) {
                            Text("\(Int(point.value))")
                                .font(.caption2)
                        }
                    }
                    .frame(height: 200)
                }

                ChartSection(title: "Area Chart") {
                    Chart(sampleData) { point in
                        AreaMark(
                            x: .value("Day", point.label),
                            y: .value("Value", Double(point.value))
                        )
                        .foregroundStyle(Color.indigo.opacity(0.3).gradient)

                        LineMark(
                            x: .value("Day", point.label),
                            y: .value("Value", Double(point.value))
                        )
                        .symbol(Circle())
                        .foregroundStyle(Color.indigo)
                    }
                    .frame(height: 200)
                }

                ChartSection(title: "Scatter / Bubble Chart") {
                    Chart(bubbleData) { point in
                        PointMark(
                            x: .value("ID", point.label),
                            y: .value("Value", Double(point.value))
                        )
                        .symbolSize(point.secondaryValue != nil ? Double(point.secondaryValue! * 10) : 100)
                        .foregroundStyle(Color.purple.gradient)
                    }
                    .frame(height: 200)
                }

                ChartSection(title: "Pie Chart") {
                    SwiftUIPieChart(data: sampleData, isDonut: false)
                        .frame(height: 220)
                }

                ChartSection(title: "Donut Chart") {
                    SwiftUIPieChart(data: sampleData, isDonut: true)
                        .frame(height: 220)
                }
            }
            .padding()
        }
        .background(Color(UIColor.systemGroupedBackground))
    }
}

// Reusable Section wrapper
struct ChartSection<Content: View>: View {
    let title: String
    let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.system(size: 18, weight: .bold))

            content
                .padding()
                .background(Color(UIColor.systemBackground))
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
        }
    }
}

// Custom Pie Chart implementation in SwiftUI using Canvas to support iOS 16
// (Since native SectorMark was added in iOS 17)
struct SwiftUIPieChart: View {
    let data: [ChartDataPoint]
    let isDonut: Bool

    var body: some View {
        Canvas { context, size in
            let total = data.map { $0.value }.reduce(0, +)
            let center = CGPoint(x: size.width/2, y: size.height/2)
            let radius = min(size.width, size.height) / 2

            var currentAngle = Angle.degrees(-90)
            let colors: [Color] = [.blue, .cyan, .teal, .mint, .indigo, .purple]

            for (index, point) in data.enumerated() {
                let angle = Angle.degrees(Double(point.value / total) * 360)
                let endAngle = currentAngle + angle

                var path = Path()
                path.move(to: center)
                path.addArc(center: center, radius: radius, startAngle: currentAngle, endAngle: endAngle, clockwise: false)
                path.closeSubpath()

                context.fill(path, with: .color(colors[index % colors.count]))

                // Draw text labels
                let midAngle = currentAngle + (angle / 2)
                let textRadius = radius * (isDonut ? 0.75 : 0.6)
                let textX = center.x + cos(midAngle.radians) * textRadius
                let textY = center.y + sin(midAngle.radians) * textRadius

                let text = Text("\(Int((point.value/total)*100))%").font(.caption).bold().foregroundColor(.white)
                context.draw(text, at: CGPoint(x: textX, y: textY), anchor: .center)

                currentAngle = endAngle
            }

            if isDonut {
                var innerPath = Path()
                innerPath.addArc(center: center, radius: radius * 0.5, startAngle: .zero, endAngle: .degrees(360), clockwise: false)
                context.blendMode = .destinationOut
                context.fill(innerPath, with: .color(.black))
                context.blendMode = .normal
            }
        }
    }
}
