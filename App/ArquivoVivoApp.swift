import SwiftUI

@main
struct ArquivoVivoApp: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .onOpenURL { store.open($0) }
        }
    }
}
