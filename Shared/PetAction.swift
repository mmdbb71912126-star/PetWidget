//
//  PetAction.swift
//  PetWidget
//
//  五种交互的数值规则 + 由数值推导表情 / 动作 / 文案。
//

import Foundation

enum PetAction: String, Codable, CaseIterable, Identifiable {
    case feed, pet, play, sleep, reset

    var id: String { rawValue }

    var title: String {
        switch self {
        case .feed:  return "喂食"
        case .pet:   return "抚摸"
        case .play:  return "玩耍"
        case .sleep: return "睡觉"
        case .reset: return "重置"
        }
    }

    var icon: String {
        switch self {
        case .feed:  return "fork.knife"
        case .pet:   return "hand.tap.fill"
        case .play:  return "gamecontroller.fill"
        case .sleep: return "moon.zzz.fill"
        case .reset: return "arrow.counterclockwise"
        }
    }
}

extension PetState {

    /// 应用一次交互。数值先改，再统一 clamp 到 0...100，最后推导表情 / 动作 / 文案。
    mutating func apply(_ action: PetAction) {
        switch action {
        case .feed:
            hunger += 20
            mood += 5
            intimacy += 1
        case .pet:
            mood += 10
            intimacy += 3
            energy -= 5
        case .play:
            mood += 15
            energy -= 15
            hunger -= 10
        case .sleep:
            energy += 35
            mood += 5
        case .reset:
            self = PetState()
        }

        clamp()
        lastUpdated = Date()
        expression = PetRule.expression(for: action, state: self)
        motion = PetRule.motion(for: action)
        shortMessage = PetRule.message(for: action, state: self)
    }
}

enum PetRule {

    static func motion(for action: PetAction) -> PetMotion {
        switch action {
        case .feed:  return .eating
        case .pet:   return .petted
        case .play:  return .playing
        case .sleep: return .sleeping
        case .reset: return .idle
        }
    }

    /// 低饥饿 / 低精力优先覆盖表情，保证“状态差”在界面上看得出来
    static func expression(for action: PetAction, state: PetState) -> PetExpression {
        if state.energy < 20 { return .sleepy }
        if state.hunger < 25 { return .hungry }
        if state.mood < 25 { return .sad }

        switch action {
        case .feed:  return .happy
        case .pet:   return .loved
        case .play:  return .excited
        case .sleep: return .sleepy
        case .reset: return .normal
        }
    }

    static func message(for action: PetAction, state: PetState) -> String {
        if state.energy < 20 { return "好困，眼皮都抬不起来…" }
        if state.hunger < 25 { return "肚子在叫了，先给我点吃的吧。" }
        if state.mood < 25 { return "有点难过，能不能陪陪我。" }
        if state.intimacy >= 70 { return "最喜欢你了，一直陪着我吧。" }

        switch action {
        case .feed:  return "吃到了，好吃！"
        case .pet:   return "呼噜呼噜…再摸摸。"
        case .play:  return "玩得超开心！"
        case .sleep: return "睡一会儿，别走开。"
        case .reset: return "刚睡醒，肚子有点空。"
        }
    }

    /// 聊天改完数值后重算文案（不改表情，表情由聊天回复决定）
    static func messageAfterChat(state: PetState) -> String {
        if state.energy < 20 { return "好困，想睡了…" }
        if state.hunger < 25 { return "肚子空空的，想吃饭。" }
        if state.mood < 25 { return "心情不太好…" }
        return "跟你聊天最开心了。"
    }
}
