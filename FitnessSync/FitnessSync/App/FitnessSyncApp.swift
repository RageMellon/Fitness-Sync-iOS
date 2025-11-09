//
//  FitnessSyncApp.swift
//  FitnessSync
//
//  Created on 2025-11-09.
//

import SwiftUI

@main
struct FitnessSyncApp: App {
    @StateObject private var persistenceManager = PersistenceManager.shared
    @StateObject private var healthKitManager = HealthKitManager.shared
    @StateObject private var networkManager = NetworkManager.shared

    init() {
        // Request HealthKit permissions on app launch
        Task {
            await HealthKitManager.shared.requestAuthorization()
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(persistenceManager)
                .environmentObject(healthKitManager)
                .environmentObject(networkManager)
        }
    }
}
