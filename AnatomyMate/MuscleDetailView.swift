import SwiftUI

/// Muscle detail: region illustration, pronunciation in the selected
/// display language (TTS, always works offline), origin / insertion /
/// action / innervation in that language, favorite and learned toggles.
struct MuscleDetailView: View {
    let muscle: Muscle

    @EnvironmentObject private var muscleStore: MuscleStore
    @EnvironmentObject private var speech: SpeechService
    @EnvironmentObject private var languageSettings: LanguageSettings

    private var language: AppLanguage { languageSettings.language }

    var body: some View {
        List {
            Section {
                VStack(spacing: 8) {
                    RegionIllustrationView(region: muscle.region, height: 260)
                    Text(muscle.name(language: language))
                        .font(.title2.bold())
                        .multilineTextAlignment(.center)
                    Text(muscle.region.title(language: language))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .listRowSeparator(.hidden)
            }

            Section("Pronunciation") {
                pronunciationButton
            }

            Section {
                InfoBlock(label: language.string("Origin"),
                          value: muscle.origin(language: language))
                InfoBlock(label: language.string("Insertion"),
                          value: muscle.insertion(language: language))
                InfoBlock(label: language.string("Action"),
                          value: muscle.action(language: language))
                InfoBlock(label: language.string("Innervation"),
                          value: muscle.innervation(language: language))
            }

            Section {
                favoriteButton
                learnedButton
            }
        }
        .navigationTitle(muscle.name(language: language))
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear {
            speech.stop()
        }
    }

    /// Speaks the muscle name in the selected display language with
    /// the matching voice. Tap again to stop.
    private var pronunciationButton: some View {
        let isSpeaking = speech.speakingID == muscle.id
        return Button {
            speech.speak(muscle.name(language: language),
                         language: language.speechLanguage,
                         id: muscle.id)
        } label: {
            HStack {
                Label(language.string("Listen"),
                      systemImage: isSpeaking ? "stop.fill" : "speaker.wave.2.fill")
                Spacer()
                if isSpeaking {
                    Text("Playing")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var favoriteButton: some View {
        let isFavorite = muscleStore.isFavorite(muscle)
        let title = isFavorite
            ? language.string("Remove from Favorites")
            : language.string("Add to Favorites")
        return Button {
            muscleStore.toggleFavorite(muscle)
        } label: {
            Label(title, systemImage: isFavorite ? "star.fill" : "star")
                .foregroundStyle(isFavorite ? Color.yellow : Color.accentColor)
        }
    }

    private var learnedButton: some View {
        let isLearned = muscleStore.isLearned(muscle)
        let title = isLearned
            ? language.string("Learned")
            : language.string("Mark as Learned")
        return Button {
            muscleStore.toggleLearned(muscle)
        } label: {
            Label(title, systemImage: isLearned ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(isLearned ? Color.green : Color.accentColor)
        }
    }
}
