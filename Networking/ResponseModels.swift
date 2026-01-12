import Foundation

/// Common response models for API communication
/// These models use Codable for automatic JSON encoding/decoding

// MARK: - User Model

struct User: Codable, Identifiable, Equatable {
    let id: String
    var name: String
    var email: String
    var avatar: String?
    var createdAt: Date?
    
    init(
        id: String,
        name: String,
        email: String,
        avatar: String? = nil,
        createdAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.avatar = avatar
        self.createdAt = createdAt
    }
}

// MARK: - Paginated Response

struct PaginatedResponse<T: Codable>: Codable {
    let data: [T]
    let page: Int
    let perPage: Int
    let total: Int
    let totalPages: Int
    
    var hasNextPage: Bool {
        return page < totalPages
    }
    
    var hasPreviousPage: Bool {
        return page > 1
    }
}

// MARK: - API Response Wrapper

struct APIResponse<T: Codable>: Codable {
    let success: Bool
    let data: T?
    let message: String?
    let errors: [String]?
}

// MARK: - Auth Response

struct AuthResponse: Codable {
    let token: String
    let refreshToken: String?
    let expiresIn: Int
    let user: User
}

// MARK: - Error Response

struct ErrorResponse: Codable {
    let error: String
    let message: String
    let statusCode: Int
    let timestamp: String?
}

// MARK: - Common Response Types

// Success response without data
struct SuccessResponse: Codable {
    let success: Bool
    let message: String
}

// Delete response
struct DeleteResponse: Codable {
    let deleted: Bool
    let id: String
}

// Upload response
struct UploadResponse: Codable {
    let url: String
    let filename: String
    let size: Int
    let mimeType: String
}

// MARK: - Example Models

// Product model
struct Product: Codable, Identifiable {
    let id: String
    let name: String
    let description: String
    let price: Double
    let currency: String
    let imageURL: String?
    let category: String
    let stock: Int
    let rating: Double?
    
    var isAvailable: Bool {
        return stock > 0
    }
    
    var formattedPrice: String {
        return "\(currency) \(String(format: "%.2f", price))"
    }
}

// Order model
struct Order: Codable, Identifiable {
    let id: String
    let userId: String
    let items: [OrderItem]
    let total: Double
    let status: OrderStatus
    let createdAt: Date
    let updatedAt: Date?
    
    enum OrderStatus: String, Codable {
        case pending
        case processing
        case shipped
        case delivered
        case cancelled
    }
}

struct OrderItem: Codable, Identifiable {
    let id: String
    let productId: String
    let quantity: Int
    let price: Double
    
    var subtotal: Double {
        return Double(quantity) * price
    }
}

// Post/Article model
struct Post: Codable, Identifiable {
    let id: String
    let title: String
    let content: String
    let author: User
    let tags: [String]
    let publishedAt: Date?
    let updatedAt: Date?
    let likes: Int
    let comments: Int
    
    var isPublished: Bool {
        return publishedAt != nil
    }
}

// Notification model
struct Notification: Codable, Identifiable {
    let id: String
    let title: String
    let body: String
    let type: NotificationType
    let isRead: Bool
    let createdAt: Date
    let actionURL: String?
    
    enum NotificationType: String, Codable {
        case info
        case warning
        case success
        case error
    }
}

// MARK: - Custom Coding Keys Example

struct UserProfile: Codable {
    let id: String
    let firstName: String
    let lastName: String
    let emailAddress: String
    let phoneNumber: String?
    let dateOfBirth: Date?
    let profileImageURL: String?
    
    // Map to snake_case API
    enum CodingKeys: String, CodingKey {
        case id
        case firstName = "first_name"
        case lastName = "last_name"
        case emailAddress = "email_address"
        case phoneNumber = "phone_number"
        case dateOfBirth = "date_of_birth"
        case profileImageURL = "profile_image_url"
    }
    
    var fullName: String {
        return "\(firstName) \(lastName)"
    }
}

// MARK: - Usage Examples

/*
 
 // Example 1: Decoding a simple user response
 let jsonData = """
 {
     "id": "123",
     "name": "John Doe",
     "email": "john@example.com"
 }
 """.data(using: .utf8)!
 
 let decoder = JSONDecoder()
 let user = try decoder.decode(User.self, from: jsonData)
 print(user.name) // "John Doe"
 
 // Example 2: Decoding a paginated response
 let paginatedJSON = """
 {
     "data": [
         {"id": "1", "name": "User 1", "email": "user1@example.com"},
         {"id": "2", "name": "User 2", "email": "user2@example.com"}
     ],
     "page": 1,
     "perPage": 20,
     "total": 100,
     "totalPages": 5
 }
 """.data(using: .utf8)!
 
 let paginatedUsers = try decoder.decode(PaginatedResponse<User>.self, from: paginatedJSON)
 print("Has next page: \(paginatedUsers.hasNextPage)") // true
 
 // Example 3: Encoding a user for POST request
 let newUser = User(
     id: "456",
     name: "Jane Smith",
     email: "jane@example.com"
 )
 
 let encoder = JSONEncoder()
 let userData = try encoder.encode(newUser)
 print(String(data: userData, encoding: .utf8)!)
 
 // Example 4: Working with API Response wrapper
 let apiResponseJSON = """
 {
     "success": true,
     "data": {
         "id": "123",
         "name": "John Doe",
         "email": "john@example.com"
     },
     "message": "User fetched successfully"
 }
 """.data(using: .utf8)!
 
 let apiResponse = try decoder.decode(APIResponse<User>.self, from: apiResponseJSON)
 if apiResponse.success, let user = apiResponse.data {
     print("User: \(user.name)")
 }
 
 */
