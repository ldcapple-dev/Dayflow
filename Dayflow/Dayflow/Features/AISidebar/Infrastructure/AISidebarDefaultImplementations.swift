//
//  AISidebarDefaultImplementations.swift
//  Dayflow
//
//  Default implementations for AISidebar protocols.
//  These provide mock data and basic functionality for development and testing.
//

import Foundation

// MARK: - Default Context Provider

/// Default implementation of AISidebarContextProviding that returns mock data
public final class DefaultAISidebarContextProvider: AISidebarContextProviding {
    
    public init() {}
    
    public func getCurrentActivityContext() async throws -> AISidebarActivityContext {
        // Simulate some delay
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        return AISidebarActivityContext(
            currentApplication: "Xcode",
            currentWebsite: nil,
            currentActivity: "Code Development",
            startTime: Date().addingTimeInterval(-1800), // 30 minutes ago
            duration: 1800,
            isActive: true
        )
    }
    
    public func getHistoricalActivity(from startDate: Date, to endDate: Date) async throws -> [AISidebarActivityItem] {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 200_000_000) // 0.2 seconds
        
        // Generate mock historical data
        let calendar = Calendar.current
        var activities: [AISidebarActivityItem] = []
        
        // Generate activities for the past few days
        var currentDate = startDate
        while currentDate < endDate {
            for hour in 9...17 { // Work hours
                let activityStart = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: currentDate) ?? currentDate
                let activityEnd = calendar.date(byAdding: .minute, value: 60, to: activityStart) ?? activityStart
                
                let activity = AISidebarActivityItem(
                    id: UUID().uuidString,
                    title: "Work Session \(hour)",
                    category: hour <= 12 ? "Morning Work" : "Afternoon Work",
                    startTime: activityStart,
                    endTime: activityEnd,
                    applications: ["Xcode", "Safari", "Terminal"],
                    websites: ["github.com", "stackoverflow.com"],
                    summary: "Development work on AI Sidebar feature"
                )
                activities.append(activity)
            }
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }
        
        return activities
    }
    
    public func getUserPreferences() async -> AISidebarUserPreferences {
        // Simulate loading delay
        try await Task.sleep(nanoseconds: 50_000_000) // 0.05 seconds
        
        return AISidebarUserPreferences(
            preferredCategories: ["Work", "Development", "Productivity"],
            suggestionFrequency: .medium,
            maxSuggestionsPerSession: 5,
            enableContextualSuggestions: true,
            enableProactiveSuggestions: false
        )
    }
}

// MARK: - Default Suggestion Generator

/// Default implementation of AISidebarSuggestionGenerating that returns mock suggestions
public final class DefaultAISidebarSuggestionGenerator: AISidebarSuggestionGenerating {
    
    public init() {}
    
    public func generateSuggestions(
        for context: AISidebarActivityContext,
        history: [AISidebarActivityItem],
        preferences: AISidebarUserPreferences
    ) async throws -> [AISidebarSuggestion] {
        // Simulate AI processing delay
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        
        var suggestions: [AISidebarSuggestion] = []
        
        // Generate contextual suggestions based on current activity
        if let currentApp = context.currentApplication {
            if currentApp == "Xcode" {
                suggestions.append(AISidebarSuggestion(
                    title: "Take a coding break",
                    description: "You've been coding for \(Int(context.duration / 60)) minutes. Consider a 5-minute break to rest your eyes.",
                    type: .break,
                    priority: .medium
                ))
                
                suggestions.append(AISidebarSuggestion(
                    title: "Review your code",
                    description: "Good time to review recent changes before committing.",
                    type: .productivity,
                    priority: .low
                ))
            }
        }
        
        // Generate suggestions based on historical patterns
        let recentWorkSessions = history.filter { $0.category.contains("Work") }
        if recentWorkSessions.count > 3 {
            suggestions.append(AISidebarSuggestion(
                title: "Consistent work pattern detected",
                description: "You've been maintaining good work consistency. Keep it up!",
                type: .insight,
                priority: .low
            ))
        }
        
        // Add some general suggestions
        suggestions.append(AISidebarSuggestion(
            title: "Stay hydrated",
            description: "Remember to drink water during your work session.",
            type: .break,
            priority: .low
        ))
        
        // Limit based on preferences
        let maxSuggestions = preferences.maxSuggestionsPerSession
        if suggestions.count > maxSuggestions {
            suggestions = Array(suggestions.prefix(maxSuggestions))
        }
        
        return suggestions
    }
    
    public func generateContextualSuggestions(for activity: AISidebarActivityItem) async throws -> [AISidebarSuggestion] {
        // Simulate processing delay
        try await Task.sleep(nanoseconds: 300_000_000) // 0.3 seconds
        
        var suggestions: [AISidebarSuggestion] = []
        
        // Generate suggestions based on activity type
        switch activity.category {
        case "Morning Work":
            suggestions.append(AISidebarSuggestion(
                title: "Start with high-priority tasks",
                description: "Morning is a great time to tackle your most important tasks.",
                type: .productivity,
                priority: .high
            ))
            
        case "Afternoon Work":
            suggestions.append(AISidebarSuggestion(
                title: "Consider energy levels",
                description: "Afternoon energy can dip. Maybe switch to lighter tasks.",
                type: .insight,
                priority: .medium
            ))
            
        default:
            suggestions.append(AISidebarSuggestion(
                title: "Track this activity",
                description: "This activity might be worth tracking for future insights.",
                type: .organization,
                priority: .low
            ))
        }
        
        // Add app-specific suggestions
        if activity.applications.contains("Xcode") {
            suggestions.append(AISidebarSuggestion(
                title: "Code review opportunity",
                description: "Recent coding session detected. Good time for code review.",
                type: .productivity,
                priority: .medium
            ))
        }
        
        return suggestions
    }
}