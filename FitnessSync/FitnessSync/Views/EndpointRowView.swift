//
//  EndpointRowView.swift
//  FitnessSync
//
//  Created on 2025-11-09.
//

import SwiftUI

struct EndpointRowView: View {
    let config: URLConfiguration
    @EnvironmentObject var persistenceManager: PersistenceManager
    @State private var showingEditSheet = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("URL")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(config.url)
                        .font(.body)
                        .lineLimit(1)
                }

                Spacer()

                Button(action: { showingEditSheet = true }) {
                    Image(systemName: "pencil.circle.fill")
                        .foregroundColor(.blue)
                        .font(.title2)
                }
            }

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("ID")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(config.userId)
                        .font(.body)
                        .lineLimit(1)
                }

                Spacer()

                if let apiKey = config.apiKey, !apiKey.isEmpty {
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("API Key")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(String(repeating: "•", count: 8))
                            .font(.body)
                    }
                }
            }

            HStack {
                Image(systemName: config.isEnabled ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundColor(config.isEnabled ? .green : .red)
                Text(config.isEnabled ? "Enabled" : "Disabled")
                    .font(.caption)
                    .foregroundColor(config.isEnabled ? .green : .red)
            }
        }
        .padding(.vertical, 4)
        .sheet(isPresented: $showingEditSheet) {
            EditEndpointView(config: config)
        }
    }
}
