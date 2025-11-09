//
//  URLConfiguration.swift
//  FitnessSync
//
//  Created on 2025-11-09.
//

import Foundation

struct URLConfiguration: Identifiable, Codable, Equatable {
    var id: UUID
    var url: String
    var userId: String
    var apiKey: String?
    var isEnabled: Bool

    init(id: UUID = UUID(), url: String, userId: String, apiKey: String? = nil, isEnabled: Bool = true) {
        self.id = id
        self.url = url
        self.userId = userId
        self.apiKey = apiKey
        self.isEnabled = isEnabled
    }

    var isValid: Bool {
        !url.trimmingCharacters(in: .whitespaces).isEmpty &&
        !userId.trimmingCharacters(in: .whitespaces).isEmpty &&
        URL(string: url) != nil
    }

    func makeEndpoint(for healthKitType: String) -> String {
        var baseUrl = url
        // Remove trailing slash if present
        if baseUrl.hasSuffix("/") {
            baseUrl = String(baseUrl.dropLast())
        }
        return "\(baseUrl)/ios/\(healthKitType)/\(userId)"
    }

    func makeTestEndpoint() -> String {
        var baseUrl = url
        // Remove trailing slash if present
        if baseUrl.hasSuffix("/") {
            baseUrl = String(baseUrl.dropLast())
        }
        return "\(baseUrl)/test"
    }
}
