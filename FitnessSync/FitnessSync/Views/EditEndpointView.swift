//
//  EditEndpointView.swift
//  FitnessSync
//
//  Created on 2025-11-09.
//

import SwiftUI

struct EditEndpointView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var persistenceManager: PersistenceManager

    let config: URLConfiguration

    @State private var url = ""
    @State private var userId = ""
    @State private var apiKey = ""
    @State private var isEnabled = true

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Endpoint Details")) {
                    TextField("URL (e.g., https://api.example.com)", text: $url)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)

                    TextField("User ID", text: $userId)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    TextField("API Key (optional)", text: $apiKey)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    Toggle("Enabled", isOn: $isEnabled)
                }

                Section(header: Text("Preview")) {
                    if !url.isEmpty && !userId.isEmpty {
                        Text("Example endpoint:")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Text("\(url.hasSuffix("/") ? String(url.dropLast()) : url)/ios/HKQuantityTypeIdentifierStepCount/\(userId)")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }

                Section {
                    Button(role: .destructive, action: deleteEndpoint) {
                        HStack {
                            Spacer()
                            Text("Delete Endpoint")
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Edit Endpoint")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveEndpoint()
                    }
                    .disabled(!isValidInput)
                }
            }
            .onAppear {
                url = config.url
                userId = config.userId
                apiKey = config.apiKey ?? ""
                isEnabled = config.isEnabled
            }
        }
    }

    private var isValidInput: Bool {
        !url.trimmingCharacters(in: .whitespaces).isEmpty &&
        !userId.trimmingCharacters(in: .whitespaces).isEmpty &&
        URL(string: url) != nil
    }

    private func saveEndpoint() {
        var updatedConfig = config
        updatedConfig.url = url.trimmingCharacters(in: .whitespaces)
        updatedConfig.userId = userId.trimmingCharacters(in: .whitespaces)
        updatedConfig.apiKey = apiKey.trimmingCharacters(in: .whitespaces).isEmpty ? nil : apiKey.trimmingCharacters(in: .whitespaces)
        updatedConfig.isEnabled = isEnabled

        persistenceManager.updateURLConfiguration(updatedConfig)
        dismiss()
    }

    private func deleteEndpoint() {
        persistenceManager.removeURLConfiguration(config)
        dismiss()
    }
}
