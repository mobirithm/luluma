import Foundation
import SwiftUI

struct GeneratedStory: Identifiable {
    let id = UUID()
    let title: String
    let text: String
}

final class AIStoryService {
    func generateStory(from seed: Story) async throws -> GeneratedStory {
        // Simulate latency (longer to showcase animation)
        try await Task.sleep(nanoseconds: 2_400_000_000)

        let title = seed.title
        // Compose a single gentle bedtime story text aimed at 3–8 (generated on device or remotely)
        let paragraphs: [String] = [
            "It was a calm night. The sky was sleepy and full of tiny twinkling lights. Our friend peeked outside and whispered, ‘Hello, night!’",
            "A kind friend appeared with a warm smile. ‘Come along,’ they said softly. ‘Let’s follow the glowing fireflies and hum a quiet song.’",
            "They tiptoed past fluffy clouds and swishy trees. The moon winked, and the stars danced slowly, like sparkles in a sleepy pond.",
            "Soon, eyelids felt heavy and cozy. ‘Time to rest,’ the friend whispered. ‘You are safe. You are loved. Sweet dreams.’"
        ]
        let text = paragraphs.joined(separator: "\n\n")

        return GeneratedStory(title: title, text: text)
    }
} 