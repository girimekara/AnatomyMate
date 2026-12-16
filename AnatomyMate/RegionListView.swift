import SwiftUI

/// Muscles tab root: study progress, the six regions with their
/// illustrations, and global search across all 72 muscles (locked
/// muscles show their name and open the paywall, so search never
/// dead-ends). Search matches English and Japanese names whichever
/// display language is selected.
struct RegionListView: View {
    @EnvironmentObject private var store: StoreManager
    @EnvironmentObject private var muscleStore: MuscleStore
    @EnvironmentObject private var languageSettings: LanguageSettings
    @State private var searchText = ""
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            List {
                if searchText.trimmingCharacters(in: .whitespaces).isEmpty {
                    progressSection
                    regionsSection
                } else {
                    searchSection
                }
            }
            .navigationTitle("Muscles")
            .searchable(text: $searchText, prompt: "Search muscles")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    private var progressSection: some View {
        Section("Study progress") {
            VStack(alignment: .leading, spacing: 6) {
                Text("\(muscleStore.learnedIDs.count) of \(MuscleData.all.count) learned")
                    .font(.subheadline)
                ProgressView(value: Double(muscleStore.learnedIDs.count),
                             total: Double(max(MuscleData.all.count, 1)))
            }
            .padding(.vertical, 4)
        }
    }

    private var regionsSection: some View {
        Section("Regions") {
            ForEach(Region.allCases) { region in
                NavigationLink {
                    MuscleListView(region: region)
                } label: {
                    regionRow(region)
                }
            }
        }
    }

    private func regionRow(_ region: Region) -> some View {
        let muscles = MuscleData.muscles(in: region)
        let learned = muscleStore.learnedCount(in: region)
        let locked = !UnlockLimits.canAccess(region: region, isPro: store.isPro)
        return HStack(spacing: 12) {
            RegionThumbnailView(region: region)
            VStack(alignment: .leading, spacing: 2) {
                Text(region.title(language: languageSettings.language))
                    .font(.body)
                Text("\(muscles.count) muscles")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text("\(learned)/\(muscles.count)")
                .font(.caption)
                .foregroundStyle(.secondary)
                .monospacedDigit()
            if locked {
                Image(systemName: "lock.fill")
                    .foregroundStyle(.secondary)
                    .font(.caption)
            }
        }
    }

    private var searchSection: some View {
        let results = MuscleData.search(searchText)
        return Section {
            if results.isEmpty {
                ContentUnavailableView(
                    "No muscles found",
                    systemImage: "magnifyingglass",
                    description: Text("Try a different spelling, in English or Japanese.")
                )
            } else {
                ForEach(results) { muscle in
                    muscleLink(muscle)
                }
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
