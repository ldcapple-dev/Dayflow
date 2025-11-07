# AI Sidebar Module

## Overview

The AI Sidebar is a self-contained feature module that provides AI-powered suggestions and insights to users based on their activity patterns. The module is designed to evolve independently from the main Dayflow application while integrating seamlessly with the existing codebase.

## Architecture

The module follows a clean architecture pattern with clear separation of concerns:

```
Features/AISidebar/
├── AISidebarFeature.swift              # Entry point and dependency container
├── Infrastructure/
│   ├── AISidebarProtocols.swift         # Protocol definitions for DI
│   ├── AISidebarState.swift            # State management models
│   └── AISidebarDefaultImplementations.swift  # Mock implementations
├── ViewModel/
│   └── AISidebarViewModel.swift        # Main view model with business logic
└── UI/
    └── AISidebarView.swift             # SwiftUI views
```

## Key Components

### 1. Entry Point (`AISidebarFeature`)

- **Feature Flag**: `aiSidebarEnabled` (UserDefaults/AppStorage)
- **Dependency Container**: Manages context provider and suggestion generator
- **Public Interface**: Provides static methods for integration

### 2. Protocols (`AISidebarProtocols`)

- `AISidebarContextProviding`: Supplies activity context and historical data
- `AISidebarSuggestionGenerating`: Generates AI-powered suggestions
- **Data Models**: Comprehensive models for context, suggestions, and user preferences

### 3. State Management (`AISidebarState`)

- **Main State**: Contains suggestions, loading states, errors, configuration
- **UI State**: Manages UI-specific state (selection, filters, search)
- **Configuration**: User-configurable options for behavior
- **Error Handling**: Comprehensive error types with localized descriptions

### 4. ViewModel (`AISidebarViewModel`)

- **Business Logic**: Handles data loading, suggestion generation, state updates
- **Async Operations**: Proper async/await implementation
- **Auto-refresh**: Configurable timer-based refresh functionality
- **Mock Support**: Includes mock implementation for testing

### 5. UI Components (`AISidebarView`)

- **Main View**: Complete sidebar interface with header, content, footer
- **Suggestion Rows**: Individual suggestion display with interaction
- **States**: Loading, error, empty, and content states
- **Accessibility**: Proper accessibility labels and hints

## Integration Guide

### Adding to Existing Views

```swift
import SwiftUI

struct ExistingView: View {
    var body: some View {
        HStack {
            // Your existing content
            VStack {
                // Main content here
            }
            
            // Add AI Sidebar if enabled
            AISidebarIntegration.sidebarIfEnabled()
        }
    }
}
```

### Custom Dependencies

```swift
let customDependencies = AISidebarFeature.Dependencies(
    contextProvider: MyCustomContextProvider(),
    suggestionGenerator: MyCustomSuggestionGenerator()
)

struct MyView: View {
    var body: some View {
        AISidebarIntegration.sidebarIfEnabled(with: customDependencies)
    }
}
```

### Feature Flag

The module is controlled by the `aiSidebarEnabled` UserDefaults key:

```swift
// Enable the feature
UserDefaults.standard.set(true, forKey: "aiSidebarEnabled")

// Or use in SwiftUI
@AppStorage("aiSidebarEnabled") var aiSidebarEnabled: Bool = false
```

## Dependency Injection Model

The module uses protocol-based dependency injection to enable:

1. **Testing**: Mock implementations for unit tests
2. **Flexibility**: Different AI providers can be swapped in
3. **Modularity**: Clear boundaries between components
4. **Evolution**: Independent development of core and feature

### Default Implementations

- `DefaultAISidebarContextProvider`: Returns mock activity data
- `DefaultAISidebarSuggestionGenerator`: Returns mock AI suggestions
- `MockAISidebarViewModel`: Pre-configured mock for UI testing

## Future Development Guidelines

### Adding New AI Providers

1. Implement `AISidebarSuggestionGenerating` protocol
2. Update dependency injection in integration points
3. Add configuration options as needed

### Extending Context Sources

1. Implement `AISidebarContextProviding` protocol
2. Handle async data fetching properly
3. Provide appropriate error handling

### UI Enhancements

1. Follow existing SwiftUI patterns in `AISidebarView`
2. Maintain responsive design principles
3. Add accessibility support for new components

### State Management

1. Extend `AISidebarState` for new state properties
2. Update ViewModel methods for new operations
3. Maintain immutability where possible

## Upstream Rebase Considerations

To minimize merge conflicts during upstream rebase:

1. **Keep Module Self-Contained**: Avoid importing from other feature modules
2. **Use Protocol Boundaries**: Minimize direct dependencies on core components
3. **Document External Dependencies**: Clearly note any required core services
4. **Test Integration**: Regularly test with latest main branch
5. **Version Interfaces**: Consider protocol versioning for breaking changes

## Testing

### Unit Tests

```swift
// Test ViewModel
let mockViewModel = MockAISidebarViewModel()
await mockViewModel.loadInitialData()
XCTAssertFalse(mockViewModel.state.suggestions.isEmpty)

// Test State
let state = AISidebarState()
XCTAssertEqual(state.unreadCount, 0)
```

### UI Tests

```swift
// Use MockAISidebarViewModel for consistent test data
let mockViewModel = MockAISidebarViewModel()
let view = AISidebarView(viewModel: mockViewModel)

// Add to UI test hierarchy and test interactions
```

## Performance Considerations

1. **Async Operations**: All data loading is asynchronous
2. **Lazy Loading**: Suggestions list uses LazyVStack
3. **Memory Management**: Proper cleanup in deinit
4. **Background Refresh**: Configurable auto-refresh with timer management

## Security and Privacy

1. **Local Data**: Default implementations use mock data only
2. **User Consent**: Feature flag requires explicit enablement
3. **Data Minimization**: Only necessary activity data is processed
4. **Configurable**: Users can control suggestion frequency and types

---

This module is designed to be a foundation that can be extended with real AI providers and data sources while maintaining clean architecture and testability.