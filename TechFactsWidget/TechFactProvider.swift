import WidgetKit
import Foundation

// ---------------------------------------------------------------------------
// MARK: - Timeline Entry
// ---------------------------------------------------------------------------

struct TechFactEntry: TimelineEntry {
    let date: Date
    let fact: TechFact?
}

// ---------------------------------------------------------------------------
// MARK: - Timeline Provider
// ---------------------------------------------------------------------------

struct TechFactProvider: TimelineProvider {

    // Shown while the widget is being added to the lock screen.
    func placeholder(in context: Context) -> TechFactEntry {
        TechFactEntry(date: .now, fact: placeholderFact)
    }

    // Shown in the widget gallery preview.
    func getSnapshot(in context: Context, completion: @escaping (TechFactEntry) -> Void) {
        if context.isPreview {
            completion(TechFactEntry(date: .now, fact: placeholderFact))
            return
        }
        Task {
            let fact = (try? await TechFactService.shared.fetchFact())
                    ?? TechFactService.shared.loadCachedFact()
            completion(TechFactEntry(date: .now, fact: fact))
        }
    }

    // Called by WidgetKit when it needs a new timeline.
    func getTimeline(in context: Context, completion: @escaping (Timeline<TechFactEntry>) -> Void) {
        Task {
            let fact = (try? await TechFactService.shared.fetchFact())
                    ?? TechFactService.shared.loadCachedFact()
            let entry = TechFactEntry(date: .now, fact: fact)

            // Schedule next refresh at midnight (fact changes daily).
            let midnight = nextMidnight()
            let timeline = Timeline(entries: [entry], policy: .after(midnight))
            completion(timeline)
        }
    }

    // ---------------------------------------------------------------------------
    // MARK: - Helpers
    // ---------------------------------------------------------------------------

    private var placeholderFact: TechFact {
        TechFact(
            id: UUID(),
            title: "TCP/IP 协议",
            extract: "TCP/IP 是互联网通信的基础协议族，负责将数据分割成数据包并在网络中可靠地传输和重组。",
            category: .networking,
            pageURL: nil,
            fetchedAt: .now
        )
    }

    private func nextMidnight() -> Date {
        var components = Calendar.current.dateComponents([.year, .month, .day], from: .now)
        components.day! += 1
        components.hour = 0
        components.minute = 0
        components.second = 0
        return Calendar.current.date(from: components) ?? Date(timeIntervalSinceNow: 86_400)
    }
}
