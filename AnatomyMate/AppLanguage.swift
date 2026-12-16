import Foundation

/// In-app display language. The original app sold English and
/// Japanese as separate apps (a JP reviewer's complaint); AnatomyMate
/// ships both in one app and lets the user switch notation in-app —
/// interface strings and muscle data follow the selection, while
/// search always matches both languages.
enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case japanese = "ja"

    var id: String { rawValue }

    var locale: Locale { Locale(identifier: rawValue) }

    /// Voice for pronunciation (AVSpeechSynthesizer language code).
    var speechLanguage: String {
        self == .japanese ? "ja-JP" : "en-US"
    }

    /// Name shown in the picker, always in its own language so it is
    /// findable whichever language is currently active.
    var displayName: String {
        self == .japanese ? "日本語" : "English"
    }

    /// First-launch default: Japanese devices start in Japanese,
    /// everything else in English (the main market).
    static var deviceDefault: AppLanguage {
        Locale.current.language.languageCode?.identifier == "ja"
            ? .japanese : .english
    }

    static let defaultsKey = "anatomymate.language"

    /// Persisted selection, for code that runs outside the view tree
    /// (e.g. StoreManager messages).
    static var stored: AppLanguage {
        if let raw = UserDefaults.standard.string(forKey: defaultsKey),
           let language = AppLanguage(rawValue: raw) {
            return language
        }
        return deviceDefault
    }

    /// Localize a code-side string in this language. View literals
    /// (Text/Label/Section) follow the environment locale instead;
    /// String(localized:) does not, so it needs the locale passed.
    func string(_ key: String.LocalizationValue) -> String {
        String(localized: key, locale: locale)
    }
}

/// Observable holder for the selected language. Changing it re-renders
/// the whole interface live (ContentView applies the locale and a new
/// view identity) and persists across launches.
@MainActor
final class LanguageSettings: ObservableObject {
    @Published var language: AppLanguage {
        didSet {
            UserDefaults.standard.set(language.rawValue,
                                      forKey: AppLanguage.defaultsKey)
        }
    }

    init() {
        language = AppLanguage.stored
    }
}
