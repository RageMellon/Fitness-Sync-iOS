//
//  AddEndpointView.swift
//  FitnessSync
//
//  Created on 2025-11-09.
//

import SwiftUI

struct AddEndpointView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var persistenceManager: PersistenceManager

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
            }
            .navigationTitle("Add Endpoint")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        addEndpoint()
                    }
                    .disabled(!isValidInput)
                }
            }
        }
    }

    private var isValidInput: Bool {
        !url.trimmingCharacters(in: .whitespaces).isEmpty &&
        !userId.trimmingCharacters(in: .whitespaces).isEmpty &&
        URL(string: url) != nil
    }

    private func addEndpoint() {
        let config = URLConfiguration(
            url: url.trimmingCharacters(in: .whitespaces),
            userId: userId.trimmingCharacters(in: .whitespaces),
            apiKey: apiKey.trimmingCharacters(in: .whitespaces).isEmpty ? nil : apiKey.trimmingCharacters(in: .whitespaces),
            isEnabled: isEnabled
        )

        persistenceManager.addURLConfiguration(config)
        dismiss()
    }
}

#Preview {
    AddEndpointView()
        .environmentObject(PersistenceManager.shared)
}
