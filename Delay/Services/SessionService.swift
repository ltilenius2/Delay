import Foundation

@MainActor
final class SessionService {
    static let shared = SessionService()
    private var supabase: SupabaseService { .shared }

    private init() {}

    // MARK: - Focus Sessions

    func startSession(goal: String) async throws -> UUID {
        guard let userId = supabase.currentUserId else { throw AuthError.notAuthenticated }
        let session = DBSessionInsert(userId: userId, goal: goal)
        let result: DBSession = try await supabase.client
            .from("focus_sessions")
            .insert(session)
            .select()
            .single()
            .execute()
            .value
        return result.id
    }

    func endSession(id: UUID, verified: Bool) async throws {
        let update = DBSessionUpdate(
            endedAt: ISO8601DateFormatter().string(from: Date()),
            verified: verified
        )
        try await supabase.client
            .from("focus_sessions")
            .update(update)
            .eq("id", value: id.uuidString)
            .execute()
    }

    // MARK: - Streaks

    func fetchStreak() async throws -> StreakData {
        guard let userId = supabase.currentUserId else { throw AuthError.notAuthenticated }
        return try await supabase.client
            .from("streaks")
            .select()
            .eq("user_id", value: userId.uuidString)
            .single()
            .execute()
            .value
    }

    /// Updates the streak after a verified session completion.
    /// Returns the new current streak count.
    func updateStreak() async throws -> Int {
        guard let userId = supabase.currentUserId else { throw AuthError.notAuthenticated }

        var streak = try await fetchStreak()
        let today = Calendar.current.startOfDay(for: Date())

        if let lastDate = streak.lastCompletedDate {
            let lastDay = Calendar.current.startOfDay(for: lastDate)
            let daysBetween = Calendar.current.dateComponents([.day], from: lastDay, to: today).day ?? 0

            if daysBetween == 0 {
                // Already completed today — no change
                return streak.currentStreak
            } else if daysBetween == 1 {
                // Consecutive day — increment
                streak.currentStreak += 1
            } else {
                // Missed days — reset to 1
                streak.currentStreak = 1
            }
        } else {
            // First ever completion
            streak.currentStreak = 1
        }

        if streak.currentStreak > streak.longestStreak {
            streak.longestStreak = streak.currentStreak
        }

        let update = DBStreakUpdate(
            currentStreak: streak.currentStreak,
            longestStreak: streak.longestStreak,
            lastCompletedDate: today
        )

        try await supabase.client
            .from("streaks")
            .update(update)
            .eq("user_id", value: userId.uuidString)
            .execute()

        // Write to App Group for widget
        PersistenceService.shared.currentStreak = streak.currentStreak

        return streak.currentStreak
    }

    // MARK: - Today's Data

    /// Fetches the number of verified focus sessions completed today.
    func fetchFocusesToday() async throws -> Int {
        guard let userId = supabase.currentUserId else { throw AuthError.notAuthenticated }
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let iso = ISO8601DateFormatter()
        let sessions: [DBSession] = try await supabase.client
            .from("focus_sessions")
            .select()
            .eq("user_id", value: userId.uuidString)
            .eq("verified", value: true)
            .gte("started_at", value: iso.string(from: startOfDay))
            .execute()
            .value
        return sessions.count
    }

    /// Fetches total verified focus minutes today (sum of session durations).
    func fetchMinutesSavedToday() async throws -> Int {
        guard let userId = supabase.currentUserId else { throw AuthError.notAuthenticated }
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let iso = ISO8601DateFormatter()
        let sessions: [DBSession] = try await supabase.client
            .from("focus_sessions")
            .select()
            .eq("user_id", value: userId.uuidString)
            .eq("verified", value: true)
            .gte("started_at", value: iso.string(from: startOfDay))
            .not("ended_at", operator: .is, value: "null")
            .execute()
            .value

        let formatter = ISO8601DateFormatter()
        var totalMinutes = 0
        for session in sessions {
            guard let endStr = session.endedAt,
                  let start = formatter.date(from: session.startedAt),
                  let end = formatter.date(from: endStr) else { continue }
            totalMinutes += Int(end.timeIntervalSince(start) / 60)
        }
        return totalMinutes
    }

