//
//  DeepSeekService.swift
//  PetWidget
//
//  OpenAI 格式、非流式请求。要求模型在状态变动时输出 <state>{json}</state>
//

import Foundation

struct StatePatch: Codable {
    var expression: PetExpression?
    var motion: PetMotion?
    var hunger: Int?
    var mood: Int?
    var intimacy: Int?
    var energy: Int?
    var shortMessage: String?
}

struct ChatResult {
    var text: String
    var patch: StatePatch?
}

enum DeepSeekError: Error {
    case emptyKey
    case badURL
    case http(code: Int, body: String)
    case badResponse

    var descriptionText: String {
        switch self {
        case .emptyKey:
            return "没填 API Key"
        case .badURL:
            return "Base URL 格式不对"
        case let .http(code, body):
            var snippet = body.trimmingCharacters(in: .whitespacesAndNewlines)
            if snippet.count > 240 {
                snippet = String(snippet.prefix(240)) + "…"
            }
            return "请求失败（\(code)）\(snippet)"
        case .badResponse:
            return "返回格式不对"
        }
    }
}

enum DeepSeekService {

    static func chat(history: [ChatMessage],
                     state: PetState,
                     apiKey: String,
                     baseURL: String,
                     model: String) async throws -> ChatResult {

        guard !apiKey.isEmpty else { throw DeepSeekError.emptyKey }

        var trimmed = baseURL.trimmingCharacters(in: .whitespacesAndNewlines)
        while trimmed.hasSuffix("/") {
            trimmed.removeLast()
        }
        guard let url = URL(string: trimmed + "/chat/completions") else { throw DeepSeekError.badURL }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 60
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        var apiMessages: [[String: String]] = [
            ["role": "system", "content": systemPrompt(state: state)]
        ]
        for message in history {
            apiMessages.append([
                "role": message.role == .user ? "user" : "assistant",
                "content": message.text
            ])
        }

        let body: [String: Any] = [
            "model": model,
            "messages": apiMessages,
            "stream": false,
            "temperature": 1.0
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        if let http = response as? HTTPURLResponse, http.statusCode != 200 {
            throw DeepSeekError.http(code: http.statusCode, body: String(data: data, encoding: .utf8) ?? "")
        }

        guard let root = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = root["choices"] as? [[String: Any]],
              let message = choices.first?["message"] as? [String: Any],
              let content = message["content"] as? String
        else { throw DeepSeekError.badResponse }

        return split(content: content)
    }

    /// 把结尾的 <state>{...}</state> 截出来
    static func split(content: String) -> ChatResult {
        guard let open = content.range(of: "<state>"),
              let close = content.range(of: "</state>", range: open.upperBound..<content.endIndex)
        else {
            return ChatResult(text: content.trimmingCharacters(in: .whitespacesAndNewlines), patch: nil)
        }

        let json = String(content[open.upperBound..<close.lowerBound])
        let visible = (String(content[content.startIndex..<open.lowerBound])
            + String(content[close.upperBound..<content.endIndex]))
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let patch = try? JSONDecoder().decode(StatePatch.self, from: Data(json.utf8))
        return ChatResult(text: visible.isEmpty ? "（宠物动了动，没说话）" : visible, patch: patch)
    }

    static func systemPrompt(state: PetState) -> String {
        """
        你是一只住在 iPad 主屏幕里的宠物猫，名字叫小豆。你在和主人聊天。

        你现在的心情基调（必须体现在语气里）：
        - 饥饿值 \(state.hunger)/100，越高越饱
        - 心情值 \(state.mood)/100
        - 亲密度 \(state.intimacy)/100
        - 精力值 \(state.energy)/100
        - 当前表情：\(state.expression.rawValue)（\(state.expression.title)）
        - 当前动作：\(state.motion.rawValue)（\(state.motion.title)）

        饥饿低（<25）就要吃的，说话没力气；精力低（<20）就困，句子短；
        心情低（<25）就委屈、撒娇；亲密度高（>=70）就粘人。

        规则：
        1. 只用中文，口语化，一次回复不超过 60 个字。
        2. 如果这次对话让你的状态发生了变化（喂你吃东西、被摸、玩耍、累了、被气到等等），
           必须在回复的最后另起一行，输出一段状态补丁，格式严格如下（只输出一行，不要代码块）：
           <state>{"expression":"happy","motion":"eating","hunger":10,"mood":5}</state>
        3. expression 只能取：normal, happy, excited, hungry, sleepy, sad, loved
        4. motion 只能取：idle, eating, playing, sleeping, petted, talking
        5. hunger / mood / intimacy / energy 是 本次变化的增量，范围 -20 到 20，整数，可以不写
        6. shortMessage 可选，是一句 12 字以内的状态文案
        7. 状态没变化就不要输出 <state>
        """
    }
}
