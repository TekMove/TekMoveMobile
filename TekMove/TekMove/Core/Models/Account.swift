import Foundation

nonisolated enum UserRole: String, Codable, Sendable {
    case student = "STUDENT"
    case admin = "ADMIN"
}

nonisolated struct SessionUser: Codable, Hashable, Identifiable, Sendable {
    let id: String
    let email: String
    let name: String
    let role: UserRole
}

nonisolated enum CriterionDataType: String, Codable, Sendable {
    case float = "FLOAT"
    case integer = "INTEGER"
    case boolean = "BOOLEAN"
}

nonisolated struct Criterion: Codable, Hashable, Identifiable, Sendable {
    let id: String
    let name: String
    let nativeKey: String?
    let dataType: CriterionDataType
}

nonisolated struct CriterionValue: Codable, Hashable, Identifiable, Sendable {
    let id: String
    let value: Double
    let criterion: Criterion
}

nonisolated struct StudentProfile: Codable, Hashable, Sendable {
    let id: String
    let user: SessionUser
    let criterionValues: [CriterionValue]
}
