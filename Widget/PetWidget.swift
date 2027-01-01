//
//  PetWidget.swift
//  PetWidgetExtension
//
//  iPad 主屏幕组件，只支持 .systemExtraLarge（iPad 最大尺寸）。
//

import AppIntents
import SwiftUI
import WidgetKit

struct PetEntry: TimelineEntry {
    let date: Date
    let state: PetState
}

struct PetProvider: TimelineProvider {

    func placeholder(in context: Context) -> PetEntry {
        PetEntry(date: Date(), state: PetState())
    }

    func getSnapshot(in context: Context, completion: @escaping (PetEntry) -> Void) {
        completion(PetEntry(date: Date(), state: PetStore.shared.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PetEntry>) -> Void) {
        let entry = PetEntry(date: Date(), state: PetStore.shared.load())
        let next = Date().addingTimeInterval(300)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

struct PetHomeWidget: Widget {

    let kind: String = "PetHomeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PetProvider()) { entry in
            PetWidgetEntryView(entry: entry)
                .containerBackground(for: .widget) {
                    LinearGradient(
                        colors: [
                            Color(red: 0.13, green: 0.14, blue: 0.18),
                            Color(red: 0.19, green: 0.16, blue: 0.22)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
        }
        .configurationDisplayName("宠物主组件")
        .description("iPad 最大尺寸组件：看宠物状态，喂食 / 抚摸 / 玩耍 / 聊天。")
        .supportedFamilies([.systemExtraLarge])
    }
}

// MARK: - 组件内容

private struct PetWidgetEntryView: View {

    let entry: PetEntry

    private var state: PetState { entry.state }

    var body: some View {
        HStack(spacing: 22) {
            petSide
            infoSide
        }
        .padding(10)
        .widgetURL(URL(string: "petwidget://chat"))
    }

    // 左：宠物形象，点击整块区域 deep link 打开聊天
    private var petSide: some View {
        Link(destination: URL(string: "petwidget://chat")!) {
            VStack(spacing: 10) {
                PetFaceView(expression: state.expression)
                    .frame(width: 190, height: 190)

                HStack(spacing: 8) {
                    Text("\(state.expression.emoji) \(state.expression.title)")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.9))

                    HStack(spacing: 3) {
                        Image(systemName: state.motion.icon)
                            .font(.system(size: 9, weight: .semibold))
                        Text(state.motion.title)
                            .font(.system(size: 11, weight: .medium))
                    }
                    .foregroundStyle(.white.opacity(0.55))
                }
            }
        }
    }

    // 右：数值 + 文案 + 四个按钮
    private var infoSide: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("我的宠物")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                Spacer(minLength: 0)
                Text(state.lastUpdated.formatted(.dateTime.hour().minute()))
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.35))
            }

            VStack(spacing: 9) {
                PetBar(title: "饥饿", systemImage: "fork.knife", value: state.hunger, tint: .orange)
                PetBar(title: "心情", systemImage: "face.smiling", value: state.mood, tint: .pink)
                PetBar(title: "亲密度", systemImage: "heart.fill", value: state.intimacy, tint: .red)
                PetBar(title: "精力", systemImage: "bolt.fill", value: state.energy, tint: .green)
            }
            .tint(.white)

            Text(state.shortMessage)
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.75))
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)

            HStack(spacing: 8) {
                actionButton(title: "喂食", icon: "fork.knife", intent: FeedWidgetIntent())
                actionButton(title: "抚摸", icon: "hand.tap.fill", intent: PetWidgetIntent())
                actionButton(title: "玩耍", icon: "gamecontroller.fill", intent: PlayWidgetIntent())
                actionButton(title: "聊天", icon: "bubble.left.fill", intent: OpenChatIntent())
            }
        }
    }

    private func actionButton<I: AppIntent>(title: String, icon: String, intent: I) -> some View {
        Button(intent: intent) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                Text(title)
                    .font(.system(size: 11, weight: .semibold))
            }
            .foregroundStyle(.white)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 8)
            .padding(.vertical, 7)
            .frame(maxWidth: .infinity)
            .background(
                Capsule(style: .continuous)
                    .fill(Color.white.opacity(0.16))
            )
        }
        .buttonStyle(.plain)
    }
}
