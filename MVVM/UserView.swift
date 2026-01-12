import SwiftUI

/// User list view demonstrating MVVM pattern
/// Shows how View observes ViewModel and reacts to state changes

struct UserView: View {
    
    // MARK: - Properties
    
    @StateObject private var viewModel = UserViewModel()
    @State private var showingCreateUser = false
    
    // MARK: - Body
    
    var body: some View {
        NavigationView {
            ZStack {
                // Main Content
                mainContent
                
                // Loading Overlay
                if viewModel.isLoading {
                    LoadingView(message: "Loading users...")
                        .background(Color.black.opacity(0.3))
                }
            }
            .navigationTitle("Users")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingCreateUser = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreateUser) {
                CreateUserView(viewModel: viewModel)
            }
            .alert(
                "Error",
                isPresented: .constant(viewModel.errorMessage != nil),
                presenting: viewModel.errorMessage
            ) { _ in
                Button("OK") {
                    viewModel.clearError()
                }
                Button("Retry") {
                    Task {
                        await viewModel.fetchUsers()
                    }
                }
            } message: { errorMessage in
                Text(errorMessage)
            }
        }
        .task {
            await viewModel.fetchUsers()
        }
    }
    
    // MARK: - Main Content
    
    @ViewBuilder
    private var mainContent: some View {
        if viewModel.hasUsers {
            userListView
        } else if !viewModel.isLoading {
            emptyStateView
        }
    }
    
    private var userListView: some View {
        List {
            ForEach(viewModel.filteredUsers) { user in
                UserRowView(user: user)
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            Task {
                                await viewModel.deleteUser(id: user.id)
                            }
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
            }
        }
        .searchable(
            text: $viewModel.searchText,
            prompt: "Search users..."
        )
        .refreshable {
            await viewModel.fetchUsers()
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.crop.circle.badge.questionmark")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("No Users")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Get started by creating your first user")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button(action: { showingCreateUser = true }) {
                Label("Create User", systemImage: "plus.circle.fill")
                    .font(.headline)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

// MARK: - User Row View

struct UserRowView: View {
    
    let user: User
    
    var body: some View {
        HStack(spacing: 12) {
            // Avatar
            Circle()
                .fill(Color.blue.opacity(0.2))
                .frame(width: 50, height: 50)
                .overlay(
                    Text(user.name.prefix(1).uppercased())
                        .font(.headline)
                        .foregroundColor(.blue)
                )
            
            // User Info
            VStack(alignment: .leading, spacing: 4) {
                Text(user.name)
                    .font(.headline)
                
                Text(user.email)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Chevron
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Create User View

struct CreateUserView: View {
    
    @ObservedObject var viewModel: UserViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var email = ""
    @FocusState private var focusedField: Field?
    
    enum Field {
        case name, email
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("User Information") {
                    TextField("Name", text: $name)
                        .focused($focusedField, equals: .name)
                        .textInputAutocapitalization(.words)
                    
                    TextField("Email", text: $email)
                        .focused($focusedField, equals: .email)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                }
                
                if let errorMessage = viewModel.errorMessage {
                    Section {
                        HStack {
                            Image(systemName: "exclamationmark.triangle")
                                .foregroundColor(.red)
                            Text(errorMessage)
                                .foregroundColor(.red)
                                .font(.caption)
                        }
                    }
                }
            }
            .navigationTitle("New User")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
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
            .onAppear {
                focusedField = .name
            }
        }
    }
}

// MARK: - Preview

struct UserView_Previews: PreviewProvider {
    static var previews: some View {
        // Preview with mock data
        let mockService = MockAPIService()
        mockService.mockUsers = [
            User(id: "1", name: "John Doe", email: "john@example.com"),
            User(id: "2", name: "Jane Smith", email: "jane@example.com"),
            User(id: "3", name: "Bob Johnson", email: "bob@example.com")
        ]
        
        let viewModel = UserViewModel(apiService: mockService)
        
        return UserView()
            .environmentObject(viewModel)
    }
}
