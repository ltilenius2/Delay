import Foundation

@MainActor
final class RulesService {
    static let shared = RulesService()
    private var supabase: SupabaseService { .shared }

    private init() {}

    // MARK: - CRUD

    func fetchRules() async throws -> [Rule] {
        guard let userId = supabase.currentUserId else { throw AuthError.notAuthenticated }
        let dbRules: [DBRule] = try await supabase.client
            .from("rules")
            .select()
            .eq("user_id", value: userId.uuidString)
            .order("created_at")
            .execute()
            .value
        return dbRules.map { $0.toRule() }
    }

    func createRule(_ rule: Rule) async throws {
        guard let userId = supabase.currentUserId else { throw AuthError.notAuthenticated }
        let dbRule = DBRule.from(rule: rule, userId: userId)
        try await supabase.client
            .from("rules")
            .insert(dbRule)
            .execute()
    }

    func updateRule(_ rule: Rule) async throws {
        guard supabase.currentUserId != nil else { throw AuthError.notAuthenticated }
        let update = DBRuleUpdate(
            name: rule.name,
            category: rule.category.rawValue,
            minuteLimit: rule.minuteLimit,
            intensity: rule.intensity.rawValue,
            isEnabled: rule.isEnabled
        )
        try await supabase.client
            .from("rules")
            .update(update)
            .eq("id", value: rule.id.uuidString)
            .execute()
    }

    func deleteRule(_ rule: Rule) async throws {
        guard supabase.currentUserId != nil else { throw AuthError.notAuthenticated }
        try await supabase.client
            .from("rules")
            .delete()
            .eq("id", value: rule.id.uuidString)
            .execute()
    }
}

// MARK: - Database Models

struct DBRule: Codable {
    let id: UUID
    let userId: UUID
    let name: String
    let category: String
    let minuteLimit: Int
    let intensity: String
    let isEnabled: Bool
    let createdAt: String?
    let updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case name
        case category
        case minuteLimit = "minute_limit"
        case intensity
        case isEnabled = "is_enabled"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }

    func toRule() -> Rule {
        Rule(
            id: id,
            name: name,
            category: AppCategory(rawValue: category) ?? .other,
            minuteLimit: minuteLimit,
            intensity: BlockIntensity(rawValue: intensity) ?? .nudge,
            isEnabled: isEnabled
        )
    }

    static func from(rule: Rule, userId: UUID) -> DBRule {
        DBRule(
            id: rule.id,
            userId: userId,
            name: rule.name,
            category: rule.category.rawValue,
            minuteLimit: rule.minuteLimit,
            intensity: rule.intensity.rawValue,
            isEnabled: rule.isEnabled,
            createdAt: nil,
            updatedAt: nil
        )
    }
}

struct DBRuleUpdate: Codable {
    let name: String
    let category: String
    let minuteLimit: Int
    let intensity: String
    let isEnabled: Bool

    enum CodingKeys: String, CodingKey {
        case name
        case category
        case minuteLimit = "minute_limit"
        case intensity
        case isEnabled = "is_enabled"
    }
}
