import WidgetKit
import SwiftUI

// ---------------------------------------------------------------------------
// MARK: - Widget definition
// ---------------------------------------------------------------------------

struct TechFactsWidget: Widget {
    let kind = "TechFactsWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TechFactProvider()) { entry in
            TechFactEntryView(entry: entry)
        }
        .configurationDisplayName("每日科技知识")
        .description("每天一条计算机相关知识，涵盖网络、软件与硬件。")
        .supportedFamilies([
            // Lock screen families (iOS 16+)
            .accessoryRectangular,
            .accessoryCircular,
            // Home screen families
            .systemSmall,
            .systemMedium,
        ])
    }
}

// ---------------------------------------------------------------------------
// MARK: - Widget bundle entry point
// ---------------------------------------------------------------------------

@main
struct TechFactsWidgetBundle: WidgetBundle {
    var body: some Widget {
        TechFactsWidget()
    }
}

// ---------------------------------------------------------------------------
// MARK: - Xcode preview
// ---------------------------------------------------------------------------

#Preview(as: .accessoryRectangular) {
    TechFactsWidget()
} timeline: {
    TechFactEntry(
        date: .now,
        fact: TechFact(
            id: UUID(),
            title: "TCP/IP",
            extract: "TCP/IP 是互联网通信的基础协议族。",
            category: .networking,
            pageURL: nil,
            fetchedAt: .now
        )
    )
}

#Preview(as: .systemMedium) {
    TechFactsWidget()
} timeline: {
    TechFactEntry(
        date: .now,
        fact: TechFact(
            id: UUID(),
            title: "Machine Learning",
            extract: "Machine learning is a branch of artificial intelligence (AI) and computer science which focuses on the use of data and algorithms to imitate the way that humans learn.",
            category: .software,
            pageURL: nil,
            fetchedAt: .now
        )
    )
}
