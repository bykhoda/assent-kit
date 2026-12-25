import AppIntents
import AssentUI
import SwiftUI

@main
struct DemoBankApp: App {
    private let dependencies: AppDependencies

    @State private var coordinator: AppCoordinator

    init() {
        let dependencies = AppDependencies.live()
        AppDependencyManager.shared.add(dependency: dependencies)
        DemoBankShortcuts.updateAppShortcutParameters()
        self.dependencies = dependencies
        _coordinator = State(initialValue: AppCoordinator(factory: CommonModuleFactory(dependencies: dependencies)))
    }

    var body: some Scene {
        WindowGroup {
            RootView(coordinator: coordinator)
                .assentReview(dependencies.presenter)
        }
    }
}
