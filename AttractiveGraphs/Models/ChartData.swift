import UIKit

struct ChartDataPoint: Identifiable {
    let id = UUID()
    let label: String
    let value: CGFloat
    let secondaryValue: CGFloat?

    init(label: String, value: CGFloat, secondaryValue: CGFloat? = nil) {
        self.label = label
        self.value = value
        self.secondaryValue = secondaryValue
    }
}
