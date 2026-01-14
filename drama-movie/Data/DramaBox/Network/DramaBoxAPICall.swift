import Foundation
import Alamofire

enum DramaBoxAPICall: APICall {
    case recommended(page: Int, lang: String)
    case newRelease(page: Int, lang: String, pageSize: Int)
    case search(query: String, page: Int, lang: String)
    case chapters(bookId: String, lang: String)
    case player(bookId: String, chapterIndex: Int, lang: String)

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
        case let .chapters(bookId, _):
            return "dramabox/api/chapters/\(bookId)"
        case .player:
            return "dramabox/api/watch/player"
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
        case .chapters:
            return .get
        case .player:
            return .post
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
        case let .chapters(_, lang):
            return ["lang": lang]
        case let .player(bookId, chapterIndex, lang):
            return [
                "bookId": bookId,
                "chapterIndex": chapterIndex,
                "lang": lang
            ]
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
        case .chapters:
            return URLEncoding.default
        case .player:
            return JSONEncoding.default
        }
    }
}
