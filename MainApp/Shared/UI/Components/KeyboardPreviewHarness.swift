//
//  KeyboardPreviewHarness.swift
//  MainApp
//

import AzooKeyUtils
import KeyboardThemes
import KeyboardViews
import SwiftUI

/// CI での見た目の確認用。`-keyboardPreviewTab <タブ名>` を付けて起動すると、キーボードだけを表示する。
/// (タブ名: qwerty_hira / qwerty_abc / qwerty_numbers / qwerty_symbols)
struct KeyboardPreviewHarness: View {
    let tab: KeyboardTab.ExistentialTab

    static var requestedTab: KeyboardTab.ExistentialTab? {
        switch UserDefaults.standard.string(forKey: "keyboardPreviewTab") {
        case "qwerty_hira": return .qwerty_hira
        case "qwerty_abc": return .qwerty_abc
        case "qwerty_numbers": return .qwerty_numbers
        case "qwerty_symbols": return .qwerty_symbols
        default: return nil
        }
    }

    /// 写真の背景に、白い文字と、ほぼ透明なキーを置いた状態に近い着せ替え
    private static var theme: AzooKeyTheme {
        var theme = AzooKeyTheme.base
        theme.backgroundColor = .color(.clear)
        theme.picture = .none
        theme.textColor = .color(.white)
        theme.resultTextColor = .color(.black)
        theme.resultBackgroundColor = .color(.clear)
        theme.normalKeyFillColor = .color(Color(white: 1, opacity: 0.001))
        theme.specialKeyFillColor = .color(Color(white: 1, opacity: 0.001))
        theme.pushedKeyFillColor = .color(Color(white: 1, opacity: 0.2))
        theme.borderWidth = 0
        let weight = UserDefaults.standard.integer(forKey: "keyboardPreviewWeight")
        if weight > 0, let value = ThemeFontWeight(rawValue: weight) {
            theme.textFont = value
        }
        if let raw = UserDefaults.standard.string(forKey: "keyboardPreviewFont"),
           let design = ThemeFontDesign(rawValue: raw) {
            theme.keyFontDesign = design
        }
        return theme
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.86, green: 0.72, blue: 0.56), Color(red: 0.50, green: 0.36, blue: 0.28)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            VStack(spacing: 0) {
                Spacer()
                KeyboardPreview(theme: Self.theme, sizing: .fitToExtension, defaultTab: tab)
            }
        }
    }
}
