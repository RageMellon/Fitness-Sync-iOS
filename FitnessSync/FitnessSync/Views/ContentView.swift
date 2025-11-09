//
//  ContentView.swift
//  FitnessSync
//
//  Created on 2025-11-09.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            EndpointsView()
                .tabItem {
                    Label("Endpoints", systemImage: "network")
                }

            DebugLogsView()
                .tabItem {
                    Label("Debug Logs", systemImage: "doc.text.magnifyingglass")
                }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(PersistenceManager.shared)
        .environmentObject(HealthKitManager.shared)
        .environmentObject(NetworkManager.shared)
}
