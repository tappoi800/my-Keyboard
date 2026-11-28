import SwiftUI

@main
struct MainApp: App {
    @StateObject private var router = AppRouter()
    @StateObject private var keyboardConfiguration = KeyboardConfigurationState()
    @StateObject private var onboarding = OnboardingState()
    @StateObject private var reviewPrompt = RequestReviewManager()
    @StateObject private var customizationWalkthrough = CustomizationWalkthroughState()

    var body: some Scene {
        WindowGroup {
            if let tab = KeyboardPreviewHarness.requestedTab {
                // CI での見た目の確認用(通常の起動では使われない)
                KeyboardPreviewHarness(tab: tab)
            } else {
                AppRootView()
                    .environmentObject(router)
                    .environmentObject(keyboardConfiguration)
                    .environmentObject(onboarding)
                    .environmentObject(reviewPrompt)
                    .environmentObject(customizationWalkthrough)
                    .onAppear {
                        AppLaunchTasks.performInitialSetup()
                    }
            }
        }
    }
}
