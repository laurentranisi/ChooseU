import SwiftUI

@main
struct ChooseUApp: App {
    @StateObject private var authVM = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            Group {
                switch authVM.authState {
                case .loading:
                    ProgressView("Loading...")
                case .authenticated, .guest:
                    MainTabView()
                case .unauthenticated:
                    WelcomeView()
                }
            }
            .environmentObject(authVM)
            .onOpenURL { url in
                authVM.handleOpenURL(url)
            }
        }
    }
}
