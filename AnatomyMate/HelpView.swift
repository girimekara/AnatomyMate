import SwiftUI

struct HelpView: View {
    @EnvironmentObject private var store: StoreManager
    @EnvironmentObject private var languageSettings: LanguageSettings
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Language", selection: $languageSettings.language) {
                        ForEach(AppLanguage.allCases) { language in
                            Text(language.displayName).tag(language)
                        }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("Language")
                } footer: {
                    Text("Choose the language for the interface and muscle data. Search always works in both languages.")
                }
                Section("How to study") {
                    Text("Pick a region, open a muscle, and learn its origin, insertion, action, and innervation. Star the muscles on your exam list, mark each one learned, then test yourself in the Quiz tab.")
                        .font(.subheadline)
                    Text("Search works in English and Japanese, across all 72 muscles.")
                        .font(.subheadline)
                }
                Section("Pronunciation") {
                    Text("Pronunciation uses your device's built-in voice, so it always works — offline, with no audio files to break. It plays even when the silent switch is on. Tap again to stop.")
                        .font(.subheadline)
                }
                Section("About the data") {
                    Text("AnatomyMate covers 72 major muscles students actually learn, with origin, insertion, action, and innervation in English and Japanese. The region illustrations are AI-generated visual aids to help you picture each area; the text data is the reference.")
                        .font(.subheadline)
                    Text("Everything is stored on this device. No account, no server, no ads.")
                        .font(.subheadline)
                }
                Section("Free and Pro") {
                    Text("Free: Shoulder & Arm and Hip & Thigh (28 muscles) with full detail, pronunciation, search, and quizzes on those regions. Pro unlocks all 72 muscles and mixed-category quizzes with one payment — no subscription.")
                        .font(.subheadline)
                    if store.isPro {
                        Label("Pro is unlocked. Thank you!", systemImage: "checkmark.seal.fill")
                            .foregroundStyle(Color.green)
                    } else {
                        Button {
                            showPaywall = true
                        } label: {
                            Text("Unlock Pro")
                        }
                    }
                    Button("Restore Purchase") {
                        Task { await store.restorePurchases() }
                    }
                }
            }
            .navigationTitle("Help")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }
}
