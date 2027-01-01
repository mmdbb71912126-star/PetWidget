//
//  ChatView.swift
//  PetWidget
//
//  聊天页：OpenAI 格式非流式请求，回复可改状态与表情。
//

import SwiftUI

struct ChatView: View {

    @EnvironmentObject var model: AppModel
    @State private var draft = ""
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                stateStrip
                messagesList
                inputBar
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("聊天")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if model.isSending {
                        ProgressView()
                    }
                }
            }
        }
    }

    private var stateStrip: some View {
        HStack(spacing: 10) {
            PetFaceView(expression: model.state.expression, motion: model.state.motion)
                .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text("\(model.state.expression.emoji) \(model.state.expression.title)")
                        .font(.system(size: 12, weight: .semibold))
                    Text(model.state.motion.title)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
                HStack(spacing: 10) {
                    miniValue("饱", model.state.hunger, .orange)
                    miniValue("心", model.state.mood, .pink)
                    miniValue("亲", model.state.intimacy, .red)
                    miniValue("力", model.state.energy, .green)
                }
            }
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Color(.secondarySystemGroupedBackground))
    }

    private func miniValue(_ label: String, _ value: Int, _ color: Color) -> some View {
        HStack(spacing: 3) {
            Circle().fill(color).frame(width: 5, height: 5)
            Text("\(label)\(value)")
                .font(.system(size: 10, design: .monospaced))
                .foregroundStyle(.secondary)
        }
    }

    private var messagesList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 10) {
                    if model.messages.isEmpty {
                        emptyHint
                    }

                    ForEach(model.messages) { message in
                        bubble(message)
                            .id(message.id)
                    }

                    if let errorText = model.errorText {
                        Text(errorText)
                            .font(.system(size: 12))
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(10)
                            .background(RoundedRectangle(cornerRadius: 10).fill(Color.red.opacity(0.08)))
                    }
                }
                .padding(14)
            }
            .onChange(of: model.messages.count) { _, _ in
                if let last = model.messages.last {
                    withAnimation(.easeOut(duration: 0.2)) {
                        proxy.scrollTo(last.id, anchor: .bottom)
                    }
                }
            }
        }
    }

    private var emptyHint: some View {
        VStack(spacing: 6) {
            Text("和小豆说点什么吧")
                .font(.system(size: 14, weight: .medium))
            Text("它会根据饥饿、心情、精力调整语气，聊天也会改变它的状态。")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 40)
    }

    private func bubble(_ message: ChatMessage) -> some View {
        HStack {
            if message.role == .user {
                Spacer(minLength: 40)
            }

            Text(message.text)
                .font(.system(size: 14))
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(message.role == .user
                              ? Color.accentColor
                              : Color(.secondarySystemGroupedBackground))
                )
                .foregroundStyle(message.role == .user ? Color.white : Color.primary)

            if message.role == .assistant {
                Spacer(minLength: 40)
            }
        }
    }

    private var inputBar: some View {
        HStack(spacing: 8) {
            TextField("说点什么…", text: $draft, axis: .vertical)
                .lineLimit(1...4)
                .font(.system(size: 14))
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(RoundedRectangle(cornerRadius: 18).fill(Color(.secondarySystemGroupedBackground)))
                .focused($focused)

            Button {
                let text = draft
                draft = ""
                model.send(text)
            } label: {
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(Color.accentColor))
            }
            .buttonStyle(.plain)
            .disabled(model.isSending || draft.trimmingCharacters(in: .whitespaces).isEmpty)
            .opacity(model.isSending || draft.trimmingCharacters(in: .whitespaces).isEmpty ? 0.4 : 1)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color(.systemGroupedBackground))
    }
}
