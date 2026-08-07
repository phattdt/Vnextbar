import Combine
import Foundation

enum LegendaryPet: String, CaseIterable, Identifiable, Sendable {
    case naruto
    case piccolo
    case majinBuu = "majin-buu"
    case gokuBlack = "goku-black"

    static let defaultPet = LegendaryPet.naruto

    var id: String {
        self.rawValue
    }

    var displayName: String {
        switch self {
        case .naruto: "Naruto"
        case .piccolo: "Piccolo"
        case .majinBuu: "Majin Buu"
        case .gokuBlack: "Goku Black"
        }
    }

    var elementLocalizationKey: String {
        switch self {
        case .naruto: "pet_element_storm"
        case .piccolo: "pet_element_guardian"
        case .majinBuu: "pet_element_life"
        case .gokuBlack: "pet_element_shadow"
        }
    }

    var assetBaseName: String {
        self.rawValue
    }
}

enum PetEvolutionStage: Int, CaseIterable, Sendable {
    case spirit = 1
    case champion = 2
    case legendary = 3

    var title: String {
        switch self {
        case .spirit: L("pet_stage_spirit")
        case .champion: L("pet_stage_champion")
        case .legendary: L("pet_stage_legendary")
        }
    }
}

@MainActor
final class LegendaryPetStore: ObservableObject {
    static let selectedPetDefaultsKey = "devSpiritSelectedLegendaryPet"
    static let experienceDefaultsKey = "devSpiritLegendaryPetExperience"
    static let lastActivityAwardDefaultsKey = "devSpiritLastPetActivityAward"
    static let experiencePerLevel = 100
    static let maximumLevel = 100
    static let shared = LegendaryPetStore()

    private let userDefaults: UserDefaults
    @Published private(set) var selectedPet: LegendaryPet
    @Published private(set) var experienceByPet: [String: Int]

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.selectedPet = userDefaults.string(forKey: Self.selectedPetDefaultsKey)
            .flatMap(LegendaryPet.init(rawValue:)) ?? .defaultPet
        self.experienceByPet = Self.loadExperience(from: userDefaults)
    }

    func select(_ pet: LegendaryPet) {
        guard self.selectedPet != pet else { return }
        self.selectedPet = pet
        self.userDefaults.set(pet.rawValue, forKey: Self.selectedPetDefaultsKey)
    }

    func experience(for pet: LegendaryPet) -> Int {
        max(0, self.experienceByPet[pet.rawValue] ?? 0)
    }

    func level(for pet: LegendaryPet) -> Int {
        min(Self.maximumLevel, self.experience(for: pet) / Self.experiencePerLevel + 1)
    }

    func levelProgress(for pet: LegendaryPet) -> Double {
        guard self.level(for: pet) < Self.maximumLevel else { return 1 }
        return Double(self.experience(for: pet) % Self.experiencePerLevel) / Double(Self.experiencePerLevel)
    }

    func evolutionStage(for pet: LegendaryPet) -> PetEvolutionStage {
        switch self.level(for: pet) {
        case ..<4: .spirit
        case 4..<10: .champion
        default: .legendary
        }
    }

    func trainSelectedPet(experience amount: Int = 100) {
        guard amount > 0 else { return }
        let maximumExperience = (Self.maximumLevel - 1) * Self.experiencePerLevel
        let nextExperience = min(maximumExperience, self.experience(for: self.selectedPet) + amount)
        self.experienceByPet[self.selectedPet.rawValue] = nextExperience
        self.userDefaults.set(self.experienceByPet, forKey: Self.experienceDefaultsKey)
    }

    @discardableResult
    func awardCodingActivityExperience(
        amount: Int = 10,
        now: Date = Date(),
        minimumInterval: TimeInterval = 30 * 60) -> Bool
    {
        guard amount > 0 else { return false }
        if let lastAward = self.userDefaults.object(forKey: Self.lastActivityAwardDefaultsKey) as? Date,
           now.timeIntervalSince(lastAward) < minimumInterval
        {
            return false
        }
        self.trainSelectedPet(experience: amount)
        self.userDefaults.set(now, forKey: Self.lastActivityAwardDefaultsKey)
        return true
    }

    private static func loadExperience(from userDefaults: UserDefaults) -> [String: Int] {
        guard let stored = userDefaults.dictionary(forKey: experienceDefaultsKey) else { return [:] }
        return stored.reduce(into: [:]) { result, entry in
            guard LegendaryPet(rawValue: entry.key) != nil,
                  let value = entry.value as? NSNumber
            else {
                return
            }
            result[entry.key] = max(0, value.intValue)
        }
    }
}
