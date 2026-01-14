import Foundation
import Alamofire

protocol APICall {
    var baseURL: URL { get }
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: HTTPHeaders { get }
    var parameters: Parameters? { get }
    var encoding: ParameterEncoding { get }
}

extension APICall {
    var url: URL {
        baseURL.appendingPathComponent(path)
    }
}
