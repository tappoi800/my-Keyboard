import Foundation
import KeyboardThemes
import SwiftUI

struct QwertyShiftKeyModel<Extension: ApplicationSpecificKeyboardViewExtension>: UnifiedKeyModelProtocol {
    /// 日本語ローマ字入力中のShiftは、英字入力の切り替えとして動く。
    /// タップ → 次の1文字を大文字の英字で入力し、確定まで英字入力が続く。
    /// 英字入力中にもう一度タップ → ローマ字入力に戻る。
    private func isJapaneseRoman(_ variableStates: VariableStates) -> Bool {
        variableStates.keyboardLanguage == .ja_JP
    }

    func pressActions(variableStates: VariableStates) -> [ActionType] {
        if isJapaneseRoman(variableStates) {
            if variableStates.boolStates.isAlphabetRun {
                return [
                    .setBoolState(VariableStates.BoolStates.isAlphabetRunKey, .off),
                    .setBoolState(VariableStates.BoolStates.isShiftedKey, .off),
                ]
            } else if variableStates.boolStates.isShifted {
                return [.setBoolState(VariableStates.BoolStates.isShiftedKey, .off)]
            } else {
                return [.setBoolState(VariableStates.BoolStates.isShiftedKey, .on)]
            }
        }
        if variableStates.boolStates.isCapsLocked {
            return [.setBoolState(VariableStates.BoolStates.isCapsLockedKey, .off)]
        } else if variableStates.boolStates.isShifted {
            return [.setBoolState(VariableStates.BoolStates.isShiftedKey, .off)]
        } else {
            return [.setBoolState(VariableStates.BoolStates.isShiftedKey, .on)]
        }
    }

    func longPressActions(variableStates: VariableStates) -> LongpressActionType {
        if isJapaneseRoman(variableStates) {
            return .init(start: [])
        }
        return .init(start: [.setBoolState(VariableStates.BoolStates.isCapsLockedKey, .toggle)])
    }

    func doublePressActions(variableStates: VariableStates) -> [ActionType] {
        if isJapaneseRoman(variableStates) {
            return []
        }
        if variableStates.boolStates.isCapsLocked {
            return []
        } else {
            return [.setBoolState(VariableStates.BoolStates.isCapsLockedKey, .on)]
        }
    }

    func variationSpace(variableStates _: VariableStates) -> UnifiedVariationSpace {
        .none
    }

    func label<ThemeExtension>(width: CGFloat, theme _: ThemeData<ThemeExtension>, states: VariableStates, color: Color?) -> KeyLabel<Extension> where ThemeExtension: ApplicationSpecificKeyboardViewExtensionLayoutDependentDefaultThemeProvidable {
        if states.keyboardLanguage == .ja_JP {
            if states.boolStates.isAlphabetRun {
                return KeyLabel(.image("capslock.fill"), width: width, textColor: color)
            } else if states.boolStates.isShifted {
                return KeyLabel(.image("shift.fill"), width: width, textColor: color)
            } else {
                return KeyLabel(.image("shift"), width: width, textColor: color)
            }
        }
        if states.boolStates.isCapsLocked {
            return KeyLabel(.image("capslock.fill"), width: width, textColor: color)
        } else if states.boolStates.isShifted {
            return KeyLabel(.image("shift.fill"), width: width, textColor: color)
        } else {
            return KeyLabel(.image("shift"), width: width, textColor: color)
        }
    }

    func backgroundStyleWhenUnpressed<ThemeExtension>(states _: VariableStates, theme: ThemeData<ThemeExtension>) -> UnifiedKeyBackgroundStyleValue where ThemeExtension: ApplicationSpecificKeyboardViewExtensionLayoutDependentDefaultThemeProvidable {
        (theme.specialKeyFillColor.color, theme.specialKeyFillColor.blendMode)
    }

    func feedback(variableStates _: VariableStates) {
        KeyboardFeedback<Extension>.tabOrOtherKey()
    }
}
