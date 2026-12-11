import Foundation

nonisolated enum APIError: Error, Equatable, Sendable {
    case unreachable
    case http(status: Int, detail: String)
    case invalidResponse

    var status: Int? {
        if case .http(let status, _) = self { return status }
        return nil
    }

    var userMessage: String {
        switch self {
        case .unreachable:
            return "Le serveur est injoignable. Vérifiez votre connexion, puis réessayez."
        case .invalidResponse:
            return "La réponse du serveur est illisible. Mettez l’application à jour, puis réessayez."
        case .http(let status, _):
            switch status {
            case 400: return "Certaines informations envoyées ne sont pas valides."
            case 401: return "Votre session a expiré. Reconnectez-vous."
            case 403: return "Vous n’avez pas accès à cette action."
            case 404: return "L’élément demandé est introuvable."
            case 409: return "Cette action est impossible dans l’état actuel des données."
            case 429: return "Trop de tentatives. Patientez une minute avant de réessayer."
            default: return "Une erreur est survenue sur le serveur. Réessayez dans quelques instants."
            }
        }
    }
}
