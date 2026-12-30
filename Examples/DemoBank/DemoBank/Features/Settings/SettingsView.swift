import SwiftUI

struct SettingsView: View {
    @Bindable var viewModel: SettingsViewModel

    var body: some View {
        NavigationStack {
            Form {
                if viewModel.isPaused {
                    Section {
                        Button("Let the assistant ask again") {
                            Task { await viewModel.resumeAssistant() }
                        }
                    } footer: {
                        Text("You declined several requests in a row, so the assistant is not allowed to ask.")
                    }
                }
                Section {
                    Picker("Assistant", selection: $viewModel.settings.kind) {
                        ForEach(AssistantKind.allCases) { kind in
                            Text(kind.title)
                                .tag(kind)
                                .accessibilityIdentifier("kind.\(kind.rawValue)")
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                } footer: {
                    Text(viewModel.settings.kind.summary)
                }
                if viewModel.settings.kind == .server {
                    Section("Server") {
                        TextField("Address", text: $viewModel.settings.serverAddress)
                            .keyboardType(.URL)
                        TextField("Model", text: $viewModel.settings.serverModel)
                    }
                    .submitLabel(.done)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button("Done", action: viewModel.save)
            }
            .task { await viewModel.load() }
        }
        .interactiveDismissDisabled()
    }
}
