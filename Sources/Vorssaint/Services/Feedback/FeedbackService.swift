// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

enum FeedbackKind: String, Codable, CaseIterable {
    case bug
    case feature
}

struct FeedbackDiagnostics: Codable {
    let appVersion: String
    let appBuild: String
    let macOS: String
    let macModel: String?
    let language: String
    let isBeta: Bool
    let updateChannel: String

    static func current() -> FeedbackDiagnostics {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        let isBeta = AppInfo.isBeta
        let channel = AppInfo.isDeveloperBuild ? "developer" : (isBeta ? "beta" : (UpdateService.shared.includeBetaUpdates ? "beta-opt-in" : "stable"))
        return FeedbackDiagnostics(
            appVersion: AppInfo.version,
            appBuild: Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "0",
            macOS: "\(version.majorVersion).\(version.minorVersion).\(version.patchVersion)",
            macModel: modelIdentifier,
            language: L10n.shared.language.rawValue,
            isBeta: isBeta,
            updateChannel: channel
        )
    }

    private static let modelIdentifier: String? = {
        var size = 0
        guard sysctlbyname("hw.model", nil, &size, nil, 0) == 0, size > 0 else { return nil }
        var buffer = [CChar](repeating: 0, count: size)
        guard sysctlbyname("hw.model", &buffer, &size, nil, 0) == 0 else { return nil }
        return String(cString: buffer)
    }()
}

private struct FeedbackSubmission: Codable {
    let kind: FeedbackKind
    let message: String
    let diagnostics: FeedbackDiagnostics?
}

enum FeedbackError: Error {
    case unavailable
    case rateLimited
    case rejected
    case invalidResponse
}

@MainActor
final class FeedbackService {
    static let shared = FeedbackService()

    /// Info.plist key for the Alder project's own feedback endpoint. Alder
    /// ships no feedback service and never contacts the upstream Vorssaint
    /// service. Without this key the feedback form is not offered at all.
    static let endpointInfoKey = "AlderFeedbackEndpoint"

    /// Alder builds have no feedback endpoint unless one is configured for the
    /// project, so the settings card, menu button and command bar actions stay hidden.
    nonisolated static var isAvailable: Bool { configuredEndpoint() != nil }

    nonisolated static func configuredEndpoint(bundle: Bundle = .main) -> URL? {
        guard let raw = bundle.object(forInfoDictionaryKey: endpointInfoKey) as? String else { return nil }
        return sanitizedEndpoint(raw)
    }

    nonisolated static func sanitizedEndpoint(_ value: String) -> URL? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let components = URLComponents(string: trimmed),
              components.scheme?.lowercased() == "https",
              let host = components.host, !host.isEmpty,
              components.user == nil, components.password == nil,
              components.query == nil, components.fragment == nil else { return nil }
        return components.url
    }

    private let endpoint: URL?
    private let session: URLSession
    private let encoder = JSONEncoder()

    private init() {
        endpoint = Self.configuredEndpoint()
        let configuration = URLSessionConfiguration.ephemeral
        configuration.urlCache = nil
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        configuration.httpCookieAcceptPolicy = .never
        configuration.httpShouldSetCookies = false
        configuration.timeoutIntervalForRequest = 20
        configuration.timeoutIntervalForResource = 30
        configuration.waitsForConnectivity = false
        session = URLSession(configuration: configuration)
    }

    func submit(kind: FeedbackKind,
                message: String,
                diagnostics: FeedbackDiagnostics?) async throws {
        guard let endpoint else { throw FeedbackError.unavailable }
        let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.utf16.count >= 10, trimmed.utf16.count <= 2_000 else {
            throw FeedbackError.rejected
        }

        let body = try encoder.encode(FeedbackSubmission(
            kind: kind,
            message: trimmed,
            diagnostics: diagnostics
        ))
        guard body.count <= 8 * 1_024 else { throw FeedbackError.rejected }

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.httpBody = body
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("no-store", forHTTPHeaderField: "Cache-Control")

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw FeedbackError.unavailable
        }
        guard data.count <= 16 * 1_024, let http = response as? HTTPURLResponse else {
            throw FeedbackError.invalidResponse
        }
        switch http.statusCode {
        case 201:
            guard let payload = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let id = payload["id"] as? String,
                  id.range(of: "^[A-Za-z0-9_-]{32}$", options: .regularExpression) != nil
            else { throw FeedbackError.invalidResponse }
        case 429:
            throw FeedbackError.rateLimited
        case 500...599:
            throw FeedbackError.unavailable
        default:
            throw FeedbackError.rejected
        }
    }
}
