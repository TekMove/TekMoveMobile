import Foundation
import OSLog

final class APIClient {
    private struct ErrorBody: Decodable {
        let message: String?
    }

    let baseURL: URL
    private let session: URLSession
    private let decoder = JSONDecoder.api()
    private let encoder = JSONEncoder.api()
    private let logger = Logger(subsystem: "com.achouteau.TekMove", category: "api")

    init(baseURL: URL = APIConfiguration.baseURL(), session: URLSession = APIClient.makeSession()) {
        self.baseURL = baseURL
        self.session = session
    }

    static func makeSession() -> URLSession {
        let configuration = URLSessionConfiguration.default
        configuration.httpCookieStorage = .shared
        configuration.httpShouldSetCookies = true
        configuration.httpCookieAcceptPolicy = .always
        configuration.timeoutIntervalForRequest = 15
        configuration.urlCache = URLCache(memoryCapacity: 20_000_000, diskCapacity: 200_000_000)
        return URLSession(configuration: configuration)
    }

    func get<Response: Decodable>(_ path: String) async throws -> Response {
        let data = try await perform(method: "GET", path: path, body: nil)
        return try decode(data, path: path)
    }

    func post<Body: Encodable, Response: Decodable>(_ path: String, body: Body) async throws -> Response {
        let data = try await perform(method: "POST", path: path, body: try encoder.encode(body))
        return try decode(data, path: path)
    }

    func put<Body: Encodable, Response: Decodable>(_ path: String, body: Body) async throws -> Response {
        let data = try await perform(method: "PUT", path: path, body: try encoder.encode(body))
        return try decode(data, path: path)
    }

    func post(_ path: String) async throws {
        _ = try await perform(method: "POST", path: path, body: nil)
    }

    func clearCookies() {
        guard let storage = session.configuration.httpCookieStorage else { return }
        for cookie in storage.cookies(for: url(for: "/")) ?? [] {
            storage.deleteCookie(cookie)
        }
    }

    func url(for path: String) -> URL {
        let relative = path.split(separator: "/").joined(separator: "/")
        return baseURL.appending(path: "api/\(relative)")
    }

    private func decode<Response: Decodable>(_ data: Data, path: String) throws -> Response {
        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            logger.error(
                "Réponse illisible pour \(path, privacy: .public) : \(String(describing: error), privacy: .public)")
            throw APIError.invalidResponse
        }
    }

    private func perform(method: String, path: String, body: Data?) async throws -> Data {
        var request = URLRequest(url: url(for: path))
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let body {
            request.httpBody = body
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            logger.error(
                "\(method, privacy: .public) /api\(path, privacy: .public) : réseau indisponible (\(error.localizedDescription, privacy: .public))"
            )
            throw APIError.unreachable
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        guard (200..<300).contains(http.statusCode) else {
            let detail =
                (try? decoder.decode(ErrorBody.self, from: data))?.message
                ?? HTTPURLResponse.localizedString(forStatusCode: http.statusCode)
            if http.statusCode >= 500 {
                logger.error(
                    "\(method, privacy: .public) /api\(path, privacy: .public) : \(http.statusCode) \(detail, privacy: .public)"
                )
            }
            throw APIError.http(status: http.statusCode, detail: detail)
        }
        return data
    }
}
