//
//  AISidebarView.swift
//  Dayflow
//
//  Main UI view for the AI Sidebar feature.
//

import SwiftUI

// MARK: - Main Sidebar View

public struct AISidebarView: View {
    
    @StateObject private var viewModel: AISidebarViewModel
    
    public init(viewModel: AISidebarViewModel) {
        self._viewModel = StateObject(wrappedValue: viewModel)
    }
    
    public var body: some View {
        VStack(spacing: 0) {
            // Header
            headerView
            
            Divider()
            
            // Content
            if viewModel.isLoading {
                loadingView
            } else if let error = viewModel.state.error {
                errorView(error)
            } else if viewModel.filteredSuggestions.isEmpty {
                emptyStateView
            } else {
                suggestionsList
            }
            
            Divider()
            
            // Footer
            footerView
        }
        .frame(minWidth: 280, maxWidth: 320)
        .background(Color(NSColor.windowBackgroundColor))
        .onAppear {
            Task {
                await viewModel.loadInitialData()
            }
        }
    }
    
    // MARK: - Header View
    
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("AI Assistant")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text("\(viewModel.unreadCount) new suggestions")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Refresh button
            Button(action: {
                Task {
                    await viewModel.refreshSuggestions()
                }
            }) {
                Image(systemName: "arrow.clockwise")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .buttonStyle(BorderlessButtonStyle())
            .help("Refresh suggestions")
            
            // Settings button
            Button(action: {
                viewModel.updateUIState { uiState in
                    uiState.isExpanded.toggle()
                }
            }) {
                Image(systemName: viewModel.state.uiState.isExpanded ? "chevron.up" : "chevron.down")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .buttonStyle(BorderlessButtonStyle())
            .help("Toggle sidebar")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }
    
    // MARK: - Loading View
    
    private var loadingView: some View {
        VStack(spacing: 12) {
            ProgressView()
                .scaleEffect(0.8)
            
            Text("Generating suggestions...")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
    
    // MARK: - Error View
    
    private func errorView(_ error: AISidebarError) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.title2)
                .foregroundColor(.orange)
            
            Text("Unable to load suggestions")
                .font(.headline)
                .foregroundColor(.primary)
            
            Text(error.localizedDescription)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button("Retry") {
                Task {
                    await viewModel.refreshSuggestions()
                }
            }
            .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
    
    // MARK: - Empty State View
    
    private var emptyStateView: some View {
        VStack(spacing: 12) {
            Image(systemName: "lightbulb")
                .font(.title2)
                .foregroundColor(.yellow)
            
            Text("No suggestions yet")
                .font(.headline)
                .foregroundColor(.primary)
            
            Text("AI suggestions will appear here based on your activity")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button("Refresh") {
                Task {
                    await viewModel.refreshSuggestions()
                }
            }
            .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
    
    // MARK: - Suggestions List
    
    private var suggestionsList: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(viewModel.filteredSuggestions, id: \.id) { suggestion in
                    SuggestionRow(
                        suggestion: suggestion,
                        isSelected: viewModel.state.uiState.selectedSuggestionId == suggestion.id,
                        onTap: {
                            viewModel.updateUIState { uiState in
                                uiState.selectedSuggestionId = uiState.selectedSuggestionId == suggestion.id ? nil : suggestion.id
                            }
                            
                            // Mark as read when selected
                            if !suggestion.isRead {
                                viewModel.markSuggestionAsRead(suggestion.id)
                            }
                        },
                        onDismiss: {
                            viewModel.removeSuggestion(suggestion.id)
                        }
                    )
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
        }
    }
    
    // MARK: - Footer View
    
    private var footerView: some View {
        HStack {
            // Filter button
            Menu {
                Button("All Types") {
                    viewModel.updateUIState { uiState in
                        uiState.selectedFilter = nil
                    }
                }
                
                Divider()
                
                ForEach(AISidebarSuggestionType.allCases, id: \.self) { type in
                    Button(type.displayName) {
                        viewModel.updateUIState { uiState in
                            uiState.selectedFilter = uiState.selectedFilter == type ? nil : type
                        }
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "line.horizontal.3.decrease.circle")
                        .font(.caption)
                    Text("Filter")
                        .font(.caption)
                }
                .foregroundColor(.secondary)
            }
            .buttonStyle(BorderlessButtonStyle())
            .help("Filter suggestions")
            
            Spacer()
            
            // Clear all button
            Button("Clear All") {
                viewModel.clearAllSuggestions()
            }
            .font(.caption)
            .foregroundColor(.secondary)
            .buttonStyle(BorderlessButtonStyle())
            .help("Clear all suggestions")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }
}

// MARK: - Suggestion Row

struct SuggestionRow: View {
    let suggestion: AISidebarSuggestion
    let isSelected: Bool
    let onTap: () -> Void
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    // Title with unread indicator
                    HStack {
                        Text(suggestion.title)
                            .font(.subheadline)
                            .fontWeight(suggestion.isRead ? .regular : .semibold)
                            .foregroundColor(.primary)
                        
                        if !suggestion.isRead {
                            Circle()
                                .fill(Color.blue)
                                .frame(width: 6, height: 6)
                        }
                    }
                    
                    // Description
                    Text(suggestion.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(isSelected ? nil : 2)
                        .multilineTextAlignment(.leading)
                }
                
                Spacer()
                
                // Dismiss button
                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .buttonStyle(BorderlessButtonStyle())
                .help("Dismiss suggestion")
            }
            
            // Bottom row with type, priority, and timestamp
            HStack {
                // Type badge
                Text(suggestion.type.displayName)
                    .font(.caption2)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.blue.opacity(0.1))
                    .foregroundColor(.blue)
                    .cornerRadius(4)
                
                // Priority indicator
                HStack(spacing: 2) {
                    Circle()
                        .fill(priorityColor)
                        .frame(width: 4, height: 4)
                    Text(suggestion.priority.displayName)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Timestamp
                Text(formatTimestamp(suggestion.timestamp))
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isSelected ? Color.accentColor.opacity(0.1) : Color(NSColor.controlBackgroundColor))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 1)
                )
        )
        .onTapGesture {
            onTap()
        }
    }
    
    private var priorityColor: Color {
        switch suggestion.priority {
        case .high: return .red
        case .medium: return .orange
        case .low: return .green
        }
    }
    
    private func formatTimestamp(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

// MARK: - Preview

struct AISidebarView_Previews: PreviewProvider {
    static var previews: some View {
        AISidebarView(viewModel: MockAISidebarViewModel())
            .frame(width: 300, height: 500)
    }
}