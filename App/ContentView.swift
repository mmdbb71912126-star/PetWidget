//
//  ContentView.swift
//  PetWidget
//
//  状态页：宠物形象 + 六项状态 + 五个按钮。
//

import SwiftUI

struct ContentView: View {

    @EnvironmentObject var model: AppModel

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if !model.appGroupAvailable {
                        appGroupWarning
                    }
                    petCard
                    stateCard
                    actionButtons
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("我的宠物")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        model.refresh()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
        }
        .overlay(alignment: .top) {
            if let banner = model.banner {
                Text(banner)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(Capsule().fill(Color.black.opacity(0.78)))
                    .padding(.top, 8)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: model.banner)
    }

    private var appGroupWarning: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label("App Group 未生效", systemImage: "exclamationmark.triangle.fill")
                .font(.system(size: 13, weight: .semibold))
            Text("当前写的是 \(PetStore.appGroupID)，需与描述文件里的 App Group 一致，否则组件读不到状态。")
                .font(.system(size: 11))
        }
        .foregroundStyle(.red)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.red.opacity(0.08)))
    }

    private var petCard: some View {
        VStack(spacing: 8) {
            PetFaceView(expression: model.state.expression, motion: model.state.motion)
                .frame(width: 200, height: 200)

            Text(model.state.shortMessage)
                .font(.system(size: 14))
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                tag("\(model.state.expression.emoji) \(model.state.expression.title)")
                tag(model.state.motion.title)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(cardBackground)
    }

    private var stateCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("状态")
                .font(.system(size: 15, weight: .semibold))

            PetBar(title: "饥饿", systemImage: "fork.knife", value: model.state.hunger, tint: .orange)
            PetBar(title: "心情", systemImage: "face.smiling", value: model.state.mood, tint: .pink)
            PetBar(title: "亲密度", systemImage: "heart.fill", value: model.state.intimacy, tint: .red)
            PetBar(title: "精力", systemImage: "bolt.fill", value: model.state.energy, tint: .green)

            HStack(spacing: 0) {
                infoColumn(title: "表情", value: model.state.expression.title)
                infoColumn(title: "动作", value: model.state.motion.title)
            }

            Text("最后更新：\(model.state.lastUpdated.formatted(date: .omitted, time: .standard))")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .background(cardBackground)
    }

    private var actionButtons: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            actionButton(.feed)
            actionButton(.pet)
            actionButton(.play)
            actionButton(.sleep)
            resetButton
        }
    }

    private func actionButton(_ action: PetAction) -> some View {
        Button {
            model.perform(action)
        } label: {
            HStack(spacing: 6) {
                Image(systemName: action.icon)
                    .font(.system(size: 14, weight: .semibold))
                Text(action.title)
                    .font(.system(size: 15, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(RoundedRectangle(cornerRadius: 14).fill(Color.accentColor))
            .foregroundStyle(.white)
        }
        .buttonStyle(.plain)
    }

    private var resetButton: some View {
        Button {
            model.perform(.reset)
        } label: {
            HStack(spacing: 6) {
                Image(systemName: PetAction.reset.icon)
                    .font(.system(size: 14, weight: .semibold))
                Text(PetAction.reset.title)
                    .font(.system(size: 15, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(RoundedRectangle(cornerRadius: 14).fill(Color.secondary.opacity(0.15)))
            .foregroundStyle(.primary)
        }
        .buttonStyle(.plain)
    }

    private func tag(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .medium))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Capsule().fill(Color.secondary.opacity(0.12)))
            .foregroundStyle(.secondary)
    }

    private func infoColumn(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(size: 13, weight: .semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color(.secondarySystemGroupedBackground))
    }
}
