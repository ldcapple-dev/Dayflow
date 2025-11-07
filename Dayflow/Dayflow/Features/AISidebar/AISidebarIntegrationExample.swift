//
//  AISidebarIntegrationExample.swift
//  Dayflow
//
//  Example of how to integrate the AI Sidebar into existing views.
//  This file demonstrates the recommended integration patterns.
//

import SwiftUI

// MARK: - Example Integration

/// Example of how to integrate AI Sidebar into an existing view
struct ExampleMainView: View {
    @State private var showingAISidebar = false
    
    var body: some View {
        HStack(spacing: 0) {
            // Main application content
            VStack {
                Text("Main Application Content")
                    .font(.largeTitle)
                    .padding()
                
                // Your existing views go here
                Spacer()
            }
            .frame(maxWidth: .infinity)
            
            // AI Sidebar integration
            if showingAISidebar {
                AISidebarIntegration.sidebarIfEnabled()
                    .transition(.edge(.trailing))
            }
        }
        .onAppear {
            // Example: Enable the feature flag for testing
            // UserDefaults.standard.set(true, forKey: "aiSidebarEnabled")
        }
    }
}

// MARK: - Custom Dependencies Example

/// Example of using custom dependencies
struct ExampleCustomIntegrationView: View {
    private let customDependencies = AISidebarFeature.Dependencies(
        contextProvider: CustomContextProvider(),
        suggestionGenerator: CustomSuggestionGenerator()
    )
    
    var body: some View {
        HStack {
            VStack {
                Text("Custom AI Integration")
                    .font(.title)
                Spacer()
            }
            
            AISidebarIntegration.sidebarIfEnabled(with: customDependencies)
        }
    }
}

// MARK: - Custom Implementation Examples

/// Example custom context provider
private final class CustomContextProvider: AISidebarContextProviding {
    
    func getCurrentActivityContext() async throws -> AISidebarActivityContext {
        // Custom implementation
        return AISidebarActivityContext(
            currentApplication: "Custom App",
            currentActivity: "Custom Activity",
            startTime: Date(),
            duration: 0,
            isActive: true
        )
    }
    
    func getHistoricalActivity(from startDate: Date, to endDate: Date) async throws -> [AISidebarActivityItem] {
        // Custom implementation
        return []
    }
    
    func getUserPreferences() async -> AISidebarUserPreferences {
        // Custom implementation
        return AISidebarUserPreferences()
    }
}

/// Example custom suggestion generator
private final class CustomSuggestionGenerator: AISidebarSuggestionGenerating {
    
    func generateSuggestions(
        for context: AISidebarActivityContext,
        history: [AISidebarActivityItem],
        preferences: AISidebarUserPreferences
    ) async throws -> [AISidebarSuggestion] {
        // Custom AI logic here
        return [
            AISidebarSuggestion(
                title: "Custom Suggestion",
                description: "This is a custom-generated suggestion.",
                type: .productivity,
                priority: .medium
            )
        ]
    }
    
    func generateContextualSuggestions(for activity: AISidebarActivityItem) async throws -> [AISidebarSuggestion] {
        // Custom contextual logic here
        return []
    }
}

// MARK: - Preview

struct AISidebarIntegrationExample_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            ExampleMainView()
                .frame(width: 800, height: 600)
                .previewDisplayName("Standard Integration")
            
            ExampleCustomIntegrationView()
                .frame(width: 800, height: 600)
                .previewDisplayName("Custom Integration")
        }
    }
}