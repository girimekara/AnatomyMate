import Foundation

/// Favorites and learned checkmarks, persisted on every tap so a crash
/// or relaunch never loses study progress (the original app's crash
/// complaints made this a design requirement, not a nicety).
@MainActor
final class MuscleStore: ObservableObject {
    @Published private(set) var favoriteIDs: Set<String>
    @Published private(set) var learnedIDs: Set<String>

    private let favoritesKey = "anatomymate.favoriteIDs"
    private let learnedKey = "anatomymate.learnedIDs"

    init() {
        let defaults = UserDefaults.standard
        favoriteIDs = Set(defaults.stringArray(forKey: favoritesKey) ?? [])
        learnedIDs = Set(defaults.stringArray(forKey: learnedKey) ?? [])
    }

    func isFavorite(_ muscle: Muscle) -> Bool { favoriteIDs.contains(muscle.id) }
    func isLearned(_ muscle: Muscle) -> Bool { learnedIDs.contains(muscle.id) }

    func toggleFavorite(_ muscle: Muscle) {
        if favoriteIDs.contains(muscle.id) {
            favoriteIDs.remove(muscle.id)
        } else {
            favoriteIDs.insert(muscle.id)
        }
        UserDefaults.standard.set(Array(favoriteIDs), forKey: favoritesKey)
    }

    func toggleLearned(_ muscle: Muscle) {
        if learnedIDs.contains(muscle.id) {
            learnedIDs.remove(muscle.id)
        } else {
            learnedIDs.insert(muscle.id)
        }
        UserDefaults.standard.set(Array(learnedIDs), forKey: learnedKey)
    }

    var favoriteMuscles: [Muscle] {
        MuscleData.all.filter { favoriteIDs.contains($0.id) }
    }

    var learnedMuscles: [Muscle] {
        MuscleData.all.filter { learnedIDs.contains($0.id) }
    }

    func learnedCount(in region: Region) -> Int {
        MuscleData.muscles(in: region).filter { learnedIDs.contains($0.id) }.count
    }
}
