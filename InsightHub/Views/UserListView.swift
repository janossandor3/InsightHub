//
//  UserListView.swift
//  InsightHub
//
//  Created by Jani on 12/10/25.
//

import SwiftUI

// MARK: - User List View
/// User lista képernyő
/// **Navigation:** DashboardView → UserListView
/// **Pattern:** async let párhuzamos fetch példa
struct UserListView: View {
    
    // MARK: - ViewModel
    @StateObject private var viewModel = UserListViewModel()
    
    // MARK: - Body
    var body: some View {
        Group {
            if viewModel.isLoading && !viewModel.hasUsers {
                // Loading state
                loadingView
            } else if let error = viewModel.errorMessage, !viewModel.hasUsers {
                // Error state
                errorView(message: error)
            } else if viewModel.hasUsers {
                // Success state
                userListContent
            } else {
                // Empty state
                emptyStateView
            }
        }
        .navigationTitle("Felhasználók")
        .navigationBarTitleDisplayMode(.large)
        .refreshable {
            await viewModel.refresh()
        }
        .sheet(item: Binding(
            get: { viewModel.selectedUserDetail },
            set: { _ in viewModel.clearSelectedUser() }
        )) { detail in
            UserDetailSheet(detail: detail)
        }
    }
    
    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
            
            Text("Felhasználók betöltése...")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Error View
    private func errorView(message: String) -> some View {
        VStack(spacing: 20) {
            Image(systemName: "person.crop.circle.badge.exclamationmark")
                .font(.system(size: 60))
                .foregroundStyle(.red)
            
            Text("Hiba történt")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button {
                Task {
                    await viewModel.refresh()
                }
            } label: {
                Label("Újrapróbálás", systemImage: "arrow.clockwise")
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
    
    // MARK: - Empty State View
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.3")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            
            Text("Nincs felhasználó")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Jelenleg nincs megjeleníthető felhasználó")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
    }
    
    // MARK: - User List Content
    private var userListContent: some View {
        List(viewModel.users) { user in
            Button {
                Task {
                    // async let pattern trigger!
                    await viewModel.loadUserDetail(user: user)
                }
            } label: {
                UserRowView(user: user)
            }
            .buttonStyle(.plain)
        }
        .listStyle(.insetGrouped)
    }
}

// MARK: - User Row View
/// Egyetlen user sor a listában
private struct UserRowView: View {
    let user: User
    
    var body: some View {
        HStack(spacing: 12) {
            // Avatar
            Circle()
                .fill(.blue.gradient)
                .frame(width: 50, height: 50)
                .overlay {
                    Text(user.initials)
                        .font(.headline)
                        .foregroundStyle(.white)
                }
            
            // User info
            VStack(alignment: .leading, spacing: 4) {
                Text(user.name)
                    .font(.headline)
                
                Text(user.email)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                if let city = user.city {
                    HStack(spacing: 4) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.caption2)
                        Text(city)
                            .font(.caption2)
                    }
                    .foregroundStyle(.tertiary)
                }
            }
            
            Spacer()
            
            // Company badge
            if let company = user.company {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(company)
                        .font(.caption2)
                        .foregroundStyle(.blue)
                        .lineLimit(1)
                    
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - User Detail Sheet
/// User részletes adatai sheet-ben
/// **async let eredménye jelenik itt meg**
private struct UserDetailSheet: View {
    let detail: UserDetailInfo
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    headerSection
                    
                    // Stats
                    statsSection
                    
                    // Activity
                    activitySection
                    
                    // Contact
                    contactSection
                }
                .padding()
            }
            .navigationTitle("Részletek")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Bezár") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 12) {
            // Avatar
            Circle()
                .fill(.blue.gradient)
                .frame(width: 80, height: 80)
                .overlay {
                    Text(detail.user.initials)
                        .font(.largeTitle)
                        .foregroundStyle(.white)
                }
            
            Text(detail.user.name)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(detail.user.email)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Stats Section (async let fetch results!)
    private var statsSection: some View {
        VStack(spacing: 0) {
            Text("Statisztikák")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 12)
            
            HStack(spacing: 12) {
                // Posts
                statCard(
                    title: "Post-ok",
                    value: "\(detail.postCount)",
                    icon: "doc.text.fill",
                    color: .blue
                )
                
                // Comments
                statCard(
                    title: "Kommentek",
                    value: "\(detail.commentCount)",
                    icon: "bubble.left.fill",
                    color: .green
                )
            }
        }
    }
    
    private func statCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            
            Text(value)
                .font(.title)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    // MARK: - Activity Section (async let fetch result!)
    private var activitySection: some View {
        VStack(spacing: 12) {
            Text("Aktivitás")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 4) {
                        Text(detail.activityEmoji)
                        Text(detail.activityLevel)
                            .font(.headline)
                    }
                    
                    Text("Aktivitási szint")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                Text(String(format: "%.1f%%", detail.activityScore))
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundStyle(.blue)
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
        }
    }
    
    // MARK: - Contact Section
    private var contactSection: some View {
        VStack(spacing: 12) {
            Text("Kapcsolat")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            if let phone = detail.user.phone {
                contactRow(icon: "phone.fill", title: "Telefon", value: phone)
            }
            
            if let city = detail.user.city {
                contactRow(icon: "mappin.circle.fill", title: "Város", value: city)
            }
            
            if let company = detail.user.company {
                contactRow(icon: "building.2.fill", title: "Cég", value: company)
            }
        }
    }
    
    private func contactRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.blue)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.subheadline)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

// MARK: - Architecture Notes
/*
 🎯 UserListView + async let Pattern:
 
 1️⃣  User Interaction Flow:
 
 User taps on row
        ↓
 Button action: Task { await viewModel.loadUserDetail() }
        ↓
 UserListViewModel.loadUserDetail()
        ↓
 async let: 3 API call párhuzamosan
        ↓
 UserDetailInfo aggregált
        ↓
 selectedUserDetail = detail (@Published)
        ↓
 SwiftUI re-render
        ↓
 .sheet(item: selectedUserDetail) trigger
        ↓
 UserDetailSheet megjelenik
 
 
 2️⃣  Sheet Binding Pattern:
 
 .sheet(item: Binding(
     get: { viewModel.selectedUserDetail },
     set: { _ in viewModel.clearSelectedUser() }
 ))
 
 Miért?
 - get: selectedUserDetail változás → sheet megjelenik
 - set: Sheet dismiss → clearSelectedUser() hívás
 - Automatic cleanup
 
 
 3️⃣  Loading Indicators:
 
 A) List loading:
    - viewModel.isLoading
    - Teljes képernyő ProgressView
 
 B) Detail loading:
    - viewModel.isLoadingDetail
    - Sheet megjelenés előtt indikátor
 
 
 4️⃣  Error Handling:
 
 - viewModel.errorMessage
 - Alert vagy Error View
 - Retry button
 
 
 💡 async let Demonstráció:
 
 Ez a view tökéletes példa az async let használatára:
 - 3 független API endpoint
 - Párhuzamos fetch
 - Aggregált eredmény
 - Gyors UX (2.5x gyorsabb)
 */

// MARK: - Previews
#Preview("User List") {
    NavigationStack {
        UserListView()
    }
}

#Preview("User Detail Sheet") {
    UserDetailSheet(detail: .preview)
}
