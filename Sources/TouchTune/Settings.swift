import AppKit

enum Language: String, CaseIterable {
    case fr, en, zh, ru

    var name: String {
        switch self {
        case .fr: "Français"
        case .en: "English"
        case .zh: "简体中文"
        case .ru: "Русский"
        }
    }

    /// The first language of the Mac's list that TouchTune speaks, or English.
    static func automatic(_ preferred: [String] = Locale.preferredLanguages) -> Language {
        preferred.lazy.compactMap { Language(rawValue: String($0.prefix { $0 != "-" && $0 != "_" })) }.first ?? .en
    }
}

/// What the user chose, kept between launches.
enum Settings {
    static let defaultColor = "#FF2D55"
    private static let store = UserDefaults.standard

    /// Nil: follow the Mac's language.
    static var language: Language? {
        get { store.string(forKey: "language").flatMap(Language.init) }
        set { store.set(newValue?.rawValue, forKey: "language") }
    }

    static var color: NSColor {
        get { store.string(forKey: "color").flatMap(NSColor.init(hex:)) ?? NSColor(hex: defaultColor)! }
        set { store.set(newValue.hex, forKey: "color") }
    }

    /// Fill the bar with the cover's colors instead of `color`.
    static var usesCoverColor: Bool {
        get { store.bool(forKey: "coverColor") }
        set { store.set(newValue, forKey: "coverColor") }
    }
}

extension NSColor {
    convenience init?(hex: String) {
        let digits = hex.drop { $0 == "#" }
        guard digits.count == 6, let v = Int(digits, radix: 16) else { return nil }
        self.init(srgbRed: Double(v >> 16) / 255, green: Double(v >> 8 & 255) / 255, blue: Double(v & 255) / 255, alpha: 1)
    }

    var hex: String {
        guard let c = usingColorSpace(.sRGB) else { return Settings.defaultColor }
        let v = [c.redComponent, c.greenComponent, c.blueComponent].map { Int((min(max($0, 0), 1) * 255).rounded()) }
        return String(format: "#%02X%02X%02X", v[0], v[1], v[2])
    }
}
