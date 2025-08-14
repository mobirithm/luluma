import SwiftUI

struct StoryOptions {
    enum Length: String, CaseIterable, Identifiable { case short, medium, long; var id: String { rawValue } }
    enum Tone: String, CaseIterable, Identifiable { case calming, playful, magical, adventurous; var id: String { rawValue } }
    enum ReadingLevel: String, CaseIterable, Identifiable { case veryEasy, easy, standard; var id: String { rawValue } }
    enum Narrator: String, CaseIterable, Identifiable { case soft, warm, whispery, neutral; var id: String { rawValue } }
    enum ImageStyle: String, CaseIterable, Identifiable { case watercolor, pastel, papercut, cartoon; var id: String { rawValue } }
    enum Language: String, CaseIterable, Identifiable { case english = "English", turkish = "Türkçe"; var id: String { rawValue } }

    var topic: String
    var targetAge: String
    var length: Length
    var tone: Tone
    var charactersCSV: String

    var bannedTopicsCSV: String
    var educationalGoals: String
    var readingLevel: ReadingLevel
    var childName: String
    var narrator: Narrator
    var imageStyle: ImageStyle
    var language: Language
}

struct Story: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let gradient: LinearGradient
    let iconName: String
    let options: StoryOptions?
} 