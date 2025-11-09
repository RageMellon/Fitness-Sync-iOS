//
//  DebugLogsView.swift
//  FitnessSync
//
//  Created on 2025-11-09.
//

import SwiftUI

struct DebugLogsView: View {
    @EnvironmentObject var persistenceManager: PersistenceManager
    @State private var showingClearConfirmation = false

    var body: some View {
        NavigationStack {
            VStack {
                if persistenceManager.debugLogs.isEmpty {
                    emptyStateView
                } else {
                    List {
                        ForEach(persistenceManager.debugLogs) { log in
                            LogEntryRowView(log: log)
                        }
                    }
                }
            }
            .navigationTitle("Debug Logs")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingClearConfirmation = true }) {
                        Label("Clear", systemImage: "trash")
                    }
                    .disabled(persistenceManager.debugLogs.isEmpty)
                }
            }
            .confirmationDialog(
                "Clear all debug logs?",
                isPresented: $showingClearConfirmation,
                titleVisibility: .visible
            ) {
                Button("Clear All Logs", role: .destructive) {
                    persistenceManager.clearDebugLogs()
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 60))
                .foregroundColor(.gray)

            Text("No Logs Yet")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Logs will appear here as requests are made")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxHeight: .infinity)
    }
}

#Preview {
    DebugLogsView()
        .environmentObject(PersistenceManager.shared)
}
