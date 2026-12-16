import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var languageSettings: LanguageSettings
    // Kept outside the language-identity rebuild below so switching
    // language stays on the current tab.
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            RegionListView()
                .tabItem {
                    Label("Muscles", systemImage: "list.bullet")
                }
                .tag(0)
            QuizView()
                .tabItem {
                    Label("Quiz", systemImage: "questionmark.circle")
                }
                .tag(1)
            FavoritesView()
                .tabItem {
                    Label("Favorites", systemImage: "star.fill")
                }
                .tag(2)
            HelpView()
                .tabItem {
                    Label("Help", systemImage: "info.circle")
                }
                .tag(3)
        }
        // In-app language selection: the environment locale drives all
        // view-literal strings, and a fresh identity makes tab labels
        // and navigation titles re-resolve immediately, without an
        // app restart. Muscle data follows the same selection through
        // LanguageSettings.
        .environment(\.locale, languageSettings.language.locale)
        .id(languageSettings.language)
    }
}
