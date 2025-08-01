import Foundation

class APIService {
    
    func requestWithoutResponse(
            endpoint: String,
            method: String,
            body: Encodable? = nil,
            completion: @escaping (Result<Void, Error>) -> Void
        ) {
            guard let url = URL(string: "\(baseURL)\(endpoint)") else {
                completion(.failure(NSError(domain: "APIService", code: 400, userInfo: [NSLocalizedDescriptionKey: "URL không hợp lệ"])))
                return
            }
            
            var request = URLRequest(url: url)
            request.httpMethod = method
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
            
            // Thêm token nếu có
            if let token = UserDefaults.standard.string(forKey: "accessToken") {
                request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            }
            
            // Debug: Log request
            print("➡️ Request: \(request.httpMethod ?? "") \(request.url?.absoluteString ?? "")")
            
            if let body = body {
                do {
                    request.httpBody = try JSONEncoder().encode(body)
                    // Debug: Log request body
                    print("📦 Request Body: \(String(data: request.httpBody!, encoding: .utf8) ?? "Invalid Body")")
                } catch {
                    completion(.failure(error))
                    return
                }
            }
            
            URLSession.shared.dataTask(with: request) { data, response, error in
                if let error = error {
                    print("❌ Network Error: \(error.localizedDescription)")
                    completion(.failure(error))
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    print("❌ Invalid Response")
                    completion(.failure(NSError(domain: "APIService", code: 0, userInfo: [NSLocalizedDescriptionKey: "Không nhận được phản hồi HTTP"])))
                    return
                }
                
                // Debug: Log response
                print("⬅️ Response Status: \(httpResponse.statusCode)")
                if let data = data {
                    print("⬅️ Response Body: \(String(data: data, encoding: .utf8) ?? "No response data")")
                }
                
                // Kiểm tra status code
                if (200...299).contains(httpResponse.statusCode) {
                    // Thành công, không cần phân tích dữ liệu
                    completion(.success(()))
                } else {
                    // Lỗi HTTP
                    var errorMessage = "Lỗi HTTP: \(httpResponse.statusCode)"
                    
                    // Thử phân tích nội dung lỗi nếu có
                    if let data = data, let errorJson = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let message = errorJson["message"] as? String {
                        errorMessage = message
                    }
                    
                    print("❌ HTTP Error: \(errorMessage)")
                    completion(.failure(NSError(domain: "APIService", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: errorMessage])))
                }
            }.resume()
        }
    
    static let shared = APIService()
    
    private let baseURL = "https://monkey5-backend.onrender.com/api/"
    
    func request<T: Decodable>(
        endpoint: String,
        method: String = "GET",
        body: Encodable? = nil,
        completion: @escaping (Result<T, Error>) -> Void
    ) {
        guard let url = URL(string: "\(baseURL)\(endpoint)") else {
            completion(.failure(APIError.invalidURL))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Encode body nếu có
        if let body = body {
            do {
                request.httpBody = try JSONEncoder().encode(body)
            } catch {
                completion(.failure(APIError.encodingError(error)))
                return
            }
        }
        
        // Debug: Log request
        print("➡️ Request: \(request.httpMethod ?? "") \(request.url?.absoluteString ?? "")")
        if let body = request.httpBody {
            print("📦 Request Body: \(String(data: body, encoding: .utf8) ?? "Invalid Body")")
        }
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(APIError.networkError(error)))
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                completion(.failure(APIError.invalidResponse))
                return
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                completion(.failure(APIError.httpError(httpResponse.statusCode)))
                return
            }
            
            guard let data = data else {
                completion(.failure(APIError.noData))
                return
            }
            
            // Debug: Log response
            print("⬅️ Response (\(httpResponse.statusCode)): \(String(data: data, encoding: .utf8) ?? "Invalid Response Data")")
            
            do {
                let decodedResponse = try JSONDecoder().decode(T.self, from: data)
                completion(.success(decodedResponse))
            } catch {
                completion(.failure(APIError.decodingError(error)))
            }
        }.resume()
    }
}

// MARK: - Custom API Errors
enum APIError: Error, LocalizedError {
    case invalidURL
    case networkError(Error)
    case encodingError(Error)
    case invalidResponse
    case httpError(Int)
    case noData
    case decodingError(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL."
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .encodingError(let error):
            return "Encoding error: \(error.localizedDescription)"
        case .invalidResponse:
            return "Invalid response from server."
        case .httpError(let statusCode):
            return "HTTP error: \(statusCode)"
        case .noData:
            return "No data received."
        case .decodingError(let error):
            return "Decoding error: \(error.localizedDescription)"
        }
    }
}

// MARK: - Empty Request Struct
struct EmptyRequest: Codable {}
