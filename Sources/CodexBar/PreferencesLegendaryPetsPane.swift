import AppKit
import SwiftUI

private struct LegendaryPetVisual {
    let symbolName: String
    let primary: Color
    let secondary: Color
}

extension LegendaryPet {
    fileprivate var visual: LegendaryPetVisual {
        switch self {
        case .naruto:
            LegendaryPetVisual(symbolName: "hurricane", primary: .orange, secondary: .cyan)
        case .piccolo:
            LegendaryPetVisual(symbolName: "leaf.fill", primary: .green, secondary: .purple)
        case .majinBuu:
            LegendaryPetVisual(symbolName: "sparkles", primary: .pink, secondary: .purple)
        case .gokuBlack:
            LegendaryPetVisual(symbolName: "bolt.fill", primary: .pink, secondary: .black)
        }
    }
}

@MainActor
private enum LegendaryPetAssetLoader {
    private static var cache: [String: NSImage] = [:]

    static func image(for pet: LegendaryPet, stage: PetEvolutionStage) -> NSImage? {
        let name = "\(pet.assetBaseName)-stage-\(stage.rawValue)"
        if let cached = self.cache[name] {
            return cached
        }
        let url = Bundle.module.url(forResource: name, withExtension: "png", subdirectory: "Pets")
            ?? Bundle.module.url(forResource: name, withExtension: "png")
        guard let url, let image = NSImage(contentsOf: url) else { return nil }
        self.cache[name] = image
        return image
    }
}

@MainActor
struct LegendaryPetAvatar: View {
    let pet: LegendaryPet
    let size: CGFloat
    let stage: PetEvolutionStage

    init(pet: LegendaryPet, size: CGFloat, stage: PetEvolutionStage = .spirit) {
        self.pet = pet
        self.size = size
        self.stage = stage
    }

    var body: some View {
        let visual = self.pet.visual
        ZStack {
            Circle()
                .fill(LinearGradient(
                    colors: [visual.primary.opacity(0.9), visual.secondary.opacity(0.72)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing))
            Circle()
                .strokeBorder(.white.opacity(0.42), lineWidth: max(1, self.size * 0.025))
            if let image = LegendaryPetAssetLoader.image(for: self.pet, stage: self.stage) {
                Image(nsImage: image)
                    .resizable()
                    .scaledToFit()
                    .padding(self.size * 0.02)
            } else {
                Image(systemName: visual.symbolName)
                    .font(.system(size: self.size * 0.42, weight: .semibold))
                    .foregroundStyle(.white)
            }
        }
        .frame(width: self.size, height: self.size)
        .shadow(color: visual.primary.opacity(0.3), radius: self.size * 0.12, y: self.size * 0.06)
        .accessibilityLabel(self.pet.displayName)
    }
}

@MainActor
struct LegendaryPetsPane: View {
    @ObservedObject var store: LegendaryPetStore
    private let columns = Array(repeating: GridItem(.flexible(minimum: 110), spacing: 12), count: 4)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                self.hero

                VStack(alignment: .leading, spacing: 5) {
                    Text(L("pet_choose_title"))
                        .font(.title2.weight(.semibold))
                    Text(L("pet_choose_subtitle"))
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                LazyVGrid(columns: self.columns, alignment: .leading, spacing: 12) {
                    ForEach(LegendaryPet.allCases) { pet in
                        self.petCard(pet)
                    }
                }

            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollContentBackground(.hidden)
        .background(FocusResigningBackground())
    }

