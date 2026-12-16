import SwiftUI

/// Row shown where a Pro feature is locked; tapping opens the paywall.
struct LockedRow: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Label(title, systemImage: "lock.fill")
                Spacer()
                Text("Pro")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
            }
        }
        .buttonStyle(.plain)
    }
}

/// Region illustration in a rounded card. The plates are AI-generated
/// ecorche illustrations on an off-white background (Help notes they
/// are visual aids; the text data is the reference). The card and
/// border keep them looking intentional in dark mode too.
struct RegionIllustrationView: View {
    let region: Region
    var height: CGFloat = 260

    var body: some View {
        Image(region.imageName)
            .resizable()
            .scaledToFill()
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.secondary.opacity(0.25), lineWidth: 1)
            }
            .accessibilityHidden(true)
    }
}

/// Small region thumbnail for list rows.
struct RegionThumbnailView: View {
    let region: Region

    var body: some View {
        Image(region.imageName)
            .resizable()
            .scaledToFill()
            .frame(width: 44, height: 56)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.secondary.opacity(0.25), lineWidth: 1)
            }
            .accessibilityHidden(true)
    }
}

/// One muscle in a list: name in the selected display language,
/// favorite star, learned checkmark, lock for Pro regions.
struct MuscleRow: View {
    let muscle: Muscle
    let isFavorite: Bool
    let isLearned: Bool
    let isLocked: Bool

    @EnvironmentObject private var languageSettings: LanguageSettings

    var body: some View {
        HStack(spacing: 10) {
            Text(muscle.name(language: languageSettings.language))
                .font(.body)
            Spacer()
            if isFavorite {
                Image(systemName: "star.fill")
                    .foregroundStyle(Color.yellow)
                    .font(.caption)
            }
            if isLearned {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(Color.green)
                    .font(.caption)
            }
            if isLocked {
                Image(systemName: "lock.fill")
                    .foregroundStyle(.secondary)
                    .font(.caption)
            }
        }
    }
}

/// Label/value block used in muscle details (origin, insertion, ...).
struct InfoBlock: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption.bold())
                .foregroundStyle(.secondary)
            Text(value)
                .font(.body)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
