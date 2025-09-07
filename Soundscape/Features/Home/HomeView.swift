//
//  HomeView.swift
//  test1
//
//  Created by Macbook on 06/09/2025.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel: HomeViewModel
    @State private var showingAddUser = false
    @State private var newUserName = ""
    @State private var newUserEmail = ""
    
    init(viewModel: HomeViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        NavigationView {
            VStack {
                if viewModel.isEmpty {
                    emptyStateView
                } else {
                    usersListView
                }
            }
            .navigationTitle("Users")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add User") {
                        showingAddUser = true
                    }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Refresh") {
                        Task {
                            await viewModel.refreshUsers()
                        }
                    }
                }
            }
            .loadingOverlay(isLoading: viewModel.isLoading)
            .errorAlert(errorMessage: .constant(viewModel.errorMessage))
            .task {
                await viewModel.loadUsers()
            }
            .sheet(isPresented: $showingAddUser) {
                addUserSheet
            }
        }
    }
    
    // MARK: - Views
    private var usersListView: some View {
        List {
            ForEach(viewModel.users) { user in
                UserRowView(user: user)
            }
            .onDelete(perform: deleteUser)
        }
        .refreshable {
            await viewModel.refreshUsers()
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.3")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("No Users Yet")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Tap the + button to add your first user")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button("Add User") {
                showingAddUser = true
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
    
    private var addUserSheet: some View {
        NavigationView {
            VStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Name")
                        .font(.headline)
                    TextField("Enter name", text: $newUserName)
                        .textFieldStyle(.roundedBorder)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Email")
                        .font(.headline)
                    TextField("Enter email", text: $newUserEmail)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Add User")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        showingAddUser = false
                        resetForm()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        Task {
                            await viewModel.createUser(name: newUserName, email: newUserEmail)
                            if !viewModel.hasError {
                                showingAddUser = false
                                resetForm()
                            }
                        }
                    }
                    .disabled(newUserName.trimmed.isEmpty || !newUserEmail.isValidEmail)
                }
            }
        }
    }
    
    // MARK: - Actions
    private func deleteUser(at indexSet: IndexSet) {
        Task {
            await viewModel.deleteUser(at: indexSet)
        }
    }
    
    private func resetForm() {
        newUserName = ""
        newUserEmail = ""
    }
}

// MARK: - User Row View
struct UserRowView: View {
    let user: User
    
    var body: some View {
        HStack {
            Image(systemName: user.avatar ?? "person.circle.fill")
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 40, height: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(user.name)
                    .font(.headline)
                
                Text(user.email)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("Created")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Text(user.createdAt.timeAgo())
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Preview
#Preview {
    HomeView(
        viewModel: HomeViewModel(
            repository: MockUserRepository()
        )
    )
}
