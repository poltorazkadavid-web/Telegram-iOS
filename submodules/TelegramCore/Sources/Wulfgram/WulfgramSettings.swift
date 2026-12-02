import Foundation

/// Wulfgram's own switches. Stored in `UserDefaults` (not the account's Postbox), so TelegramCore, the UI modules and
/// `Display` (which cannot import TelegramCore and reads the font key directly) all see the same values without a
/// signal. Read on every check, so a change applies at once, except the font, which applies on the next launch.
public final class WulfgramSettings {
    public enum Key: String, CaseIterable {
        case keepDeletedMessages = "wulfgram.keepDeletedMessages"
        case keepEditHistory = "wulfgram.keepEditHistory"
        case ghostNoReadReceipts = "wulfgram.ghost.noReadReceipts"
        case ghostOffline = "wulfgram.ghost.offline"
        case ghostNoTyping = "wulfgram.ghost.noTyping"
        case ghostNoStoryViews = "wulfgram.ghost.noStoryViews"
        case keepSelfDestructingMedia = "wulfgram.keepSelfDestructingMedia"
        case hideSponsoredMessages = "wulfgram.hideSponsoredMessages"
    }

    /// The font family's key; `Display/Source/Font.swift` reads the same literal.
    public static let fontFamilyKey = "wulfgram.fontFamily"

    /// Values a fresh install starts with.
    private static let defaults: [Key: Bool] = [
        .keepDeletedMessages: true,
        .keepEditHistory: true,
        .ghostNoReadReceipts: false,
        .ghostOffline: false,
        .ghostNoTyping: false,
        .ghostNoStoryViews: false,
        .keepSelfDestructingMedia: true,
        .hideSponsoredMessages: true
    ]

    private static var store: UserDefaults {
        return UserDefaults.standard
    }

    public static func get(_ key: Key) -> Bool {
        if let value = self.store.object(forKey: key.rawValue) as? Bool {
            return value
        }
        return self.defaults[key] ?? false
    }

    public static func set(_ key: Key, _ value: Bool) {
        self.store.set(value, forKey: key.rawValue)
    }

    public static var fontFamily: String? {
        get {
            return self.store.string(forKey: self.fontFamilyKey)
        }
        set {
            if let newValue, !newValue.isEmpty {
                self.store.set(newValue, forKey: self.fontFamilyKey)
            } else {
                self.store.removeObject(forKey: self.fontFamilyKey)
            }
        }
    }

    public static var keepDeletedMessages: Bool { return self.get(.keepDeletedMessages) }
    public static var keepEditHistory: Bool { return self.get(.keepEditHistory) }
    public static var ghostNoReadReceipts: Bool { return self.get(.ghostNoReadReceipts) }
    public static var ghostOffline: Bool { return self.get(.ghostOffline) }
    public static var ghostNoTyping: Bool { return self.get(.ghostNoTyping) }
    public static var ghostNoStoryViews: Bool { return self.get(.ghostNoStoryViews) }
    public static var keepSelfDestructingMedia: Bool { return self.get(.keepSelfDestructingMedia) }
    public static var hideSponsoredMessages: Bool { return self.get(.hideSponsoredMessages) }

    /// Ghost mode is "on" when every one of its parts is.
    public static var isGhostModeEnabled: Bool {
        return self.ghostNoReadReceipts && self.ghostOffline && self.ghostNoTyping && self.ghostNoStoryViews
    }

    public static func setGhostMode(_ value: Bool) {
        self.set(.ghostNoReadReceipts, value)
        self.set(.ghostOffline, value)
        self.set(.ghostNoTyping, value)
        self.set(.ghostNoStoryViews, value)
    }
}
