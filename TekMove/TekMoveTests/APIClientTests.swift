import Foundation
import Testing

@testable import TekMove

final class StubURLProtocol: URLProtocol {
    nonisolated(unsafe) static var handler: ((URLRequest) throws -> (Int, Data))?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let handler = Self.handler else { return }
        do {
            let (status, data) = try handler(request)
            let response = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}

@MainActor
@Suite(.serialized)
struct APIClientTests {
    private func makeClient() -> APIClient {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return APIClient(
            baseURL: URL(string: "http://localhost:3000")!, session: URLSession(configuration: configuration))
    }

    @Test func buildsURLsUnderTheAPIPrefix() {
        let client = makeClient()
        #expect(client.url(for: "/universities").absoluteString == "http://localhost:3000/api/universities")
        #expect(client.url(for: "me/profile").absoluteString == "http://localhost:3000/api/me/profile")
    }

    @Test func decodesASuccessfulResponse() async throws {
        StubURLProtocol.handler = { request in
            #expect(request.url?.path() == "/api/universities")
            return (200, Data("[\(Fixtures.universityJSON)]".utf8))
        }
        let universities = try await makeClient().fetchUniversities()
        #expect(universities.map(\.city) == ["São Paulo"])
    }

    @Test func sendsTheLoginBodyAsJSON() async throws {
        StubURLProtocol.handler = { request in
            #expect(request.httpMethod == "POST")
            #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")
            return (200, Data(#"{"id":"u1","email":"student1@eccsys.com","name":"Student 1","role":"STUDENT"}"#.utf8))
        }
        let user = try await makeClient().login(email: "student1@eccsys.com", password: "secret")
        #expect(user.role == .student)
    }

    @Test func turnsAnHTTPErrorIntoAnAPIError() async {
        StubURLProtocol.handler = { _ in (401, Data(#"{"statusCode":401,"message":"Invalid credentials"}"#.utf8)) }
        await #expect(throws: APIError.http(status: 401, detail: "Invalid credentials")) {
            _ = try await makeClient().currentUser()
        }
    }

    @Test func reportsANetworkFailureAsUnreachable() async {
        StubURLProtocol.handler = { _ in throw URLError(.notConnectedToInternet) }
        await #expect(throws: APIError.unreachable) {
            _ = try await makeClient().fetchUniversities()
        }
    }

    @Test func reportsAnUnreadableBody() async {
        StubURLProtocol.handler = { _ in (200, Data("{}".utf8)) }
        await #expect(throws: APIError.invalidResponse) {
            _ = try await makeClient().fetchUniversities()
        }
    }

    @Test func readsTheBaseURLFromTheEnvironmentFirst() {
        let url = APIConfiguration.baseURL(environment: ["TEKMOVE_API_BASE_URL": "http://127.0.0.1:3999"])
        #expect(url.absoluteString == "http://127.0.0.1:3999")
        #expect(APIConfiguration.baseURL(environment: ["TEKMOVE_API_BASE_URL": "pas une url"]).scheme != nil)
    }
}
