//
//  NetworkManager.swift
//  FitnessSync
//
//  Created on 2025-11-09.
//

import Foundation

@MainActor
class NetworkManager: ObservableObject {
    static let shared = NetworkManager()

    private let session: URLSession
    private let maxRetries = 3
    private let retryDelays: [TimeInterval] = [2.0, 4.0, 8.0] // Exponential backoff in seconds

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: config)
    }

    // MARK: - Test Endpoint

    func testEndpoint(_ config: URLConfiguration) async {
        let endpoint = config.makeTestEndpoint()

        guard let url = URL(string: endpoint) else {
            await logError(config: config, endpoint: endpoint, method: "GET", message: "Invalid URL")
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        if let apiKey = config.apiKey, !apiKey.isEmpty {
            request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        }

        await performRequestWithRetry(config: config, request: request, endpoint: endpoint, method: "GET")
    }

    // MARK: - Send Health Data

    func sendHealthData(_ config: URLConfiguration, healthKitType: String, data: [String: Any]) async {
        let endpoint = config.makeEndpoint(for: healthKitType)

        guard let url = URL(string: endpoint) else {
            await logError(config: config, endpoint: endpoint, method: "POST", message: "Invalid URL")
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let apiKey = config.apiKey, !apiKey.isEmpty {
            request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        }

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: data, options: .prettyPrinted)
        } catch {
            await logError(config: config, endpoint: endpoint, method: "POST",
                          message: "Failed to serialize JSON: \(error.localizedDescription)")
            return
        }

        await performRequestWithRetry(config: config, request: request, endpoint: endpoint, method: "POST", data: data)
    }

    // MARK: - Request Execution with Retry

    private func performRequestWithRetry(
        config: URLConfiguration,
        request: URLRequest,
        endpoint: String,
        method: String,
        data: [String: Any]? = nil,
        retryCount: Int = 0
    ) async {
        do {
            let (responseData, response) = try await session.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.invalidResponse
            }

            let statusCode = httpResponse.statusCode

            if (200...299).contains(statusCode) {
                // Success
                await logSuccess(
                    config: config,
                    endpoint: endpoint,
                    method: method,
                    statusCode: statusCode,
                    retryCount: retryCount
                )
            } else {
                // Server returned an error status code
                let responseString = String(data: responseData, encoding: .utf8) ?? "No response body"
                let message = "HTTP \(statusCode): \(responseString)"

                if retryCount < maxRetries {
                    await logRetry(
                        config: config,
                        endpoint: endpoint,
                        method: method,
                        statusCode: statusCode,
                        message: message,
                        retryCount: retryCount
                    )

                    // Wait before retrying
                    try? await Task.sleep(nanoseconds: UInt64(retryDelays[retryCount] * 1_000_000_000))

                    // Retry
                    await performRequestWithRetry(
                        config: config,
                        request: request,
                        endpoint: endpoint,
                        method: method,
                        data: data,
                        retryCount: retryCount + 1
                    )
                } else {
                    // Max retries reached
                    await logFailure(
                        config: config,
                        endpoint: endpoint,
                        method: method,
                        statusCode: statusCode,
                        message: "Max retries reached. \(message)",
                        retryCount: retryCount
                    )
                }
            }
        } catch {
            // Network or other error
            let message = error.localizedDescription

            if retryCount < maxRetries {
                await logRetry(
                    config: config,
                    endpoint: endpoint,
                    method: method,
                    statusCode: nil,
                    message: message,
                    retryCount: retryCount
                )

                // Wait before retrying
                try? await Task.sleep(nanoseconds: UInt64(retryDelays[retryCount] * 1_000_000_000))

                // Retry
                await performRequestWithRetry(
                    config: config,
                    request: request,
                    endpoint: endpoint,
                    method: method,
                    data: data,
                    retryCount: retryCount + 1
                )
            } else {
                // Max retries reached
                await logFailure(
                    config: config,
                    endpoint: endpoint,
                    method: method,
                    statusCode: nil,
                    message: "Max retries reached. \(message)",
                    retryCount: retryCount
                )
            }
        }
    }

    // MARK: - Logging Helpers

    private func logSuccess(
        config: URLConfiguration,
        endpoint: String,
        method: String,
        statusCode: Int,
        retryCount: Int
    ) async {
        let message = retryCount > 0
            ? "Success after \(retryCount) retries"
            : "Success"

        let log = DebugLogEntry(
            urlId: config.id,
            endpoint: endpoint,
            method: method,
            statusCode: statusCode,
            message: message,
            success: true,
            retryCount: retryCount
        )

        await PersistenceManager.shared.addDebugLog(log)
    }

    private func logFailure(
        config: URLConfiguration,
        endpoint: String,
        method: String,
        statusCode: Int?,
        message: String,
        retryCount: Int
    ) async {
        let log = DebugLogEntry(
            urlId: config.id,
            endpoint: endpoint,
            method: method,
            statusCode: statusCode,
            message: "Failed: \(message)",
            success: false,
            retryCount: retryCount
        )

        await PersistenceManager.shared.addDebugLog(log)
    }

    private func logRetry(
        config: URLConfiguration,
        endpoint: String,
        method: String,
        statusCode: Int?,
        message: String,
        retryCount: Int
    ) async {
        let log = DebugLogEntry(
            urlId: config.id,
            endpoint: endpoint,
            method: method,
            statusCode: statusCode,
            message: "Retry \(retryCount + 1)/\(maxRetries): \(message)",
            success: false,
            retryCount: retryCount
        )

        await PersistenceManager.shared.addDebugLog(log)
    }

    private func logError(
        config: URLConfiguration,
        endpoint: String,
        method: String,
        message: String
    ) async {
        let log = DebugLogEntry(
            urlId: config.id,
            endpoint: endpoint,
            method: method,
            statusCode: nil,
            message: "Error: \(message)",
            success: false,
            retryCount: 0
        )

        await PersistenceManager.shared.addDebugLog(log)
    }
}

// MARK: - Network Errors

enum NetworkError: Error {
    case invalidResponse
    case invalidURL
}
