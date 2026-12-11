import Foundation

nonisolated enum APIConfiguration {
    static let environmentKey = "TEKMOVE_API_BASE_URL"
    static let infoPlistKey = "TekMoveAPIBaseURL"
    static let fallback = URL(string: "http://localhost:3000")!

    static func baseURL(
        environment: [String: String] = ProcessInfo.processInfo.environment,
        bundle: Bundle = .main
    ) -> URL {
        let candidates = [
            environment[environmentKey],
            bundle.object(forInfoDictionaryKey: infoPlistKey) as? String,
        ]
        for candidate in candidates {
            if let text = candidate?.trimmingCharacters(in: .whitespaces), !text.isEmpty,
                let url = URL(string: text), url.scheme != nil
            {
                return url
            }
        }
        return fallback
    }
}
