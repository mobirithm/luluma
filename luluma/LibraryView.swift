import SwiftUI

struct LibraryView: View {
    @EnvironmentObject private var state: AppState
    @State private var query: String = ""
    @State private var showCreate: Bool = false

    private var filtered: [Story] {
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else { return state.stories }
        return state.stories.filter { $0.title.localizedCaseInsensitiveContains(query) || $0.subtitle.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.clear.ignoresSafeArea()

                VStack(spacing: DS.Spacing.m) {
                    HStack {
                        Image(systemName: "books.vertical.fill")
                            .foregroundStyle(AppColors.skyBlue)
                        Text("Your bedtime library").sectionTitleStyle()
                        Spacer()
                        Button { showCreate = true } label: {
                            Image(systemName: "plus.circle.fill").font(.title3)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Create story")
                    }
                    .padding(.horizontal, DS.Spacing.l)

                    SearchBar(text: $query).accessibilityLabel("Search stories by title or topic")
                        .padding(.horizontal, DS.Spacing.l)

                    ScrollView {
                        LazyVStack(spacing: DS.Spacing.m) {
                            ForEach(filtered) { story in
                                NavigationLink(destination: ReadStoryView(seedStory: story)) {
                                    StoryRow(story: story)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, DS.Spacing.l)
                            .padding(.vertical, DS.Spacing.xs)
                        }
                    }
                }
                .padding(.top, DS.Spacing.l)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
        }
        .sheet(isPresented: $showCreate) {
            CreateStorySheet(isPresented: $showCreate)
                .environmentObject(state)
        }
    }
}

struct StoryRow: View {
    @EnvironmentObject private var state: AppState
    let story: Story

    var body: some View {
        HStack(spacing: DS.Spacing.m) {
            RoundedRectangle(cornerRadius: DS.Radius.m, style: .continuous)
                .fill(story.gradient)
                .frame(width: 64, height: 64)
                .overlay(Image(systemName: story.iconName).foregroundStyle(AppColors.textOnLight.opacity(0.9)))
                .cardShadow()

            VStack(alignment: .leading, spacing: DS.Spacing.xs) {
                Text(story.title)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.primary)
                Text(story.subtitle)
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.secondary)
            }
            Spacer()
            Button(action: { state.toggleFavorite(story) }) {
                Image(systemName: state.isFavorite(story) ? "heart.fill" : "heart")
                    .foregroundStyle(AppColors.softPink)
            }
            .buttonStyle(.plain)
        }
        .padding(DS.Spacing.m)
        .softCardBackground(cornerRadius: DS.Radius.m)
    }
}

private struct SearchBar: View {
    @Binding var text: String

    var body: some View {
        HStack(spacing: DS.Spacing.s) {
            Image(systemName: "magnifyingglass").foregroundStyle(Color.secondary)
            TextField("Search stories", text: $text)
                .textFieldStyle(.plain)
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundColor(Color.primary)
        }
        .padding(.horizontal, DS.Spacing.m)
        .padding(.vertical, DS.Spacing.s)
        .background(RoundedRectangle(cornerRadius: DS.Radius.m, style: .continuous).fill(Color.primary.opacity(0.06)))
        .overlay(RoundedRectangle(cornerRadius: DS.Radius.m, style: .continuous).strokeBorder(Color.primary.opacity(0.10)))
    }
}

private struct CreateStorySheet: View {
    @EnvironmentObject private var state: AppState
    @Binding var isPresented: Bool

    // Main
    @State private var topic: String = ""
    @State private var iconName: String = "book.fill"

    // Appearance
    @State private var startColor: Color = AppColors.lavender
    @State private var endColor: Color = AppColors.skyBlue

    // Details
    @State private var targetAge: String = "4-6"
    @State private var length: StoryOptions.Length = .medium
    @State private var tone: StoryOptions.Tone = .magical
    @State private var charactersCSV: String = ""
    @State private var bannedTopicsCSV: String = ""
    @State private var educationalGoals: String = ""
    @State private var readingLevel: StoryOptions.ReadingLevel = .easy
    @State private var childName: String = ""
    @State private var narrator: StoryOptions.Narrator = .warm
    @State private var imageStyle: StoryOptions.ImageStyle = .pastel
    @State private var language: StoryOptions.Language = .english

