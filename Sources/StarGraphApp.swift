import SwiftUI

@main
struct StarGraphApp: App {
    @StateObject private var appState = AppState()
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                if appState.hasCompletedOnboarding {
                    MainTabView()
                        .transition(.opacity)
                } else {
                    OnboardingView {
                        withAnimation(.easeInOut(duration: 0.8)) {
                            appState.hasCompletedOnboarding = true
                        }
                    }
                    .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.5), value: appState.hasCompletedOnboarding)
            .preferredColorScheme(.dark)
        }
    }
}

// MARK: - 全局应用状态
class AppState: ObservableObject {
    @Published var hasCompletedOnboarding: Bool
    
    init() {
        hasCompletedOnboarding = UserDataManager.shared.userProfile != nil
    }
    
    func resetOnboarding() {
        UserDataManager.shared.resetAll()
        withAnimation {
            hasCompletedOnboarding = false
        }
    }
}
