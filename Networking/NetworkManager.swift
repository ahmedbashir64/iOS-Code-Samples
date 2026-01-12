import Foundation

/// Generic networking layer with error handling and Codable support
///
/// Usage:
/// ```swift
/// let users = try await NetworkManager.shared.request(
///     endpoint: "/users",
///     method: .get,
///     responseType: [User].self
/// )
/// ```
final class NetworkManager {
    
    // MARK: - Singleton
    
    static let shared = NetworkManager()
    
    // MARK: - Properties
    
    private let baseURL: String
    private let session: URLSession
    
    // MARK: - Initialization
    
    init(
        baseURL: String = "https://api.example.com",
        configuration: URLSessionConfiguration = .default
    ) {
        self.baseURL = baseURL
        self.session = URLSession(configuration: configuration)
    }
    
    // MARK: - Request Methods
    
    /// Generic request method with Codable support
    func request<T: Codable>(
        endpoint: String,
        method: HTTPMethod = .get,
        parameters: [String: Any]? = nil,
        headers: [String: String]? = nil,
        responseType: T.Type
    ) async throws -> T {
        // Build URL
        guard let url = buildURL(endpoint: endpoint, parameters: method == .get ? parameters : nil) else {
            throw NetworkError.invalidURL
        }
        
        // Create request
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Add headers
        headers?.forEach { key, value in
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        // Add body for POST/PUT/PATCH
        if method != .get && method != .delete, let parameters = parameters {
            request.httpBody = try? JSONSerialization.data(withJSONObject: parameters)
        }
        
        // Execute request
        let (data, response) = try await session.data(for: request)
        
        // Validate response
        try validateResponse(response)
        
        // Decode response
        do {
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decodingFailed(error)
        }
    }
    
    /// Download data without decoding
    func downloadData(
        endpoint: String,
        parameters: [String: Any]? = nil,
        headers: [String: String]? = nil
    ) async throws -> Data {
        guard let url = buildURL(endpoint: endpoint, parameters: parameters) else {
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        headers?.forEach { key, value in
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        let (data, response) = try await session.data(for: request)
        try validateResponse(response)
        
        return data
    }
    
    // MARK: - Helper Methods
    
    private func buildURL(
        endpoint: String,
        parameters: [String: Any]?
    ) -> URL? {
        guard var components = URLComponents(string: baseURL + endpoint) else {
            return nil
        }
        
        if let parameters = parameters {
            components.queryItems = parameters.map { key, value in
                URLQueryItem(name: key, value: "\(value)")
            }
        }
        
        return components.url
    }
    
    private func validateResponse(_ response: URLResponse) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        switch httpResponse.statusCode {
        case 200...299:
            return
        case 401:
            throw NetworkError.unauthorized
        case 404:
            throw NetworkError.notFound
        case 500...599:
            throw NetworkError.serverError(httpResponse.statusCode)
        default:
            throw NetworkError.httpError(httpResponse.statusCode)
        }
    }
}

// MARK: - HTTP Method

extension NetworkManager {
    enum HTTPMethod: String {
        case get = "GET"
        case post = "POST"
        case put = "PUT"
        case patch = "PATCH"
        case delete = "DELETE"
    }
}

// MARK: - Network Error

enum NetworkError: LocalizedError {
    case invalidURL
    case invalidResponse
    case unauthorized
    case notFound
    case httpError(Int)
    case serverError(Int)
    case decodingFailed(Error)
    case unknown(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .unauthorized:
            return "Unauthorized. Please log in again."
        case .notFound:
            return "Resource not found"
        case .httpError(let code):
            return "HTTP error: \(code)"
        case .serverError(let code):
            return "Server error: \(code)"
        case .decodingFailed(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .unknown(let error):
            return "Unknown error: \(error.localizedDescription)"
        }
    }
}

// MARK: - Usage Examples

/*
 
 // Example 1: GET request
 Task {
     do {
         let users: [User] = try await NetworkManager.shared.request(
             endpoint: "/users",
             method: .get,
             responseType: [User].self
         )
         print("Fetched \(users.count) users")
     } catch {
         print("Error: \(error.localizedDescription)")
     }
 }
 
 // Example 2: POST request with parameters
 Task {
     do {
         let parameters: [String: Any] = [
             "name": "John Doe",
             "email": "john@example.com"
         ]
         
         let user: User = try await NetworkManager.shared.request(
             endpoint: "/users",
             method: .post,
             parameters: parameters,
             responseType: User.self
         )
         print("Created user: \(user.name)")
     } catch {
         print("Error: \(error.localizedDescription)")
     }
 }
 
 // Example 3: GET request with authentication
 Task {
     do {
         let headers = ["Authorization": "Bearer YOUR_TOKEN"]
         
         let profile: UserProfile = try await NetworkManager.shared.request(
             endpoint: "/profile",
             method: .get,
             headers: headers,
             responseType: UserProfile.self
         )
         print("User profile: \(profile)")
     } catch {
         print("Error: \(error.localizedDescription)")
     }
 }
 
 // Example 4: Download image data
 Task {
     do {
         let imageData = try await NetworkManager.shared.downloadData(
             endpoint: "/images/avatar.jpg"
         )
         let image = UIImage(data: imageData)
         print("Downloaded image")
     } catch {
         print("Error: \(error.localizedDescription)")
     }
 }
 
 */
