//
//  SettingsView.swift
//  PetWidget
//
//  DeepSeek 配置：API Key 存 Keychain，Base URL / 模型存 UserDefaults。
//

import SwiftUI

struct SettingsView: View {

    @EnvironmentObject var model: AppModel
    @State private var showKey = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    if showKey {
                        TextField("sk-…", text: $model.apiKey)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    } else {
                        SecureField("sk-…", text: $model.apiKey)
                    }

                    Toggle("显示明文", isOn: $showKey)
                } header: {
                    Text("DeepSeek API Key")
                } footer: {
                    Text("Key 存在 Keychain（service: com.yourname.petwidget.deepseek），不会写进 UserDefaults。")
                }

                Section("接口") {
                    TextField("Base URL", text: $model.baseURL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)

                    TextField("模型", text: $model.modelName)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                Section {
                    Button("保存") {
                        model.saveSettings()
                    }
                    Button("恢复默认接口") {
                        model.baseURL = PetSettings.defaultBaseURL
                        model.modelName = PetSettings.defaultModel
                    }
                    .foregroundStyle(.secondary)
                }

                Section {
                    HStack {
                        Text("App Group")
                        Spacer()
                        Text(PetStore.appGroupID)
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        Text("共享状态")
                        Spacer()
                        Text(model.appGroupAvailable ? "可用" : "不可用")
                            .foregroundStyle(model.appGroupAvailable ? Color.green : Color.red)
                    }
                } footer: {
                    Text("App Group 必须与你自签用的描述文件完全一致，否则主屏组件读不到这里的宠物状态。")
                }
            }
            .navigationTitle("设置")
        }
    }
}
