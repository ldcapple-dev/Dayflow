//
//  AISidebarFeature.swift
//  Dayflow
//
//  Entry point for the AI Sidebar feature module.
//  This file provides the public interface and dependency container for the AI Sidebar functionality.
//

import SwiftUI
import Foundation

// MARK: - Feature Flag

/// Controls whether the AI Sidebar feature is enabled
@AppStorage("aiSidebarEnabled") 
public var aiSidebarEnabled: Bool = false

// MARK: - Feature Entry Point

/// Main entry point for the AI Sidebar feature
public struct AISidebarFeature {
    
    /// Dependency container for the AI Sidebar feature
    public struct Dependencies {
        public let contextProvider: any AISidebarContextProviding
        public let suggestionGenerator: any AISidebarSuggestionGenerating
        
        public init(
            contextProvider: any AISidebarContextProviding,
            suggestionGenerator: any AISidebarSuggestionGenerating
        ) {
            self.contextProvider = contextProvider
            self.suggestionGenerator = suggestionGenerator
        }
    }
    
    /// Creates and returns the AI Sidebar view with injected dependencies
    public static func createView(with dependencies: Dependencies) -> AnyView {
        AnyView(
            AISidebarView(
                viewModel: AISidebarViewModel(
                    contextProvider: dependencies.contextProvider,
                    suggestionGenerator: dependencies.suggestionGenerator
                )
            )
        )
    }
    
    /// Creates default dependencies for the feature
    public static func createDefaultDependencies() -> Dependencies {
        Dependencies(
            contextProvider: DefaultAISidebarContextProvider(),
            suggestionGenerator: DefaultAISidebarSuggestionGenerator()
        )
    }
}

// MARK: - Public Interface

/// Public interface for integrating the AI Sidebar into existing views
public struct AISidebarIntegration {
    
    /// Returns the AI Sidebar view if the feature is enabled, otherwise an empty view
    public static func sidebarIfEnabled() -> AnyView {
        guard aiSidebarEnabled else {
            return AnyView(EmptyView())
        }
        
        let dependencies = AISidebarFeature.createDefaultDependencies()
        return AISidebarFeature.createView(with: dependencies)
    }
    
    /// Returns the AI Sidebar view with custom dependencies if the feature is enabled
    public static func sidebarIfEnabled(with dependencies: AISidebarFeature.Dependencies) -> AnyView {
        guard aiSidebarEnabled else {
            return AnyView(EmptyView())
        }
        
        return AISidebarFeature.createView(with: dependencies)
    }
}