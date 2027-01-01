//
//  PetStore.swift
//  PetWidget
//
//  App Group 共享状态：主 App 与 Widget Extension 都通过 UserDefaults(suiteName:) 读写同一份 PetState。
//
//  ⚠️ appGroupID 必须与你自签用的描述文件（mobileprovision）里的 App Group 完全一致，
//     主 App 和 Widget Extension 两个 entitlements 也要同时改成同一个值。
//

import Foundation

final class PetStore {

    static let shared = PetStore()

    /// 占位值：自签时必须替换成你描述文件里真实的 App Group
    static let appGroupID = "group.com.yourname.petwidget"

    static let stateKey = "petState"
    static let lastActionAtKey = "petLastActionAt"
    static let openChatKey = "petOpenChatRequested"

    /// 所有交互共享 1 秒冷却
    static let cooldown: TimeInterval = 1.0

    private let defaults: UserDefaults?

    private init() {
        defaults = UserDefaults(suiteName: Self.appGroupID)
    }

    /// App Group 授权是否真的生效（没有授权时 containerURL 为 nil）
    var isAppGroupAvailable: Bool {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: Self.appGroupID) != nil
    }

    // MARK: - 读写

    func load() -> PetState {
        guard let data = defaults?.data(forKey: Self.stateKey),
              let state = try? JSONDecoder().decode(PetState.self, from: data)
        else { return PetState() }
        return state
    }

    func save(_ state: PetState) {
        guard let data = try? JSONEncoder().encode(state) else { return }
        defaults?.set(data, forKey: Self.stateKey)
    }

    // MARK: - 交互（带 1 秒冷却）

    /// 返回 false 表示被冷却拦掉了，界面上应提示“太快了”
    @discardableResult
    func perform(_ action: PetAction) -> Bool {
        let now = Date()
        let last = defaults?.double(forKey: Self.lastActionAtKey) ?? 0

        if action != .reset, now.timeIntervalSince1970 - last < Self.cooldown {
            return false
        }

        var state = load()
        state.apply(action)
        save(state)
        defaults?.set(now.timeIntervalSince1970, forKey: Self.lastActionAtKey)
        return true
    }

    // MARK: - Widget 点“聊天”后请求 App 打开聊天页

    var wantsChat: Bool {
        get { defaults?.bool(forKey: Self.openChatKey) ?? false }
        set {
            defaults?.set(newValue, forKey: Self.openChatKey)
        }
    }
}

/// 本地设置（不进 App Group，App 独占）
enum PetSettings {
    static let defaultBaseURL = "https://api.deepseek.com"
    static let defaultModel = "deepseek-chat"
    static let apiKeyKey = "deepseek_api_key"
    static let baseURLKey = "deepseek_base_url"
    static let modelKey = "deepseek_model"
}
