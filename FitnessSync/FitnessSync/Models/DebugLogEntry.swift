//
//  DebugLogEntry.swift
//  FitnessSync
//
//  Created on 2025-11-09.
//

import Foundation

struct DebugLogEntry: Identifiable, Codable, Equatable {
    var id: UUID
    var timestamp: Date
    var urlId: UUID
    var endpoint: String
    var method: String // GET or POST
    var statusCode: Int?
    var message: String
    var success: Bool
    var retryCount: Int

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        urlId: UUID,
        endpoint: String,
        method: String,
        statusCode: Int? = nil,
        message: String,
        success: Bool,
        retryCount: Int = 0
    ) {
        self.id = id
        self.timestamp = timestamp
        self.urlId = urlId
        self.endpoint = endpoint
        self.method = method
        self.statusCode = statusCode
        self.message = message
        self.success = success
        self.retryCount = retryCount
    }

    var statusCodeString: String {
        if let statusCode = statusCode {
            return "\(statusCode)"
        }
        return "N/A"
    }

    var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return formatter.string(from: timestamp)
    }
}
