import SwiftUI
import WidgetKit

struct ContentView: View {
    @State private var fact: TechFact?
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if isLoading {
                        loadingView
                    } else if let fact {
                        FactCardView(fact: fact)
                    } else if let error = errorMessage {
                        ErrorView(message: error, onRetry: { Task { await load() } })
                    }

                    HowToAddWidgetCard()
                }
                .padding()
            }
            .navigationTitle("每日科技知识")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        Task { await forceRefresh() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(isLoading)
                }
            }
        }
        .task { await load() }
    }

    // MARK: - Sub-views

    private var loadingView: some View {
        VStack(spacing: 12) {
            ProgressView()
            Text("正在获取今日知识…")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 80)
    }

    // MARK: - Actions

    private func load() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        do {
            fact = try await TechFactService.shared.fetchFact()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    private func forceRefresh() async {
        // Invalidate cache by clearing today's cached entry, then reload.
        fact = nil
        await load()
        // Tell WidgetKit to reload timelines so the lock screen widget
        // immediately shows the freshly fetched fact.
        WidgetCenter.shared.reloadAllTimelines()
    }
}

// ---------------------------------------------------------------------------
// MARK: - FactCardView
// ---------------------------------------------------------------------------

struct FactCardView: View {
    let fact: TechFact

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Header row: category badge + date
            HStack {
                CategoryBadge(category: fact.category)
                Spacer()
                Text(fact.fetchedAt, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            // Title
            Text(fact.title)
                .font(.title2)
                .fontWeight(.bold)

            // Extract
            Text(fact.extract)
                .font(.body)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            // Wikipedia link
            if let urlString = fact.pageURL, let url = URL(string: urlString) {
                Link(destination: url) {
                    Label("在维基百科查看更多", systemImage: "arrow.up.right.square")
                        .font(.caption)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// ---------------------------------------------------------------------------
// MARK: - CategoryBadge
// ---------------------------------------------------------------------------

struct CategoryBadge: View {
    let category: TechFact.TechCategory

    var body: some View {
        Label(category.rawValue, systemImage: category.systemImage)
            .font(.caption)
            .fontWeight(.medium)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(category.color.opacity(0.15))
            .foregroundStyle(category.color)
            .clipShape(Capsule())
    }
}

// ---------------------------------------------------------------------------
// MARK: - HowToAddWidgetCard
// ---------------------------------------------------------------------------

struct HowToAddWidgetCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("如何添加锁屏小组件", systemImage: "info.circle.fill")
                .font(.headline)

            VStack(alignment: .leading, spacing: 8) {
                step("1", "长按锁屏壁纸，进入编辑模式")
                step("2", "点击「自定义」")
                step("3", "点击锁屏上的小组件区域")
                step("4", "找到「每日科技知识」并点击添加")
                step("5", "点击右上角「完成」保存")
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func step(_ number: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(number)
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .frame(width: 20, height: 20)
                .background(Color.accentColor)
                .clipShape(Circle())
            Text(text)
                .font(.subheadline)
        }
    }
}

// ---------------------------------------------------------------------------
// MARK: - ErrorView
// ---------------------------------------------------------------------------

struct ErrorView: View {
    let message: String
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.largeTitle)
                .foregroundStyle(.orange)
            Text(message)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("重试", action: onRetry)
                .buttonStyle(.borderedProminent)
        }
        .padding(.top, 80)
    }
}

// ---------------------------------------------------------------------------
// MARK: - TechFact category helpers (used by both app and widget)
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
