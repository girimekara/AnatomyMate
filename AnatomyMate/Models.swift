import Foundation

/// Body regions, in study order. Shoulder & Arm and Hip & Thigh are the
/// free tier (the most-tested regions); Pro unlocks all six.
enum Region: String, CaseIterable, Codable, Identifiable {
    case headNeck
    case shoulderArm
    case forearmHand
    case trunkBack
    case hipThigh
    case legFoot

    var id: String { rawValue }

    func title(language: AppLanguage) -> String {
        switch self {
        case .headNeck: return language.string("Head & Neck")
        case .shoulderArm: return language.string("Shoulder & Arm")
        case .forearmHand: return language.string("Forearm & Hand")
        case .trunkBack: return language.string("Trunk & Back")
        case .hipThigh: return language.string("Hip & Thigh")
        case .legFoot: return language.string("Leg & Foot")
        }
    }

    /// Asset catalog name of the region illustration (AI-generated
    /// ecorche plate; see Help for the visual-aid note).
    var imageName: String {
        switch self {
        case .headNeck: return "RegionHeadNeck"
        case .shoulderArm: return "RegionShoulderArm"
        case .forearmHand: return "RegionForearmHand"
        case .trunkBack: return "RegionTrunkBack"
        case .hipThigh: return "RegionHipThigh"
        case .legFoot: return "RegionLegFoot"
        }
    }

    var isFree: Bool {
        self == .shoulderArm || self == .hipThigh
    }
}

/// One muscle. Every field exists in English and Japanese; the display
/// language is chosen in-app and only that language is shown, while
/// search matches both. Fully offline.
struct Muscle: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let nameJA: String
    let region: Region
    let origin: String
    let insertion: String
    let action: String
    let innervation: String
    let originJA: String
    let insertionJA: String
    let actionJA: String
    let innervationJA: String

    func name(language: AppLanguage) -> String {
        language == .japanese ? nameJA : name
    }
    func origin(language: AppLanguage) -> String {
        language == .japanese ? originJA : origin
    }
    func insertion(language: AppLanguage) -> String {
        language == .japanese ? insertionJA : insertion
    }
    func action(language: AppLanguage) -> String {
        language == .japanese ? actionJA : action
    }
    func innervation(language: AppLanguage) -> String {
        language == .japanese ? innervationJA : innervation
    }
}

/// Bundled dataset (muscles.json). ID-based lookup everywhere, so a tap
/// can never open the wrong muscle (a standing complaint in the
/// original app's reviews).
enum MuscleData {
    static let all: [Muscle] = load()

    private static func load() -> [Muscle] {
        guard let url = Bundle.main.url(forResource: "muscles", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let muscles = try? JSONDecoder().decode([Muscle].self, from: data) else {
            return []
        }
        return muscles
    }

    static func muscles(in region: Region) -> [Muscle] {
        all.filter { $0.region == region }
    }

    static func muscle(id: String) -> Muscle? {
        all.first { $0.id == id }
    }

    /// Search matches English and Japanese names regardless of the
    /// display language, so switching notation never hides a muscle.
    static func search(_ query: String) -> [Muscle] {
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        let q = trimmed.lowercased()
        guard !q.isEmpty else { return [] }
        return all.filter {
            $0.name.lowercased().contains(q) || $0.nameJA.contains(trimmed)
        }
    }
}
