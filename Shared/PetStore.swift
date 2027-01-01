//
//  PetStore.swift
//  PetWidget
//
//  App Group 共享状态：主 App 与 Widget Extension 都通过 UserDefaults(suiteName:) 读写同一份 PetState。
//

import Foundation

final class PetStore {

    static let shared = PetStore()

    static let appGroupID = "group.08b5ff23b82e2f5f.1"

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

    var wantsChat: Bool {
        get { defaults?.bool(forKey: Self.openChatKey) ?? false }
        set { defaults?.set(newValue, forKey: Self.openChatKey) }
    }
}

enum PetSettings {
    static let defaultBaseURL = "https://api.deepseek.com"
    static let defaultModel = "deepseek-chat"
    static let apiKeyKey = "deepseek_api_key"
    static let baseURLKey = "deepseek_base_url"
    static let modelKey = "deepseek_model"
}
