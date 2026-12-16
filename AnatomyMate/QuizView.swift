import SwiftUI

enum QuizCategory: String, CaseIterable, Identifiable {
    case action
    case origin
    case insertion
    case name

    var id: String { rawValue }

    func title(language: AppLanguage) -> String {
        switch self {
        case .action: return language.string("Action")
        case .origin: return language.string("Origin")
        case .insertion: return language.string("Insertion")
        case .name: return language.string("Muscle name")
        }
    }

    func optionText(for muscle: Muscle, language: AppLanguage) -> String {
        switch self {
        case .action: return muscle.action(language: language)
        case .origin: return muscle.origin(language: language)
        case .insertion: return muscle.insertion(language: language)
        case .name: return muscle.name(language: language)
        }
    }

    func prompt(for muscle: Muscle, language: AppLanguage) -> String {
        switch self {
        case .action:
            return language.string("Which action does \(muscle.name(language: language)) perform?")
        case .origin:
            return language.string("Where does \(muscle.name(language: language)) originate?")
        case .insertion:
            return language.string("Where does \(muscle.name(language: language)) insert?")
        case .name:
            return language.string("Which muscle performs this action?")
                + "\n" + muscle.action(language: language)
        }
    }
}

struct QuizQuestion: Identifiable {
    let id = UUID()
    let muscle: Muscle
    let category: QuizCategory
    let prompt: String
    let options: [String]
    let correctIndex: Int
}

/// Pure question generation — no store access, so no isolation issues.
/// Distractors prefer the same region, and option texts are always
/// distinct so exactly one answer is correct.
enum QuizEngine {
    static func makeQuestions(pool: [Muscle],
                              categories: [QuizCategory],
                              count: Int,
                              language: AppLanguage) -> [QuizQuestion] {
        guard !pool.isEmpty, !categories.isEmpty else { return [] }
        let chosen = Array(pool.shuffled().prefix(count))
        return chosen.compactMap { muscle in
            guard let category = categories.randomElement() else { return nil }
            let correct = category.optionText(for: muscle, language: language)
            let sameRegion = pool.filter { $0.region == muscle.region && $0.id != muscle.id }
            let others = pool.filter { $0.region != muscle.region }
            var distractors: [String] = []
            for candidate in sameRegion.shuffled() + others.shuffled() {
                // For "which muscle" questions, a distractor sharing the
                // exact action text would also be a correct answer.
                if category == .name && candidate.action(language: language) == muscle.action(language: language) {
                    continue
                }
                let text = category.optionText(for: candidate, language: language)
                if text != correct && !distractors.contains(text) {
                    distractors.append(text)
                }
                if distractors.count == 3 { break }
            }
            guard distractors.count == 3 else { return nil }
            var options = distractors + [correct]
            options.shuffle()
            guard let correctIndex = options.firstIndex(of: correct) else { return nil }
            return QuizQuestion(muscle: muscle,
                                category: category,
                                prompt: category.prompt(for: muscle, language: language),
                                options: options,
                                correctIndex: correctIndex)
        }
    }
}

/// Quiz tab. Free: free regions, one category. Pro: all regions and
/// categories combined — the combination reviewers asked the original
/// app for. Options are full-width rows, always fully visible (the
/// original cut them off on iPhone).
struct QuizView: View {
    @EnvironmentObject private var store: StoreManager
    @EnvironmentObject private var muscleStore: MuscleStore
    @EnvironmentObject private var languageSettings: LanguageSettings

    private enum Phase { case setup, playing, finished }

    @State private var phase: Phase = .setup
    @State private var scopeAll = false
    @State private var selectedCategories: Set<QuizCategory> = [.action]
    @State private var questions: [QuizQuestion] = []
    @State private var currentIndex = 0
    @State private var selectedOption: Int?
    @State private var score = 0
    @State private var missed: [Muscle] = []
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            Group {
                switch phase {
                case .setup:
                    setupView
                case .playing:
                    playingView
                case .finished:
                    finishedView
                }
            }
            .navigationTitle("Quiz")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    // MARK: - Setup

