import Foundation
import UIKit
import Display
import SwiftSignalKit
import TelegramCore
import TelegramPresentationData
import ItemListUI
import PresentationDataUtils
import AccountContext

private final class WulfgramSettingsControllerArguments {
    let toggle: (WulfgramSettings.Key, Bool) -> Void
    let toggleGhostMode: (Bool) -> Void
    let openThemes: () -> Void
    let selectFont: (String?) -> Void

    init(toggle: @escaping (WulfgramSettings.Key, Bool) -> Void, toggleGhostMode: @escaping (Bool) -> Void, openThemes: @escaping () -> Void, selectFont: @escaping (String?) -> Void) {
        self.toggle = toggle
        self.toggleGhostMode = toggleGhostMode
        self.openThemes = openThemes
        self.selectFont = selectFont
    }
}

private enum WulfgramSettingsSection: Int32 {
    case messages
    case ghost
    case other
    case appearance
    case font
}

/// Font families that ship with iOS. nil is the system font.
private let wulfgramFontFamilies: [String] = [
    "Avenir Next",
    "Helvetica Neue",
    "Georgia",
    "Gill Sans",
    "Menlo",
    "Noteworthy",
    "Chalkboard SE",
    "Optima"
]

private enum WulfgramSettingsEntry: ItemListNodeEntry {
    case messagesHeader(String)
    case toggle(Int32, WulfgramSettings.Key, String, Bool, WulfgramSettingsSection)
    case messagesFooter(String)
    case ghostHeader(String)
    case ghostAll(String, Bool)
    case ghostFooter(String)
    case otherHeader(String)
    case appearanceHeader(String)
    case themes(String)
    case fontHeader(String)
    case font(Int32, String, String?, Bool)
    case fontFooter(String)

    var section: ItemListSectionId {
        switch self {
        case .messagesHeader, .messagesFooter:
            return WulfgramSettingsSection.messages.rawValue
        case let .toggle(_, _, _, _, section):
            return section.rawValue
        case .ghostHeader, .ghostAll, .ghostFooter:
            return WulfgramSettingsSection.ghost.rawValue
        case .otherHeader:
            return WulfgramSettingsSection.other.rawValue
        case .appearanceHeader, .themes:
            return WulfgramSettingsSection.appearance.rawValue
        case .fontHeader, .font, .fontFooter:
            return WulfgramSettingsSection.font.rawValue
        }
    }

    var stableId: Int32 {
        switch self {
        case .messagesHeader:
            return 0
        case let .toggle(id, _, _, _, _):
            return id
        case .messagesFooter:
            return 99
        case .ghostHeader:
            return 100
        case .ghostAll:
            return 101
        case .ghostFooter:
            return 199
        case .otherHeader:
            return 200
        case .appearanceHeader:
            return 300
        case .themes:
            return 301
        case .fontHeader:
            return 400
        case let .font(id, _, _, _):
            return id
        case .fontFooter:
            return 499
        }
    }

    static func ==(lhs: WulfgramSettingsEntry, rhs: WulfgramSettingsEntry) -> Bool {
        switch lhs {
        case let .messagesHeader(a):
            if case let .messagesHeader(b) = rhs { return a == b }
        case let .toggle(id, key, title, value, section):
            if case let .toggle(id2, key2, title2, value2, section2) = rhs { return id == id2 && key == key2 && title == title2 && value == value2 && section == section2 }
        case let .messagesFooter(a):
            if case let .messagesFooter(b) = rhs { return a == b }
        case let .ghostHeader(a):
            if case let .ghostHeader(b) = rhs { return a == b }
        case let .ghostAll(a, v):
            if case let .ghostAll(b, w) = rhs { return a == b && v == w }
        case let .ghostFooter(a):
            if case let .ghostFooter(b) = rhs { return a == b }
        case let .otherHeader(a):
            if case let .otherHeader(b) = rhs { return a == b }
        case let .appearanceHeader(a):
            if case let .appearanceHeader(b) = rhs { return a == b }
        case let .themes(a):
            if case let .themes(b) = rhs { return a == b }
        case let .fontHeader(a):
            if case let .fontHeader(b) = rhs { return a == b }
        case let .font(id, title, family, checked):
            if case let .font(id2, title2, family2, checked2) = rhs { return id == id2 && title == title2 && family == family2 && checked == checked2 }
        case let .fontFooter(a):
            if case let .fontFooter(b) = rhs { return a == b }
        }
        return false
    }

    static func <(lhs: WulfgramSettingsEntry, rhs: WulfgramSettingsEntry) -> Bool {
        if lhs.section != rhs.section {
            return lhs.section < rhs.section
        }
        return lhs.stableId < rhs.stableId
    }

