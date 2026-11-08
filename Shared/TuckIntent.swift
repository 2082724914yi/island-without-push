#if canImport(ActivityKit) && canImport(AppIntents)
import ActivityKit
import AppIntents
import Foundation

/// The small 收起 button on the lock-screen card. A LiveActivityIntent runs in the App's process (the
/// extension only draws the button), so it can read the App's server address and key.
/// It tells the server hide=true first — otherwise the next poll answer would raise the island again —
/// then ends the activity. The island comes back the usual way: open the App, then leave it.
@available(iOS 17.0, *)
struct TuckIslandIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "收起小衍"

    func perform() async throws -> some IntentResult {
        await Self.tellServer()
        for activity in Activity<IslandAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
        return .result()
    }

    private static func tellServer() async {
        let defaults = UserDefaults.standard
        let raw = (defaults.string(forKey: "server.url") ?? "").trimmingCharacters(in: .whitespaces)
        let token = (defaults.string(forKey: "server.token") ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard let base = URL(string: raw), !token.isEmpty else { return }
        var request = URLRequest(url: base.appendingPathComponent("set"))
        request.httpMethod = "POST"
        request.timeoutInterval = 8
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = Data(#"{"hide":true}"#.utf8)
        _ = try? await URLSession.shared.data(for: request)
    }
}
#endif
