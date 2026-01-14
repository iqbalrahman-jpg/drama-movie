import Foundation
import Alamofire

enum DramaBoxAPICall: APICall {
    case recommended(page: Int, lang: String)
    case newRelease(page: Int, lang: String, pageSize: Int)
    case search(query: String, page: Int, lang: String)

    var baseURL: URL { APIConfig.dramaBoxBaseURL }

    var path: String {
        switch self {
        case let .recommended(page, _):
            return "dramabox/api/foryou/\(page)"
        case let .newRelease(page, _, _):
            return "dramabox/api/new/\(page)"
        case let .search(query, page, _):
            let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? query
            return "dramabox/api/search/\(encodedQuery)/\(page)"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .recommended:
            return .get
        case .newRelease:
            return .get
        case .search:
            return .get
        }
    }

    var headers: HTTPHeaders {
        var headers = APIConfig.defaultHeaders
        headers.add(name: "Authorization", value: APIConfig.dramaBoxToken)
        return headers
    }

    var parameters: Parameters? {
        switch self {
        case let .recommended(_, lang):
            return ["lang": lang]
        case let .newRelease(_, lang, pageSize):
            return [
                "lang": lang,
                "pageSize": pageSize
            ]
        case let .search(_, _, lang):
            return ["lang": lang]
        }
    }

    var encoding: ParameterEncoding {
        switch self {
        case .recommended:
            return URLEncoding.default
        case .newRelease:
            return URLEncoding.default
        case .search:
            return URLEncoding.default
        }
    }
}
