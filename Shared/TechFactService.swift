import Foundation

// Shared between the main app target and the widget extension target.
// Uses Wikipedia's REST API so no API key is needed.

final class TechFactService {
    static let shared = TechFactService()
    private init() {}

    // App Group suite so the widget can read facts cached by the main app.
    private let suiteName = "group.com.techfacts.shared"
    private let cachedFactKey = "cached_tech_fact"

    // ---------------------------------------------------------------------------
    // MARK: - Topic list
    // ---------------------------------------------------------------------------
    // Each entry is (wikipedia-article-slug, category).
    // The slug is used verbatim in the Wikipedia REST URL, so multi-word titles
    // must use underscores and percent-encoding where required.
    private let topics: [(slug: String, category: TechFact.TechCategory)] = [
        // ── Networking ────────────────────────────────────────────────────────
        ("TCP/IP",                              .networking),
        ("HTTP",                                .networking),
        ("Domain_Name_System",                  .networking),
        ("IPv6",                                .networking),
        ("WebSocket",                           .networking),
        ("OSI_model",                           .networking),
        ("Ethernet",                            .networking),
        ("Wi-Fi",                               .networking),
        ("Bluetooth",                           .networking),
        ("5G_NR",                               .networking),
        ("Virtual_private_network",             .networking),
        ("Firewall_(computing)",                .networking),
        ("Load_balancing_(computing)",          .networking),
        ("Content_delivery_network",            .networking),
        ("HTTPS",                               .networking),
        ("Transport_Layer_Security",            .networking),
        ("Transmission_Control_Protocol",       .networking),
        ("User_Datagram_Protocol",              .networking),
        ("Border_Gateway_Protocol",             .networking),
        ("QUIC",                                .networking),
        ("Network_address_translation",         .networking),
        ("Software-defined_networking",         .networking),
        ("Zero-trust_security_model",           .networking),

        // ── Software ──────────────────────────────────────────────────────────
        ("Algorithm",                           .software),
        ("Operating_system",                    .software),
        ("Linux_kernel",                        .software),
        ("Machine_learning",                    .software),
        ("Artificial_intelligence",             .software),
        ("Cryptography",                        .software),
        ("Docker_(software)",                   .software),
        ("Kubernetes",                          .software),
        ("Git",                                 .software),
        ("Compiler",                            .software),
        ("Database",                            .software),
        ("SQL",                                 .software),
        ("Representational_state_transfer",     .software),
        ("GraphQL",                             .software),
        ("Cloud_computing",                     .software),
        ("Blockchain",                          .software),
        ("Binary_search_algorithm",             .software),
        ("Hash_function",                       .software),
        ("Garbage_collection_(computer_science)", .software),
        ("Virtual_machine",                     .software),
        ("Microservices",                       .software),
        ("Continuous_integration",              .software),
        ("Functional_programming",              .software),
        ("WebAssembly",                         .software),
        ("Large_language_model",                .software),
        ("Transformer_(deep_learning_architecture)", .software),
        ("Serverless_computing",                .software),

        // ── Hardware ──────────────────────────────────────────────────────────
        ("Central_processing_unit",             .hardware),
        ("Random-access_memory",                .hardware),
        ("Solid-state_drive",                   .hardware),
        ("Graphics_processing_unit",            .hardware),
        ("Transistor",                          .hardware),
        ("Moore%27s_law",                       .hardware),
        ("ARM_architecture",                    .hardware),
        ("RISC-V",                              .hardware),
        ("USB",                                 .hardware),
        ("PCI_Express",                         .hardware),
        ("Dynamic_random-access_memory",        .hardware),
        ("CPU_cache",                           .hardware),
        ("Instruction_pipelining",              .hardware),
        ("Quantum_computing",                   .hardware),
        ("Apple_silicon",                       .hardware),
        ("Neural_processing_unit",              .hardware),
        ("Hard_disk_drive",                     .hardware),
        ("Printed_circuit_board",               .hardware),
        ("Field-programmable_gate_array",       .hardware),
        ("Application-specific_integrated_circuit", .hardware),
    ]

    // ---------------------------------------------------------------------------
    // MARK: - Public API
    // ---------------------------------------------------------------------------

    /// Returns today's fact. Uses a persistent cache so repeated calls within
    /// the same calendar day never hit the network twice.
    func fetchFact() async throws -> TechFact {
        if let cached = loadCachedFact(), Calendar.current.isDateInToday(cached.fetchedAt) {
            return cached
        }
        let topic = dailyTopic()
        let fact = try await fetchFromWikipedia(slug: topic.slug, category: topic.category)
        cacheFact(fact)
        return fact
    }

    // ---------------------------------------------------------------------------
    // MARK: - Topic selection
    // ---------------------------------------------------------------------------

    /// Picks the topic for today deterministically using the day-of-year as an
    /// index, so it advances by one topic each day and repeats yearly.
    private func dailyTopic() -> (slug: String, category: TechFact.TechCategory) {
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return topics[dayOfYear % topics.count]
    }

    // ---------------------------------------------------------------------------
    // MARK: - Network
    // ---------------------------------------------------------------------------

    private func fetchFromWikipedia(
        slug: String,
        category: TechFact.TechCategory
    ) async throws -> TechFact {
        // The slug may already contain percent-encoded characters (e.g. Moore%27s_law).
        // Construct the URL preserving them.
        let urlString = "https://en.wikipedia.org/api/rest_v1/page/summary/\(slug)"
        guard let url = URL(string: urlString) else {
            throw TechFactError.invalidURL
        }

        var request = URLRequest(url: url, timeoutInterval: 15)
        request.setValue(
            "TechFactsiOS/1.0 (iOS Widget; https://github.com/techfacts)",
            forHTTPHeaderField: "User-Agent"
        )

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw TechFactError.networkError
        }

        let summary = try JSONDecoder().decode(WikipediaSummary.self, from: data)
        return TechFact(
            id: UUID(),
            title: summary.displaytitle ?? summary.title,
            extract: summary.extract,
            category: category,
            pageURL: summary.content_urls?.mobile?.page,
            fetchedAt: Date()
        )
    }

    // ---------------------------------------------------------------------------
    // MARK: - Cache
    // ---------------------------------------------------------------------------

    private func defaults() -> UserDefaults {
        UserDefaults(suiteName: suiteName) ?? .standard
    }

    private func cacheFact(_ fact: TechFact) {
        guard let data = try? JSONEncoder().encode(fact) else { return }
        defaults().set(data, forKey: cachedFactKey)
    }

    func loadCachedFact() -> TechFact? {
        guard let data = defaults().data(forKey: cachedFactKey) else { return nil }
        return try? JSONDecoder().decode(TechFact.self, from: data)
    }
}

// ---------------------------------------------------------------------------
// MARK: - Wikipedia response model
// ---------------------------------------------------------------------------

private struct WikipediaSummary: Decodable {
    let title: String
    let displaytitle: String?
    let extract: String
    let content_urls: ContentURLs?

    struct ContentURLs: Decodable {
        let mobile: MobileURLs?
        struct MobileURLs: Decodable {
            let page: String?
        }
    }
}

// ---------------------------------------------------------------------------
// MARK: - Errors
// ---------------------------------------------------------------------------

enum TechFactError: LocalizedError {
    case invalidURL
    case networkError
    case decodingError

    var errorDescription: String? {
        switch self {
        case .invalidURL:     return "无效的请求地址"
        case .networkError:   return "网络请求失败，请检查网络连接后重试"
        case .decodingError:  return "数据解析失败"
        }
    }
}
