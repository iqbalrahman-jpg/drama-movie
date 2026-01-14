import Foundation
import Alamofire

enum APIConfig {
    static let dramaBoxBaseURL: URL = URL(string: "https://sapimu.au")!
    static let dramaBoxToken = "Bearer fcd1391ec2d75aada45bf080bb7095b1f60dad1e3497acd9f810e516ca3f14b0"

    static var defaultHeaders: HTTPHeaders {
        [
            "Content-Type": "application/json",
            "Accept": "application/json"
        ]
    }
}
