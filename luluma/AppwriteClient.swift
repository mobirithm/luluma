import Foundation

struct AppwriteClient {
    enum ClientError: Error { case configMissing, invalidResponse }

    let config: AppwriteConfig
    var sessionCookie: String?

    init(config: AppwriteConfig) { self.config = config }

    // MARK: - Auth
    mutating func createAccount(email: String, password: String) async throws {
        let url = URL(string: "\(config.endpoint)/account")!
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue(config.projectId, forHTTPHeaderField: "X-Appwrite-Project")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: Any] = ["userId": "unique()", "email": email, "password": password]
        req.httpBody = try JSONSerialization.data(withJSONObject: body, options: [])
        let (_, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else { throw ClientError.invalidResponse }
    }

    mutating func createEmailSession(email: String, password: String) async throws {
        let url = URL(string: "\(config.endpoint)/account/sessions/email")!
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue(config.projectId, forHTTPHeaderField: "X-Appwrite-Project")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONEncoder().encode(["email": email, "password": password])
        let (_, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else { throw ClientError.invalidResponse }
        if let setCookie = http.value(forHTTPHeaderField: "Set-Cookie") {
            self.sessionCookie = setCookie
        }
    }

    mutating func deleteCurrentSession() async throws {
        let url = URL(string: "\(config.endpoint)/account/sessions/current")!
        var req = URLRequest(url: url)
        req.httpMethod = "DELETE"
        req.setValue(config.projectId, forHTTPHeaderField: "X-Appwrite-Project")
        if let cookie = sessionCookie { req.setValue(cookie, forHTTPHeaderField: "Cookie") }
        let (_, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else { throw ClientError.invalidResponse }
        self.sessionCookie = nil
    }

    // MARK: - Database
    func listStories() async throws -> [[String: Any]] {
        let url = URL(string: "\(config.endpoint)/databases/\(config.databaseId)/collections/\(config.storiesCollectionId)/documents")!
        var req = URLRequest(url: url)
        req.httpMethod = "GET"
        req.setValue(config.projectId, forHTTPHeaderField: "X-Appwrite-Project")
        if let cookie = sessionCookie { req.setValue(cookie, forHTTPHeaderField: "Cookie") }
        let (data, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else { throw ClientError.invalidResponse }
        let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any]
        return (json?["documents"] as? [[String: Any]]) ?? []
    }

    func createStoryDocument(title: String, subtitle: String, text: String, icon: String) async throws {
        let url = URL(string: "\(config.endpoint)/databases/\(config.databaseId)/collections/\(config.storiesCollectionId)/documents")!
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue(config.projectId, forHTTPHeaderField: "X-Appwrite-Project")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let cookie = sessionCookie { req.setValue(cookie, forHTTPHeaderField: "Cookie") }
        let data: [String: Any] = [
            "title": title,
            "subtitle": subtitle,
            "text": text,
            "icon": icon
        ]
        req.httpBody = try JSONSerialization.data(withJSONObject: ["data": data], options: [])
        let (_, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else { throw ClientError.invalidResponse }
    }
} 