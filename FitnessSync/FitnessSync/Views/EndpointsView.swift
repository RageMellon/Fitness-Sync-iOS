//
//  EndpointsView.swift
//  FitnessSync
//
//  Created on 2025-11-09.
//

import SwiftUI

struct EndpointsView: View {
    @EnvironmentObject var persistenceManager: PersistenceManager
    @EnvironmentObject var networkManager: NetworkManager
    @EnvironmentObject var healthKitManager: HealthKitManager

    @State private var showingAddEndpoint = false
    @State private var isTesting = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if persistenceManager.urlConfigurations.isEmpty {
                    emptyStateView
                } else {
                    List {
                        ForEach(persistenceManager.urlConfigurations) { config in
                            EndpointRowView(config: config)
                        }
                        .onDelete(perform: deleteEndpoints)
                    }
                }

                Spacer()

                // Action buttons
                VStack(spacing: 12) {
                    Button(action: { showingAddEndpoint = true }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Add Endpoint")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }

                    Button(action: testAllEndpoints) {
                        HStack {
                            if isTesting {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(0.8)
                            } else {
                                Image(systemName: "network")
                            }
                            Text(isTesting ? "Testing..." : "Test All Endpoints")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    .disabled(isTesting || persistenceManager.urlConfigurations.isEmpty)
                }
                .padding()
            }
            .navigationTitle("Health Data Sync")
            .sheet(isPresented: $showingAddEndpoint) {
                AddEndpointView()
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "network.slash")
                .font(.system(size: 60))
                .foregroundColor(.gray)

            Text("No Endpoints Configured")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Add an endpoint to start syncing your health data")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxHeight: .infinity)
    }

    private func deleteEndpoints(at offsets: IndexSet) {
        persistenceManager.removeURLConfiguration(at: offsets)
    }

    private func testAllEndpoints() {
        isTesting = true

        Task {
            for config in persistenceManager.urlConfigurations {
                await networkManager.testEndpoint(config)
            }
            isTesting = false
        }
    }
}

#Preview {
    EndpointsView()
        .environmentObject(PersistenceManager.shared)
        .environmentObject(NetworkManager.shared)
        .environmentObject(HealthKitManager.shared)
}
