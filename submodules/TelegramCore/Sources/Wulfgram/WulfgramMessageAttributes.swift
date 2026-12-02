import Foundation
import Postbox

/// Marks a message the server deleted that Wulfgram kept on this device. Local only: never sent, and a message
/// carrying it is drawn half-transparent with a "deleted" label.
public final class WulfgramDeletedMessageAttribute: MessageAttribute {
    /// When the deletion arrived (unix time).
    public let date: Int32

    public init(date: Int32) {
        self.date = date
    }

    required public init(decoder: PostboxDecoder) {
        self.date = decoder.decodeInt32ForKey("d", orElse: 0)
    }

    public func encode(_ encoder: PostboxEncoder) {
        encoder.encodeInt32(self.date, forKey: "d")
    }
}

/// The earlier texts of an edited message, oldest first, each with the time it was replaced. Local only.
public final class WulfgramEditHistoryMessageAttribute: MessageAttribute {
    public struct Entry: Equatable {
        public let text: String
        /// When this text was replaced by the next one (unix time).
        public let replacedAt: Int32

        public init(text: String, replacedAt: Int32) {
            self.text = text
            self.replacedAt = replacedAt
        }
    }

    /// Kept per message, so a message edited hundreds of times cannot grow without bound.
    public static let maxEntries = 50

    public let entries: [Entry]

    public init(entries: [Entry]) {
        self.entries = Array(entries.suffix(WulfgramEditHistoryMessageAttribute.maxEntries))
    }

    required public init(decoder: PostboxDecoder) {
        let texts = decoder.decodeStringArrayForKey("t")
        let dates = decoder.decodeInt32ArrayForKey("d")
        var entries: [Entry] = []
        for i in 0 ..< min(texts.count, dates.count) {
            entries.append(Entry(text: texts[i], replacedAt: dates[i]))
        }
        self.entries = entries
    }

    public func encode(_ encoder: PostboxEncoder) {
        encoder.encodeStringArray(self.entries.map(\.text), forKey: "t")
        encoder.encodeInt32Array(self.entries.map(\.replacedAt), forKey: "d")
    }

    public func withAppended(_ entry: Entry) -> WulfgramEditHistoryMessageAttribute {
        return WulfgramEditHistoryMessageAttribute(entries: self.entries + [entry])
    }
}

public extension Message {
    /// Set when the server deleted this message and Wulfgram kept it.
    var wulfgramDeletedAttribute: WulfgramDeletedMessageAttribute? {
        for attribute in self.attributes {
            if let attribute = attribute as? WulfgramDeletedMessageAttribute {
                return attribute
            }
        }
        return nil
    }

    var wulfgramIsDeleted: Bool {
        return self.wulfgramDeletedAttribute != nil
    }

    var wulfgramEditHistory: WulfgramEditHistoryMessageAttribute? {
        for attribute in self.attributes {
            if let attribute = attribute as? WulfgramEditHistoryMessageAttribute {
                return attribute
            }
        }
        return nil
    }
}

public extension EngineMessage {
    var wulfgramIsDeleted: Bool {
        return self._asMessage().wulfgramIsDeleted
    }

    var wulfgramEditHistory: WulfgramEditHistoryMessageAttribute? {
        return self._asMessage().wulfgramEditHistory
    }
}