    private var hero: some View {
        let pet = self.store.selectedPet
        let level = self.store.level(for: pet)
        let stage = self.store.evolutionStage(for: pet)
        return HStack(spacing: 22) {
            LegendaryPetAvatar(pet: pet, size: 156, stage: stage)

            VStack(alignment: .leading, spacing: 8) {
                Text(L("pet_habitat_eyebrow"))
                    .font(.caption.weight(.bold))
                    .foregroundStyle(pet.visual.primary)
                    .textCase(.uppercase)
                Text(pet.displayName)
                    .font(.largeTitle.weight(.bold))
                Text(L(pet.elementLocalizationKey))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Label(stage.title, systemImage: "arrow.up.forward.circle.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(pet.visual.primary)

                HStack {
                    Text(String(format: L("pet_level_format"), level))
                        .font(.caption.weight(.semibold))
                    ProgressView(value: self.store.levelProgress(for: pet))
                        .progressViewStyle(.linear)
                    Text(self.progressLabel(for: pet))
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }

                Button {
                    self.store.trainSelectedPet()
                } label: {
                    Label(L("pet_train_action_100"), systemImage: "heart.fill")
                }
                .buttonStyle(.borderedProminent)
                .tint(pet.visual.primary)
                .disabled(level >= LegendaryPetStore.maximumLevel)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(22)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(LinearGradient(
                    colors: [pet.visual.primary.opacity(0.16), pet.visual.secondary.opacity(0.06)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(pet.visual.primary.opacity(0.26))
        }
    }

    private func petCard(_ pet: LegendaryPet) -> some View {
        let isSelected = self.store.selectedPet == pet
        let stage = self.store.evolutionStage(for: pet)
        return Button {
            self.store.select(pet)
        } label: {
            VStack(spacing: 9) {
                ZStack(alignment: .topTrailing) {
                    LegendaryPetAvatar(pet: pet, size: 78, stage: stage)
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .symbolRenderingMode(.palette)
                            .foregroundStyle(.white, pet.visual.primary)
                            .background(Circle().fill(.white))
                            .offset(x: 5, y: -5)
                    }
                }
                Text(pet.displayName)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                Text(L(pet.elementLocalizationKey))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Text(String(format: L("pet_level_short_format"), self.store.level(for: pet)))
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(isSelected ? pet.visual.primary : Color.secondary.opacity(0.7))
                Text(stage.title)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(isSelected ? pet.visual.primary : .secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isSelected ? pet.visual.primary.opacity(0.12) : Color(nsColor: .controlBackgroundColor))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(isSelected ? pet.visual.primary.opacity(0.72) : Color.secondary.opacity(0.14))
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(String(format: L("pet_select_accessibility"), pet.displayName))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func progressLabel(for pet: LegendaryPet) -> String {
        let level = self.store.level(for: pet)
        guard level < LegendaryPetStore.maximumLevel else { return L("pet_max_level") }
        let current = self.store.experience(for: pet) % LegendaryPetStore.experiencePerLevel
        return "\(current)/\(LegendaryPetStore.experiencePerLevel) XP"
    }
}

@MainActor
struct LegendaryPetMenuBadge: View {
    @ObservedObject var store: LegendaryPetStore

    var body: some View {
        let pet = self.store.selectedPet
        let stage = self.store.evolutionStage(for: pet)
        HStack(spacing: 4) {
            LegendaryPetAvatar(pet: pet, size: 18, stage: stage)
            Text("\(pet.displayName) · Lv. \(self.store.level(for: pet))")
                .lineLimit(1)
        }
        .font(.caption2.weight(.semibold))
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .background(Capsule().fill(pet.visual.primary.opacity(0.12)))
        .overlay(Capsule().strokeBorder(pet.visual.primary.opacity(0.24)))
        .accessibilityLabel(String(format: L("pet_menu_accessibility"), pet.displayName, self.store.level(for: pet)))
    }
}

@MainActor
struct PetHabitatMenuCard: View {
    @ObservedObject var store: LegendaryPetStore
    let width: CGFloat

    var body: some View {
        let pet = self.store.selectedPet
        let level = self.store.level(for: pet)
        let stage = self.store.evolutionStage(for: pet)
        HStack(spacing: 14) {
            LegendaryPetAvatar(pet: pet, size: 116, stage: stage)

            VStack(alignment: .leading, spacing: 7) {
                Text(L("pet_habitat_eyebrow"))
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(pet.visual.primary)
                    .textCase(.uppercase)
                Text(pet.displayName)
                    .font(.headline.weight(.bold))
                    .lineLimit(1)
                HStack(spacing: 5) {
                    Text(String(format: L("pet_level_short_format"), level))
                    Text("·")
                    Text(stage.title)
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

                ProgressView(value: self.store.levelProgress(for: pet))
                    .progressViewStyle(.linear)
                    .tint(pet.visual.primary)

                Button {
                    self.store.trainSelectedPet()
                } label: {
                    Label(L("pet_train_action_100"), systemImage: "heart.fill")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .tint(pet.visual.primary)
                .disabled(level >= LegendaryPetStore.maximumLevel)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(width: self.width, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(LinearGradient(
                    colors: [pet.visual.primary.opacity(0.18), pet.visual.secondary.opacity(0.06)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(pet.visual.primary.opacity(0.22))
        }
        .padding(.horizontal, 5)
        .padding(.vertical, 3)
    }
}
