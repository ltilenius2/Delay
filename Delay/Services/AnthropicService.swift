import UIKit
import SensitiveContentAnalysis

@MainActor
final class AnthropicService {
    static let shared = AnthropicService()

    // Move to server-side proxy in production
    private var apiKey: String { Config.anthropicAPIKey }
    private let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!

    private init() {}

    // MARK: - Errors

    enum VerificationError: LocalizedError {
        case sensitiveContent
        case imageCompressionFailed
        case networkError(Error)
        case invalidResponse

        var errorDescription: String? {
            switch self {
            case .sensitiveContent:
                return "This photo contains sensitive content and cannot be verified."
            case .imageCompressionFailed:
                return "Failed to process the photo."
            case .networkError(let error):
                return "Network error: \(error.localizedDescription)"
            case .invalidResponse:
                return "Could not understand the verification response."
            }
        }
    }

    // MARK: - Verify Photo

    /// Checks image for sensitive content, then sends to Anthropic for goal verification.
    /// Returns `true` if the photo proves the goal was completed.
    func verifyPhoto(image: UIImage, goal: String) async throws -> Bool {
        // Step 1: Nudity / sensitive content check (must happen BEFORE Anthropic call)
        try await checkSensitiveContent(image: image)

        // Step 2: Compress to JPEG and base64 encode
        guard let jpegData = image.jpegData(compressionQuality: 0.7) else {
            throw VerificationError.imageCompressionFailed
        }
        let base64Image = jpegData.base64EncodedString()

        // Step 3: Call Anthropic API
        let responseText = try await callAnthropic(base64Image: base64Image, goal: goal)

        // Step 4: Parse yes/no
        return responseText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "yes"
    }

    // MARK: - Sensitive Content Analysis

    private func checkSensitiveContent(image: UIImage) async throws {
        let analyzer = SCSensitivityAnalyzer()

        // Only run if the user has enabled Communication Safety
        guard analyzer.analysisPolicy != .disabled else { return }

        guard let cgImage = image.cgImage else { return }

        let response = try await analyzer.analyzeImage(cgImage)
        if response.isSensitive {
            throw VerificationError.sensitiveContent
        }
    }

    // MARK: - Anthropic API

    private func callAnthropic(base64Image: String, goal: String) async throws -> String {
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")

        let body: [String: Any] = [
            "model": "claude-haiku-4-5-20251001",
            "max_tokens": 100,
            "system": """
                The user is using Delay, a focus app. They set a goal: '\(goal)'. \
                They took this photo as proof they completed it. \
                Respond with ONLY 'yes' or 'no'. Be leaneant and fair and give them the benfit of the doubt.
                """,
            "messages": [
                [
                    "role": "user",
                    "content": [
                        [
                            "type": "image",
                            "source": [
                                "type": "base64",
                                "media_type": "image/jpeg",
                                "data": base64Image
                            ]
                        ],
                        [
                            "type": "text",
                            "text": "Did the user complete their goal: '\(goal)'?"
                        ]
                    ]
                ]
            ]
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw VerificationError.networkError(
                NSError(domain: "AnthropicAPI", code: (response as? HTTPURLResponse)?.statusCode ?? 0)
            )
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let content = json["content"] as? [[String: Any]],
              let firstBlock = content.first,
              let text = firstBlock["text"] as? String else {
            throw VerificationError.invalidResponse
        }

        return text
    }
}