    func item(presentationData: ItemListPresentationData, arguments: Any) -> ListViewItem {
        let arguments = arguments as! WulfgramSettingsControllerArguments
        switch self {
        case let .messagesHeader(text), let .ghostHeader(text), let .otherHeader(text), let .appearanceHeader(text), let .fontHeader(text):
            return ItemListSectionHeaderItem(presentationData: presentationData, text: text, sectionId: self.section)
        case let .toggle(_, key, title, value, _):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: title, value: value, sectionId: self.section, style: .blocks, updated: { value in
                arguments.toggle(key, value)
            })
        case let .ghostAll(title, value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: title, value: value, sectionId: self.section, style: .blocks, updated: { value in
                arguments.toggleGhostMode(value)
            })
        case let .messagesFooter(text), let .ghostFooter(text), let .fontFooter(text):
            return ItemListTextItem(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        case let .themes(title):
            return ItemListDisclosureItem(presentationData: presentationData, systemStyle: .glass, title: title, label: "", sectionId: self.section, style: .blocks, action: {
                arguments.openThemes()
            })
        case let .font(_, title, family, checked):
            return ItemListCheckboxItem(presentationData: presentationData, systemStyle: .glass, title: title, style: .left, checked: checked, zeroSeparatorInsets: false, sectionId: self.section, action: {
                arguments.selectFont(family)
            })
        }
    }
}

private func wulfgramSettingsEntries(strings: WulfgramStrings) -> [WulfgramSettingsEntry] {
    var entries: [WulfgramSettingsEntry] = []

    entries.append(.messagesHeader(strings.settingsMessagesHeader))
    entries.append(.toggle(1, .keepDeletedMessages, strings.keepDeleted, WulfgramSettings.keepDeletedMessages, .messages))
    entries.append(.toggle(2, .keepEditHistory, strings.keepEditHistory, WulfgramSettings.keepEditHistory, .messages))
    entries.append(.toggle(3, .keepSelfDestructingMedia, strings.keepSelfDestructing, WulfgramSettings.keepSelfDestructingMedia, .messages))
    entries.append(.messagesFooter(strings.messagesFooter))

    entries.append(.ghostHeader(strings.ghostHeader))
    entries.append(.ghostAll(strings.ghostAll, WulfgramSettings.isGhostModeEnabled))
    entries.append(.toggle(102, .ghostNoReadReceipts, strings.ghostNoRead, WulfgramSettings.ghostNoReadReceipts, .ghost))
    entries.append(.toggle(103, .ghostOffline, strings.ghostOffline, WulfgramSettings.ghostOffline, .ghost))
    entries.append(.toggle(104, .ghostNoTyping, strings.ghostNoTyping, WulfgramSettings.ghostNoTyping, .ghost))
    entries.append(.toggle(105, .ghostNoStoryViews, strings.ghostNoStories, WulfgramSettings.ghostNoStoryViews, .ghost))
    entries.append(.ghostFooter(strings.ghostFooter))

    entries.append(.otherHeader(strings.otherHeader))
    entries.append(.toggle(201, .hideSponsoredMessages, strings.hideAds, WulfgramSettings.hideSponsoredMessages, .other))

    entries.append(.appearanceHeader(strings.appearanceHeader))
    entries.append(.themes(strings.themes))

    entries.append(.fontHeader(strings.fontHeader))
    let currentFont = WulfgramSettings.fontFamily
    entries.append(.font(401, strings.fontSystem, nil, currentFont == nil))
    for (i, family) in wulfgramFontFamilies.enumerated() {
        entries.append(.font(402 + Int32(i), family, family, currentFont == family))
    }
    entries.append(.fontFooter(strings.fontFooter))

    return entries
}

/// Settings ▸ Wulfgram.
public func wulfgramSettingsController(context: AccountContext) -> ViewController {
    // The settings live in UserDefaults; this counter re-renders the list after each change.
    let revision = ValuePromise<Int>(0, ignoreRepeated: true)
    var revisionValue = 0
    let bump: () -> Void = {
        revisionValue += 1
        revision.set(revisionValue)
    }

    var pushControllerImpl: ((ViewController) -> Void)?

    let arguments = WulfgramSettingsControllerArguments(
        toggle: { key, value in
            WulfgramSettings.set(key, value)
            bump()
        },
        toggleGhostMode: { value in
            WulfgramSettings.setGhostMode(value)
            bump()
        },
        openThemes: {
            pushControllerImpl?(themeSettingsController(context: context))
        },
        selectFont: { family in
            WulfgramSettings.fontFamily = family
            bump()
        }
    )

    let signal = combineLatest(queue: .mainQueue(), context.sharedContext.presentationData, revision.get())
    |> map { presentationData, _ -> (ItemListControllerState, (ItemListNodeState, Any)) in
        let strings = WulfgramStrings(languageCode: presentationData.strings.primaryComponent.languageCode)
        let controllerState = ItemListControllerState(presentationData: ItemListPresentationData(presentationData), title: .text(strings.settingsTitle), leftNavigationButton: nil, rightNavigationButton: nil, backNavigationButton: ItemListBackButton(title: presentationData.strings.Common_Back))
        let listState = ItemListNodeState(presentationData: ItemListPresentationData(presentationData), entries: wulfgramSettingsEntries(strings: strings), style: .blocks, animateChanges: false)
        return (controllerState, (listState, arguments))
    }

    let controller = ItemListController(context: context, state: signal)
    pushControllerImpl = { [weak controller] c in
        controller?.push(c)
    }
    return controller
}
