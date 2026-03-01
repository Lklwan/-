import SwiftUI
import WidgetKit

// ---------------------------------------------------------------------------
// MARK: - Widget entry view
// Supports all four widget families:
//   • .accessoryRectangular  – lock screen, wide bar
//   • .accessoryCircular     – lock screen, round spot
//   • .systemSmall           – home screen 2×2
//   • .systemMedium          – home screen 4×2
// ---------------------------------------------------------------------------

struct TechFactEntryView: View {
    let entry: TechFactEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryRectangular:  lockRectangular
        case .accessoryCircular:     lockCircular
        case .systemSmall:           homeSmall
        case .systemMedium:          homeMedium
        default:                     homeSmall
        }
    }

    // ── Lock screen – rectangular ─────────────────────────────────────────────

    private var lockRectangular: some View {
        VStack(alignment: .leading, spacing: 2) {
            if let fact = entry.fact {
                Label(fact.category.rawValue, systemImage: fact.category.systemImage)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.secondary)

                Text(fact.title)
                    .font(.system(size: 11, weight: .bold))
                    .lineLimit(1)

                Text(fact.shortExtract)
                    .font(.system(size: 10))
                    .lineLimit(2)
                    .foregroundStyle(.secondary)
            } else {
                noDataView(compact: true)
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }

    // ── Lock screen – circular ────────────────────────────────────────────────

    private var lockCircular: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 2) {
                Image(systemName: entry.fact?.category.systemImage ?? "cpu")
                    .font(.system(size: 14, weight: .semibold))
                if let fact = entry.fact {
                    Text(fact.category.rawValue)
                        .font(.system(size: 8, weight: .medium))
                }
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }

    // ── Home screen – small ───────────────────────────────────────────────────

    private var homeSmall: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let fact = entry.fact {
                Label(fact.category.rawValue, systemImage: fact.category.systemImage)
                    .font(.caption2)
                    .foregroundStyle(fact.category.color)

                Text(fact.title)
                    .font(.subheadline).fontWeight(.bold)
                    .lineLimit(2)

                Text(fact.shortExtract)
                    .font(.caption)
                    .lineLimit(4)
                    .foregroundStyle(.secondary)

                Spacer(minLength: 0)

                Text(fact.fetchedAt, style: .date)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            } else {
                noDataView(compact: false)
            }
        }
        .padding(12)
        .containerBackground(.fill.tertiary, for: .widget)
    }

    // ── Home screen – medium ──────────────────────────────────────────────────

    private var homeMedium: some View {
        HStack(alignment: .top, spacing: 14) {
            if let fact = entry.fact {
                VStack(alignment: .leading, spacing: 6) {
                    Label(fact.category.rawValue, systemImage: fact.category.systemImage)
                        .font(.caption).fontWeight(.semibold)
                        .foregroundStyle(fact.category.color)

                    Text(fact.title)
                        .font(.headline).fontWeight(.bold)
                        .lineLimit(2)

                    Text(fact.extract)
                        .font(.caption)
                        .lineLimit(5)
                        .foregroundStyle(.secondary)

                    Spacer(minLength: 0)
                }

                Spacer(minLength: 0)

                VStack(alignment: .trailing) {
                    Image(systemName: fact.category.systemImage)
                        .font(.system(size: 30, weight: .light))
                        .foregroundStyle(fact.category.color.opacity(0.35))
                    Spacer(minLength: 0)
                    Text(fact.fetchedAt, style: .date)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            } else {
                noDataView(compact: false)
            }
        }
        .padding(16)
        .containerBackground(.fill.tertiary, for: .widget)
    }

    // ── Fallback ──────────────────────────────────────────────────────────────

    @ViewBuilder
    private func noDataView(compact: Bool) -> some View {
        if compact {
            Text("获取中…")
                .font(.caption2)
                .foregroundStyle(.secondary)
        } else {
            VStack {
                Image(systemName: "wifi.slash")
                    .font(.title2)
                    .foregroundStyle(.secondary)
                Text("暂无数据")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

// ---------------------------------------------------------------------------
// MARK: - Category helpers  (re-exported so the widget bundle can use them
//          without importing the main app target)
// ---------------------------------------------------------------------------

extension TechFact.TechCategory {
    var systemImage: String {
        switch self {
        case .networking: return "network"
        case .software:   return "chevron.left.forwardslash.chevron.right"
        case .hardware:   return "cpu"
        }
    }

    var color: Color {
        switch self {
        case .networking: return .blue
        case .software:   return .purple
        case .hardware:   return .orange
        }
    }
}
