//
//  AppModel.swift
//  PetWidget
//
//  主 App 的状态中枢：宠物数值、聊天记录、设置、deep link。
//

import Foundation
import SwiftUI
import WidgetKit

struct ChatMessage: Identifiable, Codable, Hashable {
    enum Role: String, Codable {
        case user, assistant
    }

    var id: UUID = UUID()
    var role: Role
    var text: String
    var date: Date = Date()
}

@MainActor
final class AppModel: ObservableObject {

    @Published var state: PetState
    @Published var selectedTab: Int = 0
    @Published var messages: [ChatMessage] = []
    @Published var isSending: Bool = false
    @Published var errorText: String?
    @Published var banner: String?

    @Published var apiKey: String
    @Published var baseURL: String
    @Published var modelName: String

    /// App Group 是否真的生效（自签时 entitlements 与描述文件对不上这里就是 false）
    let appGroupAvailable: Bool

    private let store = PetStore.shared
    private var bannerTask: Task<Void, Never>?

    init() {
        let store = PetStore.shared
        state = store.load()
        appGroupAvailable = store.isAppGroupAvailable
        apiKey = KeychainStore.load(key: PetSettings.apiKeyKey) ?? ""
        baseURL = UserDefaults.standard.string(forKey: PetSettings.baseURLKey) ?? PetSettings.defaultBaseURL
        modelName = UserDefaults.standard.string(forKey: PetSettings.modelKey) ?? PetSettings.defaultModel
    }

    // MARK: - 状态

    func refresh() {
        state = store.load()
    }

    func perform(_ action: PetAction) {
        let ok = store.perform(action)
        if !ok {
            showBanner("操作太快了，等一下再试")
            return
        }
        refresh()
        WidgetCenter.shared.reloadAllTimelines()
        showBanner("\(action.title) · \(state.shortMessage)")
    }

    // MARK: - 聊天

    func send(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isSending else { return }

        messages.append(ChatMessage(role: .user, text: trimmed))
        errorText = nil
        isSending = true

        var snapshot = store.load()
        snapshot.motion = .talking
        store.save(snapshot)
        state = snapshot
        WidgetCenter.shared.reloadAllTimelines()

        let history = messages
        let key = apiKey
        let url = baseURL
        let model = modelName

        Task { [weak self] in
            guard let self else { return }
            defer { self.isSending = false }

            if key.isEmpty {
                self.errorText = "先去设置页填 DeepSeek API Key"
                return
            }

            do {
                let result = try await DeepSeekService.chat(
                    history: history,
                    state: snapshot,
                    apiKey: key,
                    baseURL: url,
                    model: model
                )

                self.messages.append(ChatMessage(role: .assistant, text: result.text))
                self.applyPatch(result.patch)
            } catch {
                self.errorText = (error as? DeepSeekError)?.descriptionText ?? error.localizedDescription
            }
        }
    }

    /// 把模型输出的 <state> 补丁写回共享状态
    func applyPatch(_ patch: StatePatch?) {
        var next = store.load()
        let motion = next.motion

        if let expression = patch?.expression {
            next.expression = expression
        }
        if let newMotion = patch?.motion {
            next.motion = newMotion
        }
        if let value = patch?.hunger {
            next.hunger += value
        }
        if let value = patch?.mood {
            next.mood += value
        }
        if let value = patch?.intimacy {
            next.intimacy += value
        }
        if let value = patch?.energy {
            next.energy += value
        }

        next.clamp()
        next.lastUpdated = Date()

        if let message = patch?.shortMessage, !message.isEmpty {
            next.shortMessage = message
        } else {
            next.shortMessage = PetRule.messageAfterChat(state: next)
        }

        if patch == nil, motion == .talking {
            next.motion = .idle
        }

        store.save(next)
        state = next
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: - 设置

    func loadSettings() {
        apiKey = KeychainStore.load(key: PetSettings.apiKeyKey) ?? ""
        baseURL = UserDefaults.standard.string(forKey: PetSettings.baseURLKey) ?? PetSettings.defaultBaseURL
        modelName = UserDefaults.standard.string(forKey: PetSettings.modelKey) ?? PetSettings.defaultModel
    }

    func saveSettings() {
        KeychainStore.save(key: PetSettings.apiKeyKey, value: apiKey)
        UserDefaults.standard.set(baseURL, forKey: PetSettings.baseURLKey)
        UserDefaults.standard.set(modelName, forKey: PetSettings.modelKey)
        showBanner("设置已保存")
    }

    // MARK: - deep link / Widget 请求

    func handle(url: URL) {
        // petwidget://chat
        let host = url.host ?? url.path.replacingOccurrences(of: "/", with: "")
        if host == "chat" {
            selectedTab = 1
            refresh()
        }
    }

    func checkOpenChatRequest() {
        if store.wantsChat {
            store.wantsChat = false
            selectedTab = 1
        }
    }

    // MARK: - 顶部提示

    func showBanner(_ text: String) {
        banner = text
        bannerTask?.cancel()
        bannerTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            guard let self else { return }
            if !Task.isCancelled {
                self.banner = nil
            }
        }
    }
}
