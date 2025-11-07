//
//  AISidebarViewModel.swift
//  Dayflow
//
//  ViewModel for the AI Sidebar feature.
//

import Foundation
import SwiftUI

// MARK: - Main ViewModel

@MainActor
public final class AISidebarViewModel: ObservableObject {
    
    // MARK: - Dependencies
    
    private let contextProvider: any AISidebarContextProviding
    private let suggestionGenerator: any AISidebarSuggestionGenerating
    
    // MARK: - Published State
    
    @Published public private(set) var state: AISidebarState
    
    // MARK: - Timer for Auto-refresh
    
    private var refreshTimer: Timer?
    
    // MARK: - Initialization
    
    public init(
        contextProvider: any AISidebarContextProviding,
        suggestionGenerator: any AISidebarSuggestionGenerating,
        initialState: AISidebarState = AISidebarState()
    ) {
        self.contextProvider = contextProvider
        self.suggestionGenerator = suggestionGenerator
        self.state = initialState
        
        setupAutoRefresh()
    }
    
    deinit {
        refreshTimer?.invalidate()
    }
    
    // MARK: - Public Methods
    
    /// Loads initial data and generates suggestions
    public func loadInitialData() async {
        state.isLoading = true
        state.error = nil
        
        do {
            let (context, history, preferences) = try await loadAllData()
            let suggestions = try await suggestionGenerator.generateSuggestions(
                for: context,
                history: history,
                preferences: preferences
            )
            
            state.suggestions = suggestions
            state.isLoading = false
            
        } catch {
            state.error = AISidebarError.unknownError(error.localizedDescription)
            state.isLoading = false
        }
    }
    
    /// Refreshes suggestions with current data
    public func refreshSuggestions() async {
        guard !state.isLoading else { return }
        
        state.isLoading = true
        state.error = nil
        
        do {
            let (context, history, preferences) = try await loadAllData()
            let suggestions = try await suggestionGenerator.generateSuggestions(
                for: context,
                history: history,
                preferences: preferences
            )
            
            // Merge with existing suggestions, avoiding duplicates
            let existingIds = Set(state.suggestions.map { $0.id })
            let newSuggestions = suggestions.filter { !existingIds.contains($0.id) }
            
            state.suggestions = newSuggestions + state.suggestions
            state.isLoading = false
            
        } catch {
            state.error = AISidebarError.suggestionGenerationFailed(error.localizedDescription)
            state.isLoading = false
        }
    }
    
    /// Generates contextual suggestions for a specific activity
    public func generateContextualSuggestions(for activity: AISidebarActivityItem) async {
        do {
            let suggestions = try await suggestionGenerator.generateContextualSuggestions(for: activity)
            
            // Add to existing suggestions
            state.suggestions.append(contentsOf: suggestions)
            
        } catch {
            state.error = AISidebarError.suggestionGenerationFailed(error.localizedDescription)
        }
    }
    
    /// Marks a suggestion as read
    public func markSuggestionAsRead(_ suggestionId: String) {
        if let index = state.suggestions.firstIndex(where: { $0.id == suggestionId }) {
            state.suggestions[index].isRead = true
        }
    }
    
    /// Removes a suggestion
    public func removeSuggestion(_ suggestionId: String) {
        state.suggestions.removeAll { $0.id == suggestionId }
        
        // Clear selection if it was the removed suggestion
        if state.uiState.selectedSuggestionId == suggestionId {
            state.uiState.selectedSuggestionId = nil
        }
    }
    
    /// Updates UI state
    public func updateUIState(_ update: (inout AISidebarUIState) -> Void) {
        update(&state.uiState)
    }
    
    /// Updates configuration
    public func updateConfiguration(_ update: (inout AISidebarConfiguration) -> Void) {
        update(&state.configuration)
        setupAutoRefresh() // Re-setup timer if auto-refresh settings changed
    }
    
    /// Clears all suggestions
    public func clearAllSuggestions() {
        state.suggestions.removeAll()
        state.uiState.selectedSuggestionId = nil
    }
    
    /// Clears all errors
    public func clearError() {
        state.error = nil
    }
    
    // MARK: - Private Methods
    
    private func loadAllData() async throws -> (
        context: AISidebarActivityContext,
        history: [AISidebarActivityItem],
        preferences: AISidebarUserPreferences
    ) {
        async let context = contextProvider.getCurrentActivityContext()
        async let history = getHistoricalActivity()
        async let preferences = contextProvider.getUserPreferences()
        
        return try await (context, history, preferences)
    }
    
    private func getHistoricalActivity() async throws -> [AISidebarActivityItem] {
        let calendar = Calendar.current
        let endDate = Date()
        let startDate = calendar.date(byAdding: .day, value: -7, to: endDate) ?? endDate
        
        return try await contextProvider.getHistoricalActivity(from: startDate, to: endDate)
    }
    
    private func setupAutoRefresh() {
        refreshTimer?.invalidate()
        
        guard state.configuration.enableAutoRefresh else { return }
        
        refreshTimer = Timer.scheduledTimer(withTimeInterval: state.configuration.refreshInterval, repeats: true) { [weak self] _ in
            Task { @MainActor in
                await self?.refreshSuggestions()
            }
        }
    }
}

// MARK: - Convenience Methods

extension AISidebarViewModel {
    
    /// Returns the currently selected suggestion
    public var selectedSuggestion: AISidebarSuggestion? {
        guard let selectedId = state.uiState.selectedSuggestionId else { return nil }
        return state.suggestions.first { $0.id == selectedId }
    }
    
    /// Returns suggestions filtered by current UI state
    public var filteredSuggestions: [AISidebarSuggestion] {
        state.filteredSuggestions
    }
    
    /// Returns the count of unread suggestions
    public var unreadCount: Int {
        state.unreadCount
    }
    
    /// Returns whether the sidebar has content to display
    public var hasContent: Bool {
        state.hasContent
    }
}

// MARK: - Mock ViewModel for Testing

/// A mock version of AISidebarViewModel that returns predefined data for testing
public final class MockAISidebarViewModel: AISidebarViewModel {
    
    public init() {
        let mockContext = DefaultAISidebarContextProvider()
        let mockGenerator = DefaultAISidebarSuggestionGenerator()
        
        // Create initial state with mock data
        let initialState = AISidebarState(
            suggestions: [
                AISidebarSuggestion(
                    title: "Mock Suggestion 1",
                    description: "This is a mock suggestion for testing purposes.",
                    type: .productivity,
                    priority: .high
                ),
                AISidebarSuggestion(
                    title: "Mock Suggestion 2",
                    description: "Another mock suggestion.",
                    type: .break,
                    priority: .medium
                )
            ]
        )
        
        super.init(
            contextProvider: mockContext,
            suggestionGenerator: mockGenerator,
            initialState: initialState
        )
    }
}