    // Presets
    private let ageOptions: [String] = ["2-4", "3-5", "4-6", "5-7", "6-8", "7-9"]

    // Accordion state
    // @State private var expandMain: Bool = true
    @State private var expandDetails: Bool = false

    var body: some View {
        NavigationStack {
            Form {
                            Section("Main") {
                TextField("Topic (e.g., sleepy dragon, moon forest)", text: $topic)
                Picker("Target age", selection: $targetAge) {
                    ForEach(ageOptions, id: \.self) { Text($0).tag($0) }
                }
                Picker("Length", selection: $length) {
                    ForEach(StoryOptions.Length.allCases) { Text($0.rawValue.capitalized).tag($0) }
                }
                HStack {
                    Text("Icon")
                    Spacer()
                    Image(systemName: iconName).foregroundStyle(Color.secondary)
                }
                .contentShape(Rectangle())
                .onTapGesture { iconNamePicker() }
            }

        
                DisclosureGroup(isExpanded: $expandDetails) {
                                Section("Story Guidance") {
                Picker("Tone", selection: $tone) { ForEach(StoryOptions.Tone.allCases) { Text($0.rawValue.capitalized).tag($0) } }
                Picker("Reading level", selection: $readingLevel) { ForEach(StoryOptions.ReadingLevel.allCases) { Text(label(for: $0)).tag($0) } }
                TextField("Main characters (comma separated)", text: $charactersCSV)
                TextField("Banned topics (comma separated)", text: $bannedTopicsCSV)
                TextField("Educational goals (comma separated)", text: $educationalGoals)
                TextField("Child name (optional)", text: $childName)
            }

                                Section("Narration & Images") {
                Picker("Narrator", selection: $narrator) { ForEach(StoryOptions.Narrator.allCases) { Text($0.rawValue.capitalized).tag($0) } }
                Picker("Image style", selection: $imageStyle) { ForEach(StoryOptions.ImageStyle.allCases) { Text($0.rawValue.capitalized).tag($0) } }
                Picker("Language", selection: $language) { ForEach(StoryOptions.Language.allCases) { Text($0.rawValue).tag($0) } }
            }

            Section("Cover Colors") {
                ColorPicker("Start", selection: $startColor)
                ColorPicker("End", selection: $endColor)
            }
                } label: {
                    Text("Details")
                }
            }
                                                 
            .navigationTitle("Create Story")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let options = StoryOptions(
                            topic: topic,
                            targetAge: targetAge,
                            length: length,
                            tone: tone,
                            charactersCSV: charactersCSV,
                            bannedTopicsCSV: bannedTopicsCSV,
                            educationalGoals: educationalGoals,
                            readingLevel: readingLevel,
                            childName: childName,
                            narrator: narrator,
                            imageStyle: imageStyle,
                            language: language
                        )
                        // Titles will be generated by AI; use topic as a provisional display title
                        let provisionalTitle = topic.isEmpty ? "New Story" : topic
                        state.addStory(title: provisionalTitle,
                                       subtitle: "",
                                       iconName: iconName,
                                       startColor: startColor,
                                       endColor: endColor,
                                       options: options)
                        isPresented = false
                    }
                    .disabled(topic.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .presentationDetents([.large])
    }

    private func iconNamePicker() {
        // Minimal icon toggle for now; replace with a picker if needed
        let icons = ["book.fill", "moon.stars.fill", "sparkles", "flame.fill", "cloud.moon.fill", "leaf.fill", "tortoise.fill", "bird.fill"]
        if let idx = icons.firstIndex(of: iconName) {
            let next = (idx + 1) % icons.count
            iconName = icons[next]
        } else {
            iconName = icons.first ?? "book.fill"
        }
    }

    private func label(for level: StoryOptions.ReadingLevel) -> String {
        switch level {
        case .veryEasy: return "Very Easy"
        case .easy: return "Easy"
        case .standard: return "Standard"
        }
    }
}

#Preview {
    LibraryView().environmentObject(AppState())
} 
