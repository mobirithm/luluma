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
            ZStack { Color.clear.ignoresSafeArea() }
                .overlay(content)
        }
        .sheet(isPresented: $showCreate) {
            CreateStorySheet(isPresented: $showCreate)
                .environmentObject(state)
        }
    }

    private var content: some View {
        VStack(spacing: DS.Spacing.m) {
            HeaderRow(
                iconSystemName: "books.vertical.fill",
                iconColor: AppColors.skyBlue,
                title: "Your bedtime library",
                trailing: AnyView(Button { showCreate = true } label: { Image(systemName: "plus.circle.fill").font(.title3) }.buttonStyle(.plain))
            )
            .padding(.horizontal, DS.Spacing.l)

            SearchField(text: $query)
                .accessibilityLabel("Search stories by title or topic")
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

    private let ageOptions: [String] = ["2-4", "3-5", "4-6", "5-7", "6-8", "7-9"]
    @State private var expandDetails: Bool = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Main") {
                    TextField("Topic (e.g., sleepy dragon, moon forest)", text: $topic)
                    Picker("Target age", selection: $targetAge) { ForEach(ageOptions, id: \.self) { Text($0).tag($0) } }
                    Picker("Length", selection: $length) { ForEach(StoryOptions.Length.allCases) { Text($0.rawValue.capitalized).tag($0) } }
                    HStack { Text("Icon"); Spacer(); Image(systemName: iconName).foregroundStyle(Color.secondary) }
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
                } label: { Text("Details") }
            }
            .navigationTitle("Create Story")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { isPresented = false } }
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
                        let provisionalTitle = topic.isBlank ? "New Story" : topic
                        state.addStory(title: provisionalTitle,
                                       subtitle: "",
                                       iconName: iconName,
                                       startColor: startColor,
                                       endColor: endColor,
                                       options: options)
                        isPresented = false
                    }
                    .disabled(topic.isBlank)
                }
            }
        }
        .presentationDetents([.large])
    }

    private func iconNamePicker() {
        let icons = ["book.fill", "moon.stars.fill", "sparkles", "flame.fill", "cloud.moon.fill", "leaf.fill", "tortoise.fill", "bird.fill"]
        if let idx = icons.firstIndex(of: iconName) {
            iconName = icons[(idx + 1) % icons.count]
        } else { iconName = icons.first ?? "book.fill" }
    }

    private func label(for level: StoryOptions.ReadingLevel) -> String {
        switch level {
        case .veryEasy: return "Very Easy"
        case .easy: return "Easy"
        case .standard: return "Standard"
        }
    }
}

#Preview { LibraryView().environmentObject(AppState()) } 
