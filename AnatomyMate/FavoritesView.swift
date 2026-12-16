import SwiftUI

/// Favorites tab: study progress, the favorite (exam target) list,
/// and learned muscles. Favorites mirror how students used the
/// original app — a target list from their professor.
struct FavoritesView: View {
    @EnvironmentObject private var store: StoreManager
    @EnvironmentObject private var muscleStore: MuscleStore
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            List {
                Section("Study progress") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("\(muscleStore.learnedIDs.count) of \(MuscleData.all.count) learned")
                            .font(.subheadline)
                        ProgressView(value: Double(muscleStore.learnedIDs.count),
                                     total: Double(max(MuscleData.all.count, 1)))
                    }
                    .padding(.vertical, 4)
                }

                Section("Favorites") {
                    if muscleStore.favoriteMuscles.isEmpty {
                        ContentUnavailableView(
                            "No favorites yet",
                            systemImage: "star",
                            description: Text("Tap the star on any muscle to build your study list.")
                        )
                    } else {
                        ForEach(muscleStore.favoriteMuscles) { muscle in
                            muscleLink(muscle)
                        }
                        .onDelete { offsets in
                            let snapshot = muscleStore.favoriteMuscles
                            for index in offsets where snapshot.indices.contains(index) {
                                muscleStore.toggleFavorite(snapshot[index])
                            }
                        }
                    }
                }

                if !muscleStore.learnedMuscles.isEmpty {
                    Section("Learned") {
                        ForEach(muscleStore.learnedMuscles) { muscle in
                            muscleLink(muscle)
                        }
                    }
                }
            }
            .navigationTitle("Favorites")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    @ViewBuilder
    private func muscleLink(_ muscle: Muscle) -> some View {
        let locked = !UnlockLimits.canAccess(region: muscle.region, isPro: store.isPro)
        if locked {
            Button {
                showPaywall = true
            } label: {
                MuscleRow(muscle: muscle,
                          isFavorite: muscleStore.isFavorite(muscle),
                          isLearned: muscleStore.isLearned(muscle),
                          isLocked: true)
            }
            .buttonStyle(.plain)
        } else {
            NavigationLink {
                MuscleDetailView(muscle: muscle)
            } label: {
                MuscleRow(muscle: muscle,
                          isFavorite: muscleStore.isFavorite(muscle),
                          isLearned: muscleStore.isLearned(muscle),
                          isLocked: false)
            }
        }
    }
}
