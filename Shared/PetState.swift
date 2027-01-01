//
//  PetState.swift
//  PetWidget
//
//  宠物状态模型。主 App 与 Widget Extension 共用，Codable 后存进 App Group。
//

import Foundation

enum PetExpression: String, Codable, CaseIterable, Identifiable {
    case normal, happy, excited, hungry, sleepy, sad, loved

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .normal:  return "🙂"
        case .happy:   return "😊"
        case .excited: return "🤩"
        case .hungry:  return "😋"
        case .sleepy:  return "😴"
        case .sad:     return "😢"
        case .loved:   return "🥰"
        }
    }

    var title: String {
        switch self {
        case .normal:  return "平常"
        case .happy:   return "开心"
        case .excited: return "兴奋"
        case .hungry:  return "饿了"
        case .sleepy:  return "困了"
        case .sad:     return "难过"
        case .loved:   return "被爱"
        }
    }
}

enum PetMotion: String, Codable, CaseIterable, Identifiable {
    case idle, eating, playing, sleeping, petted, talking

    var id: String { rawValue }

    var title: String {
        switch self {
        case .idle:     return "发呆"
        case .eating:   return "吃东西"
        case .playing:  return "玩耍"
        case .sleeping: return "睡觉"
        case .petted:   return "被摸头"
        case .talking:  return "聊天中"
        }
    }

    var icon: String {
        switch self {
        case .idle:     return "ellipsis.circle"
        case .eating:   return "fork.knife"
        case .playing:  return "gamecontroller.fill"
        case .sleeping: return "moon.zzz.fill"
        case .petted:   return "hand.tap.fill"
        case .talking:  return "bubble.left.fill"
        }
    }
}

struct PetState: Codable, Hashable {
    var hunger: Int = 70
    var mood: Int = 70
    var intimacy: Int = 10
    var energy: Int = 80
    var expression: PetExpression = .normal
    var motion: PetMotion = .idle
    var lastUpdated: Date = Date()
    var shortMessage: String = "刚睡醒，肚子有点空。"

    static let initial = PetState()

    var isLowHunger: Bool { hunger < 30 }
    var isLowEnergy: Bool { energy < 25 }
    var isLowMood: Bool { mood < 30 }

    mutating func clamp() {
        hunger = hunger.petClamped
        mood = mood.petClamped
        intimacy = intimacy.petClamped
        energy = energy.petClamped
    }
}

extension Int {
    var petClamped: Int { Swift.min(100, Swift.max(0, self)) }
}