    private var setupView: some View {
        List {
            Section("Scope") {
                Picker("Scope", selection: $scopeAll) {
                    Text("Free regions").tag(false)
                    Text("All regions").tag(true)
                }
                .pickerStyle(.segmented)
                if scopeAll && !store.isPro {
                    Label("All regions is a Pro feature.", systemImage: "lock.fill")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            Section {
                ForEach(QuizCategory.allCases) { category in
                    Button {
                        toggleCategory(category)
                    } label: {
                        HStack {
                            Text(category.title(language: languageSettings.language))
                                .foregroundStyle(Color.primary)
                            Spacer()
                            if selectedCategories.contains(category) {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(Color.accentColor)
                            }
                        }
                    }
                }
            } header: {
                Text("Categories")
            } footer: {
                Text("Free plan: one category at a time. Pro combines categories into one quiz.")
            }
            Section {
                Button {
                    startQuiz()
                } label: {
                    Text("Start Quiz")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .disabled(selectedCategories.isEmpty)
            }
        }
    }

    private func toggleCategory(_ category: QuizCategory) {
        if selectedCategories.contains(category) {
            if selectedCategories.count > 1 {
                selectedCategories.remove(category)
            }
        } else {
            selectedCategories.insert(category)
        }
    }

    private func startQuiz() {
        let needsPro = scopeAll || selectedCategories.count > 1
        if needsPro && !UnlockLimits.canUseMixedQuiz(isPro: store.isPro) {
            showPaywall = true
            return
        }
        let pool = scopeAll
            ? MuscleData.all
            : MuscleData.all.filter { $0.region.isFree }
        questions = QuizEngine.makeQuestions(
            pool: pool,
            categories: Array(selectedCategories),
            count: 10,
            language: languageSettings.language
        )
        currentIndex = 0
        selectedOption = nil
        score = 0
        missed = []
        phase = questions.isEmpty ? .setup : .playing
    }

    // MARK: - Playing

    private var playingView: some View {
        let question = questions[currentIndex]
        return ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Question \(currentIndex + 1) of \(questions.count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(question.category.title(language: languageSettings.language))
                    .font(.caption.bold())
                    .foregroundStyle(Color.accentColor)
                Text(question.prompt)
                    .font(.title3.bold())
                ForEach(Array(question.options.enumerated()), id: \.offset) { index, option in
                    optionButton(question: question, index: index, option: option)
                }
                if selectedOption != nil {
                    Button {
                        advance()
                    } label: {
                        Text(currentIndex + 1 < questions.count
                             ? languageSettings.language.string("Next")
                             : languageSettings.language.string("See Results"))
                            .font(.headline)
                            .frame(maxWidth: .infinity, minHeight: 48)
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding()
        }
    }

    private func optionButton(question: QuizQuestion, index: Int, option: String) -> some View {
        let answered = selectedOption != nil
        let isCorrect = index == question.correctIndex
        let isSelected = index == selectedOption
        let background: Color = !answered
            ? Color.secondary.opacity(0.10)
            : (isCorrect
               ? Color.green.opacity(0.25)
               : (isSelected ? Color.red.opacity(0.25) : Color.secondary.opacity(0.10)))
        return Button {
            answer(question: question, index: index)
        } label: {
            HStack(alignment: .top, spacing: 10) {
                Text(option)
                    .font(.body)
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(Color.primary)
                Spacer()
                if answered && isCorrect {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.green)
                } else if answered && isSelected {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.red)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .padding(.horizontal, 12)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .disabled(answered)
    }

    private func answer(question: QuizQuestion, index: Int) {
        guard selectedOption == nil else { return }
        selectedOption = index
        if index == question.correctIndex {
            score += 1
        } else {
            missed.append(question.muscle)
        }
    }

    private func advance() {
        if currentIndex + 1 < questions.count {
            currentIndex += 1
            selectedOption = nil
        } else {
            phase = .finished
        }
    }

    // MARK: - Finished

    private var finishedView: some View {
        List {
            Section {
                VStack(spacing: 6) {
                    Text("Score: \(score) / \(questions.count)")
                        .font(.title2.bold())
                    Text(score == questions.count
                         ? languageSettings.language.string("Perfect score. Well done!")
                         : languageSettings.language.string("Review the muscles below, then try again."))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .listRowSeparator(.hidden)
            }
            if !missed.isEmpty {
                Section("Review these muscles") {
                    ForEach(missed) { muscle in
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
            Section {
                Button {
                    phase = .setup
                } label: {
                    Text("Play Again")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }
}
