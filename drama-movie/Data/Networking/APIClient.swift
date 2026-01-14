import Foundation
import Alamofire
import Combine

protocol APIClientProtocol {
    func request<T: Decodable>(_ call: APICall) -> AnyPublisher<T, APIError>
}

final class APIClient: APIClientProtocol {
    private let session: Session
    private let decoder: JSONDecoder

    init(session: Session = .default, decoder: JSONDecoder = JSONDecoder()) {
        self.session = session
        self.decoder = decoder
    }

    func request<T: Decodable>(_ call: APICall) -> AnyPublisher<T, APIError> {
        Future<T, APIError> { [weak self] promise in
            guard let self else {
                promise(.failure(.unknown))
                return
            }

            session.request(
                call.url,
                method: call.method,
                parameters: call.parameters,
                encoding: call.encoding,
                headers: call.headers
            )
            .validate(statusCode: 200..<600)
            .responseData { response in
                let statusCode = response.response?.statusCode

                switch response.result {
                case .success(let data):
                    guard let statusCode, (200..<300).contains(statusCode) else {
                        promise(.failure(.server(statusCode: statusCode ?? -1, message: self.errorMessage(from: response.data))))
                        return
                    }

                    do {
                        let value = try self.decoder.decode(T.self, from: data)
                        promise(.success(value))
                    } catch {
                        promise(.failure(.decoding(error)))
                    }

                case .failure(let error):
                    if let statusCode {
                        promise(.failure(.server(statusCode: statusCode, message: self.errorMessage(from: response.data))))
                    } else if let afError = error.underlyingError {
                        promise(.failure(.network(afError)))
                    } else {
                        promise(.failure(.network(error)))
                    }
                }
            }
        }
        .eraseToAnyPublisher()
    }

    private func errorMessage(from data: Data?) -> String? {
        guard let data, let message = String(data: data, encoding: .utf8), !message.isEmpty else {
            return nil
        }
        return message
    }
}
