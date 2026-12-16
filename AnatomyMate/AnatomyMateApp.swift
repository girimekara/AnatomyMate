import SwiftUI

@main
struct AnatomyMateApp: App {
    @StateObject private var store = StoreManager()
    @StateObject private var muscleStore = MuscleStore()
    @StateObject private var speech = SpeechService()
    @StateObject private var languageSettings = LanguageSettings()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environmentObject(muscleStore)
                .environmentObject(speech)
                .environmentObject(languageSettings)
        }
    }
}
