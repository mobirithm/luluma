import Foundation

struct AppwriteConfig {
    let endpoint: String
    let projectId: String
    let databaseId: String
    let storiesCollectionId: String
    let functionStoryId: String?

    static func resolve() -> AppwriteConfig? {
        let info = Bundle.main.infoDictionary ?? [:]
        func val(_ key: String) -> String? {
            if let env = ProcessInfo.processInfo.environment[key], !env.isEmpty { return env }
            if let s = info[key] as? String, !s.isEmpty { return s }
            return nil
        }
        guard let endpoint = val("APPWRITE_ENDPOINT"),
              let project = val("APPWRITE_PROJECT_ID"),
              let db = val("APPWRITE_DATABASE_ID"),
              let col = val("APPWRITE_STORIES_COLLECTION_ID") else { return nil }
        let fn = val("APPWRITE_FUNCTION_STORY_ID")
        return AppwriteConfig(endpoint: endpoint, projectId: project, databaseId: db, storiesCollectionId: col, functionStoryId: fn)
    }
} 