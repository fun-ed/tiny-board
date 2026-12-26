import Foundation

public enum AppInfo {
    public static let name = "TinyBoard"
    public static let defaultVersion = "0.3.2"
    public static let repositoryURLString = "https://github.com/fun-ed/tiny-board"
    public static let repositoryURL = URL(string: repositoryURLString)!

    public static var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? defaultVersion
    }

    public static var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }

    public static var versionLabel: String {
        "\(name) v\(version)"
    }
}
