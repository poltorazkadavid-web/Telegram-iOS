import Foundation

/// Wulfgram's own UI strings, in Russian and English. Kept out of the localization files, which come from Telegram's
/// translation platform and are replaced on every language-pack update. Callers pass the app's language code
/// (`PresentationStrings.primaryComponent.languageCode`).
public struct WulfgramStrings {
    public let isRussian: Bool

    public init(languageCode: String) {
        let code = languageCode.lowercased()
        self.isRussian = code.hasPrefix("ru") || code.hasPrefix("uk") || code.hasPrefix("be")
    }

    private func t(_ ru: String, _ en: String) -> String {
        return self.isRussian ? ru : en
    }

    public var deletedLabel: String { return t("удалено", "deleted") }
    public var editHistoryTitle: String { return t("История изменений", "Edit History") }
    public var editHistoryCurrent: String { return t("Сейчас", "Now") }
    public var editHistoryReplaced: String { return t("до", "before") }

    public var settingsTitle: String { return "Wulfgram" }
    public var settingsMessagesHeader: String { return t("СООБЩЕНИЯ", "MESSAGES") }
    public var keepDeleted: String { return t("Сохранять удалённые", "Keep Deleted Messages") }
    public var keepEditHistory: String { return t("Сохранять историю правок", "Keep Edit History") }
    public var keepSelfDestructing: String { return t("Сохранять исчезающие медиа", "Keep Self-Destructing Media") }
    public var messagesFooter: String { return t("Удалённые собеседником сообщения остаются в чате полупрозрачными с пометкой «удалено». Всё хранится только на этом устройстве.", "Messages deleted by others stay in the chat, half-transparent and marked \"deleted\". Everything is kept on this device only.") }

    public var ghostHeader: String { return t("РЕЖИМ ПРИЗРАКА", "GHOST MODE") }
    public var ghostAll: String { return t("Режим призрака", "Ghost Mode") }
    public var ghostNoRead: String { return t("Не отправлять «прочитано»", "Don't Send Read Receipts") }
    public var ghostOffline: String { return t("Всегда «не в сети»", "Always Appear Offline") }
    public var ghostNoTyping: String { return t("Не показывать «печатает»", "Hide Typing") }
    public var ghostNoStories: String { return t("Смотреть истории тайно", "View Stories Anonymously") }
    public var ghostFooter: String { return t("Сообщения отмечаются прочитанными только у вас. Если вы ответите в чате, собеседник всё равно увидит, что вы были в сети.", "Chats are marked as read on this device only. Replying in a chat still shows the other side you were online.") }

    public var otherHeader: String { return t("ПРОЧЕЕ", "OTHER") }
    public var hideAds: String { return t("Скрывать рекламу в каналах", "Hide Sponsored Messages") }

    public var appearanceHeader: String { return t("ОФОРМЛЕНИЕ", "APPEARANCE") }
    public var themes: String { return t("Темы и цвета", "Themes and Colors") }
    public var fontHeader: String { return t("ШРИФТ", "FONT") }
    public var fontSystem: String { return t("Системный", "System") }
    public var fontFooter: String { return t("Шрифт применится после перезапуска приложения.", "The font applies after the app restarts.") }
}
