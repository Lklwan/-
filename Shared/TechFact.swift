import Foundation

struct TechFact: Codable, Identifiable {
    let id: UUID
    let title: String
    let extract: String
    let category: TechCategory
    let pageURL: String?
    let fetchedAt: Date

    enum TechCategory: String, Codable, CaseIterable {
        case networking = "网络"
        case software = "软件"
        case hardware = "硬件"
    }

    /// First ~200 characters of extract, used in compact widget views.
    var shortExtract: String {
        let max = 200
        guard extract.count > max else { return extract }
        let end = extract.index(extract.startIndex, offsetBy: max)
        return String(extract[..<end]) + "…"
    }
}
