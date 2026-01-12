import Foundation
import SwiftUI

/// ViewModel for managing user-related state and business logic
/// Demonstrates MVVM architecture pattern with Combine framework
///
/// Usage:
/// ```swift
/// @StateObject private var viewModel = UserViewModel()
/// ```

@MainActor
final class UserViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var users: [User] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    
    // MARK: - Computed Properties
    
    var filteredUsers: [User] {
        if searchText.isEmpty {
            return users
        }
        return users.filter { user in
            user.name.lowercased().contains(searchText.lowercased()) ||
            user.email.lowercased().contains(searchText.lowercased())
        }
    }
    
    var hasUsers: Bool {
        return !users.isEmpty
    }
    
    // MARK: - Dependencies
    
    private let apiService: APIServiceProtocol
    
    // MARK: - Initialization
    
    init(apiService: APIServiceProtocol = APIService()) {
        self.apiService = apiService
    }
    
    // MARK: - Public Methods
    
    /// Fetches all users from the API
    func fetchUsers() async {
        isLoading = true
        errorMessage = nil
        
        do {
            users = try await apiService.fetchUsers()
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    /// Creates a new user
    func createUser(name: String, email: String) async -> Bool {
        guard !name.isEmpty, !email.isEmpty else {
            errorMessage = "Name and email are required"
            return false
        }
        
        guard isValidEmail(email) else {
            errorMessage = "Invalid email format"
            return false
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let newUser = try await apiService.createUser(name: name, email: email)
            users.append(newUser)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
        
        isLoading = false
    }
    
    /// Updates an existing user
    func updateUser(
        id: String,
        name: String? = nil,
        email: String? = nil
    ) async -> Bool {
        if let email = email, !isValidEmail(email) {
            errorMessage = "Invalid email format"
            return false
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let updatedUser = try await apiService.updateUser(
                id: id,
                name: name,
                email: email
            )
            
            if let index = users.firstIndex(where: { $0.id == id }) {
                users[index] = updatedUser
            }
            
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
        
        isLoading = false
    }
    
    /// Deletes a user
    func deleteUser(id: String) async -> Bool {
        isLoading = true
        errorMessage = nil
        
        do {
            try await apiService.deleteUser(id: id)
            users.removeAll { $0.id == id }
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
        
        isLoading = false
    }
    
    /// Clears error message
    func clearError() {
        errorMessage = nil
    }
    
    // MARK: - Private Methods
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
}

// MARK: - Usage Examples

/*
 
 // Example 1: Basic usage in a View
 struct UserListView: View {
     @StateObject private var viewModel = UserViewModel()
     
     var body: some View {
         NavigationView {
             Group {
                 if viewModel.isLoading {
                     ProgressView("Loading users...")
                 } else if let errorMessage = viewModel.errorMessage {
                     VStack {
                         Text("Error")
                             .font(.headline)
                         Text(errorMessage)
                             .foregroundColor(.red)
                         Button("Retry") {
                             Task {
                                 await viewModel.fetchUsers()
                             }
                         }
                     }
                 } else if viewModel.hasUsers {
                     List(viewModel.filteredUsers) { user in
                         VStack(alignment: .leading) {
                             Text(user.name)
                                 .font(.headline)
                             Text(user.email)
                                 .font(.caption)
                                 .foregroundColor(.secondary)
                         }
                     }
                     .searchable(text: $viewModel.searchText)
                 } else {
                     Text("No users found")
                         .foregroundColor(.secondary)
                 }
             }
             .navigationTitle("Users")
             .toolbar {
                 ToolbarItem(placement: .navigationBarTrailing) {
                     Button("Refresh") {
                         Task {
                             await viewModel.fetchUsers()
                         }
                     }
                 }
             }
         }
         .task {
             await viewModel.fetchUsers()
         }
     }
 }
 
 // Example 2: Creating a new user
 struct CreateUserView: View {
     @StateObject private var viewModel = UserViewModel()
     @State private var name = ""
     @State private var email = ""
     @Environment(\.dismiss) private var dismiss
     
     var body: some View {
         Form {
             Section("User Information") {
                 TextField("Name", text: $name)
                 TextField("Email", text: $email)
                     .textInputAutocapitalization(.never)
                     .keyboardType(.emailAddress)
             }
             
             if let errorMessage = viewModel.errorMessage {
                 Section {
                     Text(errorMessage)
                         .foregroundColor(.red)
                 }
             }
             
             Section {
                 Button("Create User") {
                     Task {
                         let success = await viewModel.createUser(
                             name: name,
                             email: email
                         )
                         if success {
                             dismiss()
                         }
                     }
                 }
                 .disabled(name.isEmpty || email.isEmpty || viewModel.isLoading)
             }
         }
         .navigationTitle("New User")
     }
 }
 
 // Example 3: Testing with mock service
 let mockService = MockAPIService()
 mockService.mockUsers = [
     User(id: "1", name: "Test User", email: "test@example.com")
 ]
 let viewModel = UserViewModel(apiService: mockService)
 
 Task {
     await viewModel.fetchUsers()
     print("Users: \(viewModel.users)")
 }
 
 */