    /// Fetches dates with verified sessions in the last 30 days (for calendar card).
    func fetchCompletedDates() async throws -> Set<DateComponents> {
        guard let userId = supabase.currentUserId else { throw AuthError.notAuthenticated }
        let calendar = Calendar.current
        let thirtyDaysAgo = calendar.date(byAdding: .day, value: -30, to: Date())!
        let iso = ISO8601DateFormatter()
        let sessions: [DBSession] = try await supabase.client
            .from("focus_sessions")
            .select()
            .eq("user_id", value: userId.uuidString)
            .eq("verified", value: true)
            .gte("started_at", value: iso.string(from: thirtyDaysAgo))
            .execute()
            .value

        let formatter = ISO8601DateFormatter()
        var dates = Set<DateComponents>()
        for session in sessions {
            if let date = formatter.date(from: session.startedAt) {
                dates.insert(calendar.dateComponents([.year, .month, .day], from: date))
            }
        }
        return dates
    }

    /// Fetches daily focus session counts for the last 7 days (for bar chart).
    func fetchDailyFocusHistory() async throws -> [DailyFocusEntry] {
        guard let userId = supabase.currentUserId else { throw AuthError.notAuthenticated }
        let calendar = Calendar.current
        let sevenDaysAgo = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: Date()))!
        let iso = ISO8601DateFormatter()
        let sessions: [DBSession] = try await supabase.client
            .from("focus_sessions")
            .select()
            .eq("user_id", value: userId.uuidString)
            .eq("verified", value: true)
            .gte("started_at", value: iso.string(from: sevenDaysAgo))
            .execute()
            .value

        let formatter = ISO8601DateFormatter()
        let dayFormatter = DateFormatter()
        dayFormatter.dateFormat = "E"

        // Build a map of day -> count
        var countByDay: [String: Int] = [:]
        for session in sessions {
            if let date = formatter.date(from: session.startedAt) {
                let dayKey = dayFormatter.string(from: date)
                countByDay[dayKey, default: 0] += 1
            }
        }

        // Build entries for the last 7 days
        return (-6...0).map { offset in
            let date = calendar.date(byAdding: .day, value: offset, to: Date())!
            let label = dayFormatter.string(from: date)
            return DailyFocusEntry(label: label, count: countByDay[label] ?? 0)
        }
    }

    /// Fetches weekly verified session count.
    func fetchFocusesThisWeek() async throws -> Int {
        guard let userId = supabase.currentUserId else { throw AuthError.notAuthenticated }
        let calendar = Calendar.current
        let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date()))!
        let iso = ISO8601DateFormatter()
        let sessions: [DBSession] = try await supabase.client
            .from("focus_sessions")
            .select()
            .eq("user_id", value: userId.uuidString)
            .eq("verified", value: true)
            .gte("started_at", value: iso.string(from: startOfWeek))
            .execute()
            .value
        return sessions.count
    }

    // MARK: - Verification Count

    func fetchVerificationsThisMonth() async throws -> Int {
        guard let userId = supabase.currentUserId else { throw AuthError.notAuthenticated }

        let count: Int = try await supabase.client
            .rpc("verifications_this_month", params: ["uid": userId.uuidString])
            .execute()
            .value
        return count
    }
}

// MARK: - Database Models

struct DBSession: Codable {
    let id: UUID
    let userId: UUID
    let goal: String
    let startedAt: String
    let endedAt: String?
    let verified: Bool?

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case goal
        case startedAt = "started_at"
        case endedAt = "ended_at"
        case verified
    }
}

struct DBSessionInsert: Codable {
    let userId: UUID
    let goal: String

    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case goal
    }
}

struct DBSessionUpdate: Codable {
    let endedAt: String
    let verified: Bool

    enum CodingKeys: String, CodingKey {
        case endedAt = "ended_at"
        case verified
    }
}

struct StreakData: Codable {
    let userId: UUID
    var currentStreak: Int
    var longestStreak: Int
    var lastCompletedDate: Date?

    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case currentStreak = "current_streak"
        case longestStreak = "longest_streak"
        case lastCompletedDate = "last_completed_date"
    }
}

struct DBStreakUpdate: Codable {
    let currentStreak: Int
    let longestStreak: Int
    let lastCompletedDate: Date

    enum CodingKeys: String, CodingKey {
        case currentStreak = "current_streak"
        case longestStreak = "longest_streak"
        case lastCompletedDate = "last_completed_date"
    }
}
