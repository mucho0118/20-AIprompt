import Foundation

@MainActor
final class ExperienceStore: ObservableObject {
    @Published private(set) var selections: [Int: ExperienceLevel] = [:]

    private let storageKey = "keiken-tracker.selections.v1"

    init() {
        load()
    }

    var totalScore: Int {
        Prefecture.all.reduce(0) { partial, prefecture in
            partial + level(for: prefecture).points
        }
    }

    var visitedCount: Int {
        Prefecture.all.filter { level(for: $0) != .untouched }.count
    }

    func level(for prefecture: Prefecture) -> ExperienceLevel {
        selections[prefecture.id] ?? .untouched
    }

    func count(for level: ExperienceLevel) -> Int {
        Prefecture.all.filter { self.level(for: $0) == level }.count
    }

    func score(for region: String) -> Int {
        Prefecture.all
            .filter { $0.region == region }
            .reduce(0) { $0 + level(for: $1).points }
    }

    func set(_ level: ExperienceLevel, for prefecture: Prefecture) {
        selections[prefecture.id] = level
        save()
    }

    func cycle(_ prefecture: Prefecture) {
        let nextRawValue = (level(for: prefecture).rawValue + 1) % ExperienceLevel.allCases.count
        selections[prefecture.id] = ExperienceLevel(rawValue: nextRawValue) ?? .untouched
        save()
    }

    func reset() {
        selections.removeAll()
        save()
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            selections = [:]
            return
        }

        do {
            selections = try JSONDecoder().decode([Int: ExperienceLevel].self, from: data)
        } catch {
            selections = [:]
        }
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(selections)
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch {
            assertionFailure("Failed to save experience selections: \(error)")
        }
    }
}
