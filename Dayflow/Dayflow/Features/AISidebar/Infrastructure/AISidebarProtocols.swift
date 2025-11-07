//
//  AISidebarProtocols.swift
//  Dayflow
//
//  Protocol definitions for the AI Sidebar feature to enable dependency injection and testing.
//

import Foundation

// MARK: - Context Providing Protocol

/// Protocol for providing context data to the AI Sidebar feature
public protocol AISidebarContextProviding {
    /// Returns the current user activity context
    func getCurrentActivityContext() async throws -> AISidebarActivityContext
    
    /// Returns historical activity data for the specified time range
    func getHistoricalActivity(from startDate: Date, to endDate: Date) async throws -> [AISidebarActivityItem]
    
    /// Returns user preferences and settings relevant to AI suggestions
    func getUserPreferences() async -> AISidebarUserPreferences
}

// MARK: - Suggestion Generation Protocol

/// Protocol for generating AI-powered suggestions
public protocol AISidebarSuggestionGenerating {
    /// Generates suggestions based on the provided context
    func generateSuggestions(
        for context: AISidebarActivityContext,
        history: [AISidebarActivityItem],
        preferences: AISidebarUserPreferences
    ) async throws -> [AISidebarSuggestion]
    
    /// Generates contextual suggestions for a specific activity
    func generateContextualSuggestions(for activity: AISidebarActivityItem) async throws -> [AISidebarSuggestion]
}

// MARK: - Data Models

/// Represents the current activity context
public struct AISidebarActivityContext {
    public let currentApplication: String?
    public let currentWebsite: String?
    public let currentActivity: String?
    public let startTime: Date
    public let duration: TimeInterval
    public let isActive: Bool
    
    public init(
        currentApplication: String? = nil,
        currentWebsite: String? = nil,
        currentActivity: String? = nil,
        startTime: Date = Date(),
        duration: TimeInterval = 0,
        isActive: Bool = true
    ) {
        self.currentApplication = currentApplication
        self.currentWebsite = currentWebsite
        self.currentActivity = currentActivity
        self.startTime = startTime
        self.duration = duration
        self.isActive = isActive
    }
}

/// Represents a historical activity item
public struct AISidebarActivityItem {
    public let id: String
    public let title: String
    public let category: String
    public let startTime: Date
    public let endTime: Date
    public let applications: [String]
    public let websites: [String]
    public let summary: String
    
    public init(
        id: String,
        title: String,
        category: String,
        startTime: Date,
        endTime: Date,
        applications: [String] = [],
        websites: [String] = [],
        summary: String = ""
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.startTime = startTime
        self.endTime = endTime
        self.applications = applications
        self.websites = websites
        self.summary = summary
    }
}

/// Represents user preferences for AI suggestions
public struct AISidebarUserPreferences {
    public let preferredCategories: [String]
    public let suggestionFrequency: AISidebarSuggestionFrequency
    public let maxSuggestionsPerSession: Int
    public let enableContextualSuggestions: Bool
    public let enableProactiveSuggestions: Bool
    
    public init(
        preferredCategories: [String] = [],
        suggestionFrequency: AISidebarSuggestionFrequency = .medium,
        maxSuggestionsPerSession: Int = 5,
        enableContextualSuggestions: Bool = true,
        enableProactiveSuggestions: Bool = false
    ) {
        self.preferredCategories = preferredCategories
        self.suggestionFrequency = suggestionFrequency
        self.maxSuggestionsPerSession = maxSuggestionsPerSession
        self.enableContextualSuggestions = enableContextualSuggestions
        self.enableProactiveSuggestions = enableProactiveSuggestions
    }
}

/// Frequency settings for AI suggestions
public enum AISidebarSuggestionFrequency: String, CaseIterable, Codable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    
    public var displayName: String {
        switch self {
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        }
    }
}

/// Represents an AI-generated suggestion
public struct AISidebarSuggestion {
    public let id: String
    public let title: String
    public let description: String
    public let type: AISidebarSuggestionType
    public let priority: AISidebarSuggestionPriority
    public let category: String?
    public let actionUrl: String?
    public let timestamp: Date
    public let isRead: Bool
    
    public init(
        id: String = UUID().uuidString,
        title: String,
        description: String,
        type: AISidebarSuggestionType,
        priority: AISidebarSuggestionPriority,
        category: String? = nil,
        actionUrl: String? = nil,
        timestamp: Date = Date(),
        isRead: Bool = false
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.type = type
        self.priority = priority
        self.category = category
        self.actionUrl = actionUrl
        self.timestamp = timestamp
        self.isRead = isRead
    }
}

/// Types of AI suggestions
public enum AISidebarSuggestionType: String, CaseIterable, Codable {
    case productivity = "productivity"
    case break = "break"
    case focus = "focus"
    case organization = "organization"
    case insight = "insight"
    
    public var displayName: String {
        switch self {
        case .productivity: return "Productivity"
        case .break: return "Break"
        case .focus: return "Focus"
        case .organization: return "Organization"
        case .insight: return "Insight"
        }
    }
}

/// Priority levels for AI suggestions
public enum AISidebarSuggestionPriority: String, CaseIterable, Codable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    
    public var displayName: String {
        switch self {
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        }
    }
}