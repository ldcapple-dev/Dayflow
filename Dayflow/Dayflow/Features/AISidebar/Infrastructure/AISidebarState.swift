//
//  AISidebarState.swift
//  Dayflow
//
//  State management for the AI Sidebar feature.
//

import Foundation

// MARK: - Main State Model

/// Represents the overall state of the AI Sidebar
public struct AISidebarState {
    public var suggestions: [AISidebarSuggestion]
    public var isLoading: Bool
    public var error: AISidebarError?
    public var configuration: AISidebarConfiguration
    public var uiState: AISidebarUIState
    
    public init(
        suggestions: [AISidebarSuggestion] = [],
        isLoading: Bool = false,
        error: AISidebarError? = nil,
        configuration: AISidebarConfiguration = AISidebarConfiguration(),
        uiState: AISidebarUIState = AISidebarUIState()
    ) {
        self.suggestions = suggestions
        self.isLoading = isLoading
        self.error = error
        self.configuration = configuration
        self.uiState = uiState
    }
}

// MARK: - Configuration

/// Configuration options for the AI Sidebar
public struct AISidebarConfiguration {
    public var maxSuggestions: Int
    public var refreshInterval: TimeInterval
    public var enableAutoRefresh: Bool
    public var showUnreadOnly: Bool
    public var sortByPriority: Bool
    
    public init(
        maxSuggestions: Int = 10,
        refreshInterval: TimeInterval = 300, // 5 minutes
        enableAutoRefresh: Bool = false,
        showUnreadOnly: Bool = false,
        sortByPriority: Bool = true
    ) {
        self.maxSuggestions = maxSuggestions
        self.refreshInterval = refreshInterval
        self.enableAutoRefresh = enableAutoRefresh
        self.showUnreadOnly = showUnreadOnly
        self.sortByPriority = sortByPriority
    }
}

// MARK: - UI State

/// Represents the UI-specific state of the AI Sidebar
public struct AISidebarUIState {
    public var isExpanded: Bool
    public var selectedSuggestionId: String?
    public var searchText: String
    public var selectedFilter: AISidebarSuggestionType?
    public var selectedPriority: AISidebarSuggestionPriority?
    
    public init(
        isExpanded: Bool = true,
        selectedSuggestionId: String? = nil,
        searchText: String = "",
        selectedFilter: AISidebarSuggestionType? = nil,
        selectedPriority: AISidebarSuggestionPriority? = nil
    ) {
        self.isExpanded = isExpanded
        self.selectedSuggestionId = selectedSuggestionId
        self.searchText = searchText
        self.selectedFilter = selectedFilter
        self.selectedPriority = selectedPriority
    }
}

// MARK: - Error Types

/// Error types specific to the AI Sidebar feature
public enum AISidebarError: LocalizedError, Equatable {
    case contextUnavailable
    case suggestionGenerationFailed(String)
    case networkError(String)
    case configurationError(String)
    case unknownError(String)
    
    public var errorDescription: String? {
        switch self {
        case .contextUnavailable:
            return "Unable to retrieve current activity context"
        case .suggestionGenerationFailed(let message):
            return "Failed to generate suggestions: \(message)"
        case .networkError(let message):
            return "Network error: \(message)"
        case .configurationError(let message):
            return "Configuration error: \(message)"
        case .unknownError(let message):
            return "An unexpected error occurred: \(message)"
        }
    }
    
    public static func == (lhs: AISidebarError, rhs: AISidebarError) -> Bool {
        switch (lhs, rhs) {
        case (.contextUnavailable, .contextUnavailable):
            return true
        case (.suggestionGenerationFailed(let lhsMessage), .suggestionGenerationFailed(let rhsMessage)):
            return lhsMessage == rhsMessage
        case (.networkError(let lhsMessage), .networkError(let rhsMessage)):
            return lhsMessage == rhsMessage
        case (.configurationError(let lhsMessage), .configurationError(let rhsMessage)):
            return lhsMessage == rhsMessage
        case (.unknownError(let lhsMessage), .unknownError(let rhsMessage)):
            return lhsMessage == rhsMessage
        default:
            return false
        }
    }
}

// MARK: - State Extensions

extension AISidebarState {
    
    /// Returns filtered suggestions based on current UI state
    public var filteredSuggestions: [AISidebarSuggestion] {
        var filtered = suggestions
        
        // Filter by read status if enabled
        if configuration.showUnreadOnly {
            filtered = filtered.filter { !$0.isRead }
        }
        
        // Filter by search text
        if !uiState.searchText.isEmpty {
            filtered = filtered.filter { suggestion in
                suggestion.title.localizedCaseInsensitiveContains(uiState.searchText) ||
                suggestion.description.localizedCaseInsensitiveContains(uiState.searchText)
            }
        }
        
        // Filter by type
        if let filter = uiState.selectedFilter {
            filtered = filtered.filter { $0.type == filter }
        }
        
        // Filter by priority
        if let priority = uiState.selectedPriority {
            filtered = filtered.filter { $0.priority == priority }
        }
        
        // Sort by priority if enabled
        if configuration.sortByPriority {
            filtered.sort { lhs, rhs in
                if lhs.priority != rhs.priority {
                    return lhs.priority.rawValue < rhs.priority.rawValue
                }
                return lhs.timestamp > rhs.timestamp
            }
        }
        
        // Apply max suggestions limit
        if filtered.count > configuration.maxSuggestions {
            filtered = Array(filtered.prefix(configuration.maxSuggestions))
        }
        
        return filtered
    }
    
    /// Returns unread suggestions count
    public var unreadCount: Int {
        suggestions.filter { !$0.isRead }.count
    }
    
    /// Returns whether the sidebar has any content to show
    public var hasContent: Bool {
        !suggestions.isEmpty || !isLoading || error != nil
    }
}