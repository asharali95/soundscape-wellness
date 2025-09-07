//
//  ProfileView.swift
//  test1
//
//  Created by Macbook on 06/09/2025.
//

import SwiftUI

struct ProfileView: View {
    @StateObject private var viewModel: ProfileViewModel
    @State private var showingDeleteAlert = false
    
    init(viewModel: ProfileViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        NavigationView {
            VStack {
                if viewModel.hasUser {
                    profileContentView
                } else {
                    emptyStateView
                }
            }
            .navigationTitle("Profile")
            .toolbar {
                if viewModel.hasUser {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        if viewModel.isEditing {
                            HStack {
                                Button("Cancel") {
                                    viewModel.cancelEditing()
                                }
                                
                                Button("Save") {
                                    Task {
                                        await viewModel.saveChanges()
                                    }
                                }
                                .disabled(!viewModel.canSave)
                            }
                        } else {
                            Button("Edit") {
                                viewModel.startEditing()
                            }
                        }
                    }
                }
            }
            .loadingOverlay(isLoading: viewModel.isLoading)
            .errorAlert(errorMessage: .constant(viewModel.errorMessage))
            .task {
                await viewModel.loadUser()
            }
            .alert("Delete User", isPresented: $showingDeleteAlert) {
                Button("Delete", role: .destructive) {
                    // Handle delete
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Are you sure you want to delete this user? This action cannot be undone.")
            }
        }
    }
    
    // MARK: - Views
    private var profileContentView: some View {
        ScrollView {
            VStack(spacing: 24) {
                profileHeaderView
                profileDetailsView
                Spacer(minLength: 100)
            }
            .padding()
        }
    }
    
    private var profileHeaderView: some View {
        VStack(spacing: 16) {
            Image(systemName: viewModel.user?.avatar ?? "person.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.blue)
                .frame(width: 100, height: 100)
                .background(Color.blue.opacity(0.1))
                .clipShape(Circle())
            
            if viewModel.isEditing {
                VStack(spacing: 12) {
                    TextField("Name", text: Binding(
                        get: { viewModel.editedName },
                        set: { viewModel.updateEditedName($0) }
                    ))
                    .textFieldStyle(.roundedBorder)
                    
                    TextField("Email", text: Binding(
                        get: { viewModel.editedEmail },
                        set: { viewModel.updateEditedEmail($0) }
                    ))
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                }
                .padding(.horizontal)
            } else {
                VStack(spacing: 4) {
                    Text(viewModel.user?.name ?? "")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text(viewModel.user?.email ?? "")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
    
    private var profileDetailsView: some View {
        VStack(spacing: 16) {
            ProfileDetailRow(
                title: "User ID",
                value: viewModel.user?.id.uuidString ?? "",
                icon: "person.badge.key"
            )
            
            ProfileDetailRow(
                title: "Created",
                value: viewModel.user?.createdAt.formatted() ?? "",
                icon: "calendar"
            )
            
            ProfileDetailRow(
                title: "Time Ago",
                value: viewModel.user?.createdAt.timeAgo() ?? "",
                icon: "clock"
            )
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.circle")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("User Not Found")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("The requested user could not be found")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

// MARK: - Profile Detail Row
struct ProfileDetailRow: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            
            Spacer()
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Preview
#Preview {
    ProfileView(
        viewModel: ProfileViewModel(
            repository: MockUserRepository(),
            userId: User.sampleUsers.first!.id
        )
    )
}
