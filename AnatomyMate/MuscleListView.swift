import SwiftUI

/// Muscles of one region, with the region illustration on top.
/// Locked regions still list every muscle name; tapping one opens
/// the paywall instead of a dead end.
struct MuscleListView: View {
    let region: Region

    @EnvironmentObject private var store: StoreManager
    @EnvironmentObject private var muscleStore: MuscleStore
    @EnvironmentObject private var languageSettings: LanguageSettings
    @State private var showPaywall = false

    private var locked: Bool {
        !UnlockLimits.canAccess(region: region, isPro: store.isPro)
    }

    var body: some View {
        List {
            Section {
                RegionIllustrationView(region: region, height: 240)
                    .listRowSeparator(.hidden)
            }
            Section {
                ForEach(MuscleData.muscles(in: region)) { muscle in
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
        }
        .navigationTitle(region.title(language: languageSettings.language))
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }
}
