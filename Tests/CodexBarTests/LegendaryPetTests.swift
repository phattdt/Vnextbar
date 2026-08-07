import Foundation
import Testing
@testable import CodexBar

@MainActor
struct LegendaryPetTests {
    @Test
    func catalogContainsFourIllustratedCompanions() {
        #expect(LegendaryPet.allCases.count == 4)
        #expect(Set(LegendaryPet.allCases.map(\.rawValue)).count == 4)
        #expect(Set(LegendaryPet.allCases.map(\.displayName)).count == 4)
    }

    @Test
    func selectionAndExperiencePersistIndependentlyForEveryPet() throws {
        let suite = "LegendaryPetTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = LegendaryPetStore(userDefaults: defaults)
        #expect(store.selectedPet == .naruto)

        store.select(.gokuBlack)
        store.trainSelectedPet(experience: 130)
        store.select(.piccolo)
        store.trainSelectedPet(experience: 40)

        let restored = LegendaryPetStore(userDefaults: defaults)
        #expect(restored.selectedPet == .piccolo)
        #expect(restored.experience(for: .gokuBlack) == 130)
        #expect(restored.level(for: .gokuBlack) == 2)
        #expect(restored.experience(for: .piccolo) == 40)
        #expect(restored.level(for: .piccolo) == 1)
    }

    @Test
    func growthCapsAtLevelOneHundred() throws {
        let suite = "LegendaryPetLevelTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = LegendaryPetStore(userDefaults: defaults)
        store.trainSelectedPet(experience: 1_000_000)

        #expect(store.level(for: .naruto) == 100)
        #expect(store.levelProgress(for: .naruto) == 1)
    }

    @Test
    func artworkEvolvesAtLevelsFourAndTen() throws {
        let suite = "LegendaryPetEvolutionTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = LegendaryPetStore(userDefaults: defaults)
        #expect(store.evolutionStage(for: .naruto) == .spirit)
        store.trainSelectedPet(experience: 300)
        #expect(store.evolutionStage(for: .naruto) == .champion)
        store.trainSelectedPet(experience: 600)
        #expect(store.evolutionStage(for: .naruto) == .legendary)
    }
}
