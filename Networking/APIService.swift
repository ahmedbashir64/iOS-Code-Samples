import Foundation

/// Protocol-based API service for better testability and maintainability
///
/// Usage:
/// ```swift
/// let apiService: APIServiceProtocol = APIService()
/// let users = try await apiService.fetchUsers()
/// ```

// MARK: - API Service Protocol

protocol APIServiceProtocol {
    func fetchUsers() async throws -> [User]
    func fetchUser(id: String) async throws -> User
    func createUser(name: String, email: String) async throws -> User
    func updateUser(id: String, name: String?, email: String?) async throws -> User
    func deleteUser(id: String) async throws
}

// MARK: - API Service Implementation

final class APIService: APIServiceProtocol {
    
    // MARK: - Properties
    
    private let networkManager: NetworkManager
    
    // MARK: - Initialization
    
    init(networkManager: NetworkManager = .shared) {
        self.networkManager = networkManager
    }
    
    // MARK: - User Endpoints
    
    func fetchUsers() async throws -> [User] {
        return try await networkManager.request(
            endpoint: "/users",
            method: .get,
            responseType: [User].self
        )
    }
    
    func fetchUser(id: String) async throws -> User {
        return try await networkManager.request(
            endpoint: "/users/\(id)",
            method: .get,
            responseType: User.self
        )
    }
    
    func createUser(name: String, email: String) async throws -> User {
        let parameters: [String: Any] = [
            "name": name,
            "email": email
        ]
        
        return try await networkManager.request(
            endpoint: "/users",
            method: .post,
            parameters: parameters,
            responseType: User.self
        )
    }
    
    func updateUser(
        id: String,
        name: String? = nil,
        email: String? = nil
    ) async throws -> User {
        var parameters: [String: Any] = [:]
        
        if let name = name {
            parameters["name"] = name
        }
        
        if let email = email {
            parameters["email"] = email
        }
        
        return try await networkManager.request(
            endpoint: "/users/\(id)",
            method: .patch,
            parameters: parameters,
            responseType: User.self
        )
    }
    
    func deleteUser(id: String) async throws {
        let _: EmptyResponse = try await networkManager.request(
            endpoint: "/users/\(id)",
            method: .delete,
            responseType: EmptyResponse.self
        )
    }
}

// MARK: - Mock API Service for Testing

final class MockAPIService: APIServiceProtocol {
    
    var mockUsers: [User] = []
    var shouldFail = false
    
    func fetchUsers() async throws -> [User] {
        if shouldFail {
            throw NetworkError.serverError(500)
        }
        return mockUsers
    }
    
    func fetchUser(id: String) async throws -> User {
        if shouldFail {
            throw NetworkError.notFound
        }
        
        guard let user = mockUsers.first(where: { $0.id == id }) else {
            throw NetworkError.notFound
        }
        
        return user
    }
    
    func createUser(name: String, email: String) async throws -> User {
        if shouldFail {
            throw NetworkError.serverError(500)
        }
        
        let user = User(
            id: UUID().uuidString,
            name: name,
            email: email
        )
        mockUsers.append(user)
        return user
    }
    
    func updateUser(
        id: String,
        name: String?,
        email: String?
    ) async throws -> User {
        if shouldFail {
            throw NetworkError.serverError(500)
        }
        
        guard let index = mockUsers.firstIndex(where: { $0.id == id }) else {
            throw NetworkError.notFound
        }
        
        if let name = name {
            mockUsers[index].name = name
        }
        
        if let email = email {
            mockUsers[index].email = email
        }
        
        return mockUsers[index]
    }
    
    func deleteUser(id: String) async throws {
        if shouldFail {
            throw NetworkError.serverError(500)
        }
        
        mockUsers.removeAll { $0.id == id }
    }
}

// MARK: - Empty Response

struct EmptyResponse: Codable {}

// MARK: - Usage Examples

/*
 
 // Example 1: Fetch all users
 Task {
     let apiService: APIServiceProtocol = APIService()
     
     do {
         let users = try await apiService.fetchUsers()
         print("Fetched \(users.count) users")
     } catch {
         print("Error: \(error.localizedDescription)")
     }
 }
 
 // Example 2: Create a new user
 Task {
     let apiService: APIServiceProtocol = APIService()
     
     do {
         let user = try await apiService.createUser(
             name: "John Doe",
             email: "john@example.com"
         )
         print("Created user: \(user.name)")
     } catch {
         print("Error: \(error.localizedDescription)")
     }
 }
 
 // Example 3: Update user
 Task {
     let apiService: APIServiceProtocol = APIService()
     
     do {
         let updatedUser = try await apiService.updateUser(
             id: "123",
             name: "Jane Doe"
         )
         print("Updated user: \(updatedUser.name)")
     } catch {
         print("Error: \(error.localizedDescription)")
     }
 }
 
 // Example 4: Using mock for testing
 let mockService = MockAPIService()
 mockService.mockUsers = [
     User(id: "1", name: "Test User", email: "test@example.com")
 ]
 
 Task {
     do {
         let users = try await mockService.fetchUsers()
         print("Mock users: \(users)")
     } catch {
         print("Error: \(error.localizedDescription)")
     }
 }
 
 */
