//
//  PetWidget.swift
//  PetWidgetExtension
//
//  主屏幕组件：只支持 .systemExtraLarge（iPad 最大尺寸）。
//

import SwiftUI
import WidgetKit

struct PetEntry: TimelineEntry {
    let date: Date
    let state: PetState
}

struct PetProvider: TimelineProvider {

    func placeholder(in context: Context) -> PetEntry {
        PetEntry(date: Date(), state: .initial)
    }

    func getSnapshot(in context: Context, completion: @escaping (PetEntry) -> Void) {
        completion(PetEntry(date: Date(), state: PetStore.shared.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PetEntry>) -> Void) {
        let entry = PetEntry(date: Date(), state: PetStore.shared.load())
        // 兜底刷新：按钮与主 App 都会主动 reloadAllTimelines()
        let next = Date().addingTimeInterval(300)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

struct PetHomeWidget: Widget {

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "PetHomeWidget", provider: PetProvider()) { entry in
            PetWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("宠物")
        .description("iPad 主屏幕上的宠物，可以直接喂食、摸头、玩耍。")
        .supportedFamilies([.systemExtraLarge])
    }
}

private struct PetWidgetEntryView: View {

    @Environment(\.widgetFamily) private var family
    let entry: PetEntry

    private var state: PetState { entry.state }

    var body: some View {
        HStack(alignment: .center, spacing: 18) {
            petSection
            infoSection
        }
        .padding(22)
        .widgetURL(URL(string: "petwidget://chat"))
        .containerBackground(for: .widget) {
            LinearGradient(colors: [Color(red: 0.14, green: 0.12, blue: 0.22),
                                    Color(red: 0.26, green: 0.18, blue: 0.28)],
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)
        }
    }

    private var petSection: some View {
        Link(destination: URL(string: "petwidget://chat")!) {
            VStack(spacing: 10) {
                PetFaceView(expression: state.expression, motion: state.motion)
                    .frame(width: 190, height: 190)

                Text("\(state.expression.emoji) \(state.expression.title)")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)

                Label(state.motion.title, systemImage: state.motion.icon)
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.75))
            }
        }
    }

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                Image(systemName: "pawprint.fill")
                    .font(.system(size: 13, weight: .semibold))
                Text("我的宠物")
                    .font(.system(size: 15, weight: .semibold))
                Spacer(minLength: 4)
                Text(state.lastUpdated, style: .relative)
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
            .foregroundStyle(.white)

            Text(state.shortMessage)
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.82))
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 8) {
                PetBar(title: "饥饿", systemImage: "fork.knife", value: state.hunger, tint: .orange)
                PetBar(title: "心情", systemImage: "face.smiling", value: state.mood, tint: .pink)
                PetBar(title: "亲密度", systemImage: "heart.fill", value: state.intimacy, tint: .red)
                PetBar(title: "精力", systemImage: "bolt.fill", value: state.energy, tint: .green)
            }
            .tint(.white)

            Spacer(minLength: 0)

            HStack(spacing: 8) {
                actionButton(intent: FeedWidgetIntent(), title: "喂食", icon: "fork.knife")
                actionButton(intent: PetWidgetIntent(), title: "抚摸", icon: "hand.tap.fill")
                actionButton(intent: PlayWidgetIntent(), title: "玩耍", icon: "gamecontroller.fill")
                actionButton(intent: OpenChatIntent(), title: "聊天", icon: "bubble.left.fill")
            }
        }
    }

    private func actionButton<I: AppIntent>(intent: I, title: String, icon: String) -> some View {
        Button(intent: intent) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(.white)
            .padding(.vertical, 7)
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity)
            .background(Capsule().fill(Color.white.opacity(0.16)))
            .overlay(Capsule().stroke(Color.white.opacity(0.20), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

#Preview(as: .systemExtraLarge) {
    PetHomeWidget()
} timeline: {
    PetEntry(date: Date(), state: PetState(hunger: 42, mood: 78, intimacy: 55, energy: 30,
                                           expression: .happy, motion: .petted,
                                           lastUpdated: Date(), shortMessage: "呼噜呼噜…再摸摸。"))
}
