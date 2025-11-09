//
//  LogEntryRowView.swift
//  FitnessSync
//
//  Created on 2025-11-09.
//

import SwiftUI

struct LogEntryRowView: View {
    let log: DebugLogEntry
    @EnvironmentObject var persistenceManager: PersistenceManager

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: log.success ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundColor(log.success ? .green : .red)

                Text(log.timeString)
                    .font(.caption)
                    .foregroundColor(.secondary)

                Spacer()

                if let statusCode = log.statusCode {
                    Text("HTTP \(statusCode)")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(statusCodeColor(statusCode))
                        .foregroundColor(.white)
                        .cornerRadius(4)
                }
            }

            HStack {
                Text(log.method)
                    .font(.caption)
                    .fontWeight(.bold)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.blue.opacity(0.2))
                    .cornerRadius(4)

                Text(log.endpoint)
                    .font(.caption)
                    .foregroundColor(.primary)
                    .lineLimit(1)
            }

            if let urlConfig = persistenceManager.urlConfigurations.first(where: { $0.id == log.urlId }) {
                Text("→ \(urlConfig.url)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }

            Text(log.message)
                .font(.caption)
                .foregroundColor(log.success ? .primary : .red)

            if log.retryCount > 0 {
                HStack {
                    Image(systemName: "arrow.clockwise")
                    Text("Retry count: \(log.retryCount)")
                }
                .font(.caption)
                .foregroundColor(.orange)
            }
        }
        .padding(.vertical, 4)
    }

    private func statusCodeColor(_ code: Int) -> Color {
        switch code {
        case 200..<300:
            return .green
        case 300..<400:
            return .blue
        case 400..<500:
            return .orange
        case 500..<600:
            return .red
        default:
            return .gray
        }
    }
}
