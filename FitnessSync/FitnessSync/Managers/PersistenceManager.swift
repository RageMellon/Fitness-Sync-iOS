//
//  PersistenceManager.swift
//  FitnessSync
//
//  Created on 2025-11-09.
//

import Foundation
import Combine

@MainActor
class PersistenceManager: ObservableObject {
    static let shared = PersistenceManager()

    @Published var urlConfigurations: [URLConfiguration] = []
    @Published var debugLogs: [DebugLogEntry] = []

    private let urlConfigurationsKey = "urlConfigurations"
    private let debugLogsKey = "debugLogs"
    private let maxLogEntries = 500

    private init() {
        loadURLConfigurations()
        loadDebugLogs()
    }

    // MARK: - URL Configurations

    func addURLConfiguration(_ config: URLConfiguration) {
        urlConfigurations.append(config)
        saveURLConfigurations()
    }

    func updateURLConfiguration(_ config: URLConfiguration) {
        if let index = urlConfigurations.firstIndex(where: { $0.id == config.id }) {
            urlConfigurations[index] = config
            saveURLConfigurations()
        }
    }

    func removeURLConfiguration(_ config: URLConfiguration) {
        urlConfigurations.removeAll { $0.id == config.id }
        saveURLConfigurations()
    }

    func removeURLConfiguration(at offsets: IndexSet) {
        urlConfigurations.remove(atOffsets: offsets)
        saveURLConfigurations()
    }

    private func saveURLConfigurations() {
        if let encoded = try? JSONEncoder().encode(urlConfigurations) {
            UserDefaults.standard.set(encoded, forKey: urlConfigurationsKey)
        }
    }

    private func loadURLConfigurations() {
        if let data = UserDefaults.standard.data(forKey: urlConfigurationsKey),
           let decoded = try? JSONDecoder().decode([URLConfiguration].self, from: data) {
            urlConfigurations = decoded
        }
    }

    // MARK: - Debug Logs

    func addDebugLog(_ log: DebugLogEntry) {
        debugLogs.insert(log, at: 0)

        // Keep only the last maxLogEntries
        if debugLogs.count > maxLogEntries {
            debugLogs = Array(debugLogs.prefix(maxLogEntries))
        }

        saveDebugLogs()
    }

    func clearDebugLogs() {
        debugLogs.removeAll()
        saveDebugLogs()
    }

    private func saveDebugLogs() {
        if let encoded = try? JSONEncoder().encode(debugLogs) {
            UserDefaults.standard.set(encoded, forKey: debugLogsKey)
        }
    }

    private func loadDebugLogs() {
        if let data = UserDefaults.standard.data(forKey: debugLogsKey),
           let decoded = try? JSONDecoder().decode([DebugLogEntry].self, from: data) {
            debugLogs = decoded
        }
    }

    // MARK: - Helper Methods

    func getEnabledConfigurations() -> [URLConfiguration] {
        return urlConfigurations.filter { $0.isEnabled && $0.isValid }
    }
}
