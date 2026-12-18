import Foundation
import Observation

protocol AssignmentService {
    func assignment() async throws -> MyAssignment
}

extension APIClient: AssignmentService {
    func assignment() async throws -> MyAssignment {
        try await get("/me/assignment")
    }
}

@Observable
final class AssignmentStore {
    enum Phase: Equatable {
        case loading
        case loaded(MyAssignment)
        case failed(APIError)
    }

    private(set) var phase = Phase.loading
    private let service: any AssignmentService

    init(service: any AssignmentService) {
        self.service = service
    }

    func reset() {
        phase = .loading
    }

    func load() async {
        if case .failed = phase { phase = .loading }
        do {
            phase = .loaded(try await service.assignment())
        } catch {
            guard !Task.isCancelled else { return }
            phase = .failed(error as? APIError ?? .unreachable)
        }
    }
}
