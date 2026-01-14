import Foundation

enum APIError: Error {
    case invalidURL
    case decoding(Error)
    case server(statusCode: Int, message: String?)
    case network(Error)
    case unknown

    var errorDescription: String {
        switch self {
        case .invalidURL:
            return "Invalid URL."
        case .decoding(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .server(let statusCode, let message):
            return "Server error (\(statusCode)): \(message ?? "No message")"
        case .network(let error):
            return "Network error: \(error.localizedDescription)"
        case .unknown:
            return "Unknown error occurred."
        }
    }
}
