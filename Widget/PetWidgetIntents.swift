//
//  PetWidgetIntents.swift
//  PetWidgetExtension
//
//  组件上的四个 AppIntent 按钮。全部跑在 Widget Extension 进程里，
//  所以按钮直接写 App Group，再触发组件刷新。
//

import AppIntents
import Foundation
import WidgetKit

private func reload() {
    WidgetCenter.shared.reloadAllTimelines()
}

struct FeedWidgetIntent: AppIntent {

    static var title: LocalizedStringResource = "喂食"
    static var isDiscoverable: Bool = false

    func perform() async throws -> some IntentResult {
        PetStore.shared.perform(.feed)
        reload()
        return .result()
    }
}

struct PetWidgetIntent: AppIntent {

    static var title: LocalizedStringResource = "抚摸"
    static var isDiscoverable: Bool = false

    func perform() async throws -> some IntentResult {
        PetStore.shared.perform(.pet)
        reload()
        return .result()
    }
}

struct PlayWidgetIntent: AppIntent {

    static var title: LocalizedStringResource = "玩耍"
    static var isDiscoverable: Bool = false

    func perform() async throws -> some IntentResult {
        PetStore.shared.perform(.play)
        reload()
        return .result()
    }
}

struct OpenChatIntent: AppIntent {

    static var title: LocalizedStringResource = "打开聊天"
    static var isDiscoverable: Bool = false
    static var openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult {
        // 主 App 回到前台后会读到这个标记并切到聊天页
        PetStore.shared.wantsChat = true
        return .result()
    }
}
