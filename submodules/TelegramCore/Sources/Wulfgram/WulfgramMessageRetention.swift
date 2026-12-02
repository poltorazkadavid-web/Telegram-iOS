import Foundation
import Postbox

/// Keeps messages that the server deletes: instead of removing them from Postbox, Wulfgram tags them with
/// `WulfgramDeletedMessageAttribute` and leaves them (and their cached media) where they are.
///
/// Only *received* deletions come through here (`updateDeleteMessages`, `updateDeleteChannelMessages`, and a history
/// fill's confirmation that a stored message is gone). A deletion the user makes in this app goes through
/// `deleteMessagesInteractively` and removes the message as usual.
enum WulfgramMessageRetention {
    private static func storeMessage(_ message: Message, attributes: [MessageAttribute]) -> StoreMessage {
        var storeForwardInfo: StoreMessageForwardInfo?
        if let forwardInfo = message.forwardInfo {
            storeForwardInfo = StoreMessageForwardInfo(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
        }
        return StoreMessage(id: message.id, customStableId: nil, globallyUniqueId: message.globallyUniqueId, groupingKey: message.groupingKey, threadId: message.threadId, timestamp: message.timestamp, flags: StoreMessageFlags(message.flags), tags: message.tags, globalTags: message.globalTags, localTags: message.localTags, forwardInfo: storeForwardInfo, authorId: message.author?.id, text: message.text, attributes: attributes, media: message.media)
    }

    /// Whether a message of this kind is worth keeping: a cloud message with content, not a service message.
    private static func canRetain(_ message: Message) -> Bool {
        if message.id.namespace != Namespaces.Message.Cloud {
            return false
        }
        for media in message.media {
            if media is TelegramMediaAction {
                return false
            }
        }
        return true
    }

    /// Whether `id` is a message Wulfgram already keeps as deleted. A history fill leaves such a message out of its
    /// confirmation, or every fill would ask the server about it again.
    static func isRetainedDeleted(transaction: Transaction, id: MessageId) -> Bool {
        guard let message = transaction.getMessage(id) else {
            return false
        }
        return message.wulfgramIsDeleted
    }

    /// Tags each of `ids` that can be kept as deleted, and returns the rest: the ids the caller still deletes.
    static func retain(transaction: Transaction, ids: [MessageId]) -> [MessageId] {
        if !WulfgramSettings.keepDeletedMessages {
            return ids
        }
        let now = Int32(Date().timeIntervalSince1970)
        var remaining: [MessageId] = []
        for id in ids {
            guard let message = transaction.getMessage(id), self.canRetain(message) else {
                remaining.append(id)
                continue
            }
            if message.wulfgramIsDeleted {
                continue
            }
            var attributes = message.attributes
            attributes.append(WulfgramDeletedMessageAttribute(date: now))
            transaction.updateMessage(id, update: { current in
                return .update(self.storeMessage(current, attributes: attributes))
            })
        }
        return remaining
    }

    /// The global-id form of `retain`: returns the global ids the caller still deletes.
    static func retain(transaction: Transaction, globalIds: [Int32]) -> [Int32] {
        if !WulfgramSettings.keepDeletedMessages {
            return globalIds
        }
        var remaining: [Int32] = []
        for globalId in globalIds {
            let ids = transaction.messageIdsForGlobalIds([globalId])
            if ids.isEmpty {
                // Nothing stored under it: the caller's delete keeps its counter bookkeeping.
                remaining.append(globalId)
                continue
            }
            if !self.retain(transaction: transaction, ids: ids).isEmpty {
                remaining.append(globalId)
            }
        }
        return remaining
    }

    /// Adds `previous`'s text to the edit history of `updated` when the text changed, and carries over the local
    /// attributes a server edit would drop (the history itself, a deletion mark).
    static func mergeEdit(previous: Message, updated: StoreMessage) -> StoreMessage {
        var extra: [MessageAttribute] = []
        var history = previous.wulfgramEditHistory
        if WulfgramSettings.keepEditHistory, previous.text != updated.text, !previous.text.isEmpty {
            let entry = WulfgramEditHistoryMessageAttribute.Entry(text: previous.text, replacedAt: Int32(Date().timeIntervalSince1970))
            history = history?.withAppended(entry) ?? WulfgramEditHistoryMessageAttribute(entries: [entry])
        }
        if let history {
            extra.append(history)
        }
        if let deleted = previous.wulfgramDeletedAttribute {
            extra.append(deleted)
        }
        if extra.isEmpty {
            return updated
        }
        var attributes = updated.attributes.filter { !($0 is WulfgramEditHistoryMessageAttribute) && !($0 is WulfgramDeletedMessageAttribute) }
        attributes.append(contentsOf: extra)
        return updated.withUpdatedAttributes(attributes)
    }
}
