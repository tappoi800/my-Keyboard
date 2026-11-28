//
//  LayoutTuningSettingView.swift
//  MainApp
//

import AzooKeyUtils
import KeyboardViews
import SwiftUI
import SwiftUIUtils

/// キーボードの高さと、キーの余白を数値で調整する設定。
struct LayoutTuningSettingView: View {
    @State private var height: SettingUpdater<KeyboardHeightScaleSettingKey>
    @State private var vertical: SettingUpdater<KeyVerticalSpacingScaleSettingKey>
    @State private var horizontal: SettingUpdater<KeyHorizontalSpacingScaleSettingKey>

    @MainActor init() {
        self._height = .init(initialValue: .init())
        self._vertical = .init(initialValue: .init())
        self._horizontal = .init(initialValue: .init())
    }

    var body: some View {
        row(KeyboardHeightScaleSettingKey.title, value: $height.value, range: 0.7 ... 1.4)
        row(KeyVerticalSpacingScaleSettingKey.title, value: $vertical.value, range: 0 ... 2.5)
        row(KeyHorizontalSpacingScaleSettingKey.title, value: $horizontal.value, range: 0 ... 1.5)
        Button("調整をリセットする") {
            height.value = KeyboardHeightScaleSettingKey.defaultValue
            vertical.value = KeyVerticalSpacingScaleSettingKey.defaultValue
            horizontal.value = KeyHorizontalSpacingScaleSettingKey.defaultValue
        }
        .foregroundStyle(.red)
        .onChange(of: vertical.value, initial: true) { _, newValue in
            KeyLayoutTuning.verticalSpacingScale = CGFloat(newValue)
        }
        .onChange(of: horizontal.value, initial: true) { _, newValue in
            KeyLayoutTuning.horizontalSpacingScale = CGFloat(newValue)
        }
    }

    private func row(_ title: LocalizedStringKey, value: Binding<Double>, range: ClosedRange<Double>) -> some View {
        VStack(alignment: .leading) {
            HStack {
                Text(title)
                Spacer()
                Text(String(format: "%.2f", value.wrappedValue))
                    .foregroundStyle(.secondary)
            }
            Slider(value: value, in: range)
        }
    }
}
