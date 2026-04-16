import Foundation

/// Reads API keys from Secrets.plist (bundled resource, gitignored).
///
/// Setup:
///   cp Delay/Resources/Secrets.example.plist Delay/Resources/Secrets.plist
///   Then fill in your real values.
enum Config {
    private static let secrets: [String: String] = {
        guard let url = Bundle.main.url(forResource: "Secrets", withExtension: "plist"),
              let data = try? Data(contentsOf: url),
              let dict = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: String] else {
            fatalError("Secrets.plist not found. Copy Secrets.example.plist → Secrets.plist and add your keys.")
        }
        return dict
    }()

    static var supabaseURL: String {
        guard let value = secrets["SUPABASE_URL"], !value.contains("your-") else {
            fatalError("SUPABASE_URL not set in Secrets.plist")
        }
        return value
    }

    static var supabaseAnonKey: String {
        guard let value = secrets["SUPABASE_ANON_KEY"], !value.contains("your-") else {
            fatalError("SUPABASE_ANON_KEY not set in Secrets.plist")
        }
        return value
    }

    static var anthropicAPIKey: String {
        guard let value = secrets["ANTHROPIC_API_KEY"], !value.contains("your-") else {
            fatalError("ANTHROPIC_API_KEY not set in Secrets.plist")
        }
        return value
    }

    static var revenueCatAPIKey: String {
        guard let value = secrets["REVENUECAT_API_KEY"], !value.contains("your-") else {
            fatalError("REVENUECAT_API_KEY not set in Secrets.plist")
        }
        return value
    }
}
