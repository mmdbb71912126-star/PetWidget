//
//  PetWidgetApp.swift
//  PetWidget
//

import SwiftUI

@main
struct PetWidgetApp: App {

    @StateObject private var model = AppModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(model)
                .onOpenURL { url in
                    model.handle(url: url)
                }
                .onChange(of: scenePhase) { _, phase in
                    guard phase == .active else { return }
                    model.refresh()
                    model.checkOpenChatRequest()
                }
        }
    }
}

struct RootView: View {

    @EnvironmentObject var model: AppModel

    var body: some View {
        TabView(selection: $model.selectedTab) {
            ContentView()
                .tabItem { Label("宠物", systemImage: "pawprint.fill") }
                .tag(0)

            ChatView()
                .tabItem { Label("聊天", systemImage: "bubble.left.and.bubble.right.fill") }
                .tag(1)

            SettingsView()
                .tabItem { Label("设置", systemImage: "gearshape.fill") }
                .tag(2)
        }
    }
}
