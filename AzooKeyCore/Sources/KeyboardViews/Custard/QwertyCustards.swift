import CustardKit

public extension Custard {
    static let qwertyJapanese = DefaultQwertyCustards.japanese
    static let qwertyEnglish = DefaultQwertyCustards.english(
        shiftKeyPlacement: .none
    )
    static let qwertyNumbers = DefaultQwertyCustards.numbers(
        customKeys: .defaultValue
    )
    static let qwertySymbols = DefaultQwertyCustards.symbols

    static func qwertyEnglish(useShiftKey: Bool) -> Custard {
        DefaultQwertyCustards.english(
            shiftKeyPlacement: useShiftKey ? .bottom : .none
        )
    }

    static func qwertyEnglish(
        useShiftKey: Bool,
        useDeprecatedShiftKeyBehavior: Bool
    ) -> Custard {
        let shiftKeyPlacement: DefaultQwertyCustards.ShiftKeyPlacement
        if useShiftKey {
            shiftKeyPlacement = useDeprecatedShiftKeyBehavior ? .left : .bottom
        } else {
            shiftKeyPlacement = .none
        }
        return DefaultQwertyCustards.english(
            shiftKeyPlacement: shiftKeyPlacement
        )
    }

    static func qwertyNumbers(customKeys: QwertyCustomKeysValue) -> Custard {
        DefaultQwertyCustards.numbers(customKeys: customKeys)
    }
}

private enum DefaultQwertyCustards {
    enum ShiftKeyPlacement: Equatable {
        case none
        case left
        case bottom
    }

    private static let layout = CustardInterfaceLayout.gridFit(
        .init(rowCount: 10, columnCount: 4)
    )

    static var japanese: Custard {
        var keys = letterKeys(
            secondRowTrailingKey: inputKey(
                "ー",
                variations: ["ー", "。", "、", "！", "？", "・"]
            )
        )
        // 3段目の左端はShiftキー(Simeji配置)。挙動は別途実装する。
        keys[position(0, 2, width: 1.4)] = .system(.qwertyShift)
        addThirdRowLetters(to: &keys)
        addBottomRow(
            to: &keys,
            secondKey: tabKey(
                label: .text("123"),
                destination: .qwerty_numbers
            ),
            punctuationKey: japanesePunctuationKey
        )
        return custard(
            identifier: "japanese_qwerty",
            displayName: "日本語QWERTY",
            language: .ja_JP,
            inputStyle: .roman2kana,
            keys: keys
        )
    }

    /// Simeji配置の英字キーボード。2段目は半キー分右にずらし、Shiftは3段目の左端に置く。
    /// `shiftKeyPlacement` は呼び出し側との互換のために残していて、配置には使わない。
    static func english(shiftKeyPlacement: ShiftKeyPlacement) -> Custard {
        var keys = letterKeys(secondRowOffset: 0.5)
        keys[position(0, 2, width: 1.4)] = .system(.qwertyShift)
        addThirdRowLetters(to: &keys)
        addBottomRow(
            to: &keys,
            secondKey: tabKey(
                label: .text("123"),
                destination: .qwerty_numbers
            ),
            punctuationKey: englishPunctuationKey
        )
        return custard(
            identifier: "english_qwerty",
            displayName: "英語QWERTY",
            language: .en_US,
            inputStyle: .direct,
            keys: keys
        )
    }

    static func numbers(customKeys: QwertyCustomKeysValue) -> Custard {
        var keys: [CustardKeyPositionSpecifier: CustardInterfaceKey] = [:]
        let numberVariations = [
            ["1", "１", "一", "①"],
            ["2", "２", "二", "②"],
            ["3", "３", "三", "③"],
            ["4", "４", "四", "④"],
            ["5", "５", "五", "⑤"],
            ["6", "６", "六", "⑥"],
            ["7", "７", "七", "⑦"],
            ["8", "８", "八", "⑧"],
            ["9", "９", "九", "⑨"],
            ["0", "０", "〇", "⓪"],
        ]
        for (index, variations) in numberVariations.enumerated() {
            keys[position(Double(index), 0)] = inputKey(
                variations[0],
                variations: variations
            )
        }

        let secondRow: [(String, [String])] = [
            ("-", []),
            ("/", ["/", "\\"]),
            (":", [":", "：", ";", "；"]),
            ("@", ["@", "＠"]),
            ("(", []),
            (")", []),
            ("「", ["「", "『", "【", "（", "《"]),
            ("」", ["」", "』", "】", "）", "》"]),
            ("¥", ["¥", "￥", "$", "＄", "€", "₿", "£", "¤"]),
            ("&", ["&", "＆"]),
        ]
        for (index, item) in secondRow.enumerated() {
            keys[position(Double(index), 1)] = inputKey(
                item.0,
                variations: item.1
            )
        }

        keys[position(0, 2, width: 1.4)] = tabKey(
            label: .text("#+="),
            destination: .qwerty_symbols
        )
        // 設定を変えていなければ、Simeji配置の7キー(. , 。 、 ? ! ')にする。
        let middleKeys = customKeys.keys.isEmpty || customKeys == .defaultValue
            ? simejiNumberMiddleKeys
            : customKeys.keys
        let middleKeyWidth = 7.0 / Double(middleKeys.count)
        let middleKeyGeometry = middleKeys.count == punctuationGeometry.count
            ? punctuationGeometry
            : middleKeys.indices.map { index in
                (
                    x: 1.5 + Double(index) * middleKeyWidth,
                    width: middleKeyWidth
                )
            }
        for (key, geometry) in zip(middleKeys, middleKeyGeometry) {
            keys[
                position(
                    geometry.x,
                    2,
                    width: geometry.width
                )
            ] = customInputKey(
                label: key.name,
                actions: key.actions,
                variations: key.longpresses
            )
        }
        keys[position(8.6, 2, width: 1.4)] = deleteKey

        addBottomRow(
            to: &keys,
            secondKey: tabKey(
                label: .text("123"),
                destination: .last_tab,
                color: .selected
            ),
            punctuationKey: englishPunctuationKey
        )
        return custard(
            identifier: "numbers_qwerty",
            displayName: "数字QWERTY",
            language: .none,
            inputStyle: .direct,
            keys: keys
        )
    }

    static var symbols: Custard {
        var keys: [CustardKeyPositionSpecifier: CustardInterfaceKey] = [:]
        let firstRow: [(String, [String])] = [
            ("[", ["［"]),
            ("]", ["］"]),
            ("{", ["｛"]),
            ("}", ["｝"]),
            ("#", ["＃"]),
            ("%", ["％"]),
            ("^", ["＾"]),
            ("*", ["＊"]),
            ("+", ["＋", "±"]),
            ("=", ["＝", "≡", "≒", "≠"]),
        ]
        for (index, item) in firstRow.enumerated() {
            keys[position(Double(index), 0)] = inputKey(
                item.0,
                variations: item.1,
                showsTapBubble: !item.1.isEmpty
            )
        }

        let secondRow: [(String, [String])] = [
            ("_", []),
            ("\\", ["/", "\\"]),
            (";", [":", "：", ";", "；"]),
            ("|", ["｜"]),
            ("<", ["＜"]),
            (">", ["＞"]),
            ("\"", ["＂", "“", "”"]),
            ("'", ["`"]),
            ("$", ["＄"]),
            ("€", ["¥", "￥", "$", "＄", "€", "₿", "£", "¤"]),
        ]
        for (index, item) in secondRow.enumerated() {
            keys[position(Double(index), 1)] = inputKey(
                item.0,
                variations: item.1,
                showsTapBubble: !item.1.isEmpty
            )
        }

        keys[position(0, 2, width: 1.4)] = tabKey(
            label: .systemImage("arrow.uturn.left"),
            destination: .qwerty_numbers
        )
        // Simeji配置の7キー(. , 。 、 ? ! ・)
        let punctuation: [(String, [String])] = [
            (".", ["。", "."]),
            (",", ["、", ","]),
            ("。", []),
            ("、", []),
            ("?", ["？", "?"]),
            ("!", ["！", "!"]),
            ("・", ["…"]),
        ]
        for (index, item) in punctuation.enumerated() {
            keys[position(1.5 + Double(index), 2)] = inputKey(
                item.0,
                variations: item.1,
                showsTapBubble: !item.1.isEmpty
            )
        }
        keys[position(8.6, 2, width: 1.4)] = deleteKey

        addBottomRow(
            to: &keys,
            secondKey: tabKey(
                label: .text("123"),
                destination: .qwerty_numbers,
                color: .selected
            ),
            punctuationKey: englishPunctuationKey
        )
        return custard(
            identifier: "symbols_qwerty",
            displayName: "記号QWERTY",
            language: .none,
            inputStyle: .direct,
            keys: keys
        )
    }

    private static func custard(
        identifier: String,
        displayName: String,
        language: CustardLanguage,
        inputStyle: CustardInputStyle,
        keys: [CustardKeyPositionSpecifier: CustardInterfaceKey]
    ) -> Custard {
        Custard(
            identifier: identifier,
            language: language,
            input_style: inputStyle,
            metadata: .init(
                custard_version: .v1_2,
                display_name: displayName
            ),
            interface: .init(
                keyStyle: .pcStyle,
                keyLayout: layout,
                keys: keys
            )
        )
    }

    private static func letterKeys(
        secondRowLeadingKey: CustardInterfaceKey? = nil,
        secondRowTrailingKey: CustardInterfaceKey? = nil,
        secondRowOffset customSecondRowOffset: Double? = nil
    ) -> [CustardKeyPositionSpecifier: CustardInterfaceKey] {
        var keys: [CustardKeyPositionSpecifier: CustardInterfaceKey] = [:]
        for (index, letter) in ["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"].enumerated() {
            keys[position(Double(index), 0)] = inputKey(letter)
        }
        if let secondRowLeadingKey {
            keys[position(0, 1)] = secondRowLeadingKey
        }
        let secondRowOffset = customSecondRowOffset ?? (secondRowLeadingKey == nil ? 0.0 : 1.0)
        for (index, letter) in ["a", "s", "d", "f", "g", "h", "j", "k", "l"].enumerated() {
            keys[position(secondRowOffset + Double(index), 1)] = inputKey(letter)
        }
        if let secondRowTrailingKey {
            keys[position(9, 1)] = secondRowTrailingKey
        }
        return keys
    }

    private static func addThirdRowLetters(
        to keys: inout [CustardKeyPositionSpecifier: CustardInterfaceKey]
    ) {
        for (index, letter) in ["z", "x", "c", "v", "b", "n", "m"].enumerated() {
            keys[position(1.5 + Double(index), 2)] = inputKey(letter)
        }
        keys[position(8.6, 2, width: 1.4)] = deleteKey
    }

    /// Simeji配置の下段(6キー): あA / 123 / 句読点 / 空白 / 絵文字 / 改行。幅の合計は10。
    private static func addBottomRow(
        to keys: inout [CustardKeyPositionSpecifier: CustardInterfaceKey],
        secondKey: CustardInterfaceKey,
        punctuationKey: CustardInterfaceKey
    ) {
        let row: [(key: CustardInterfaceKey, width: Double)] = [
            (.system(.qwertyLanguageSwitch), 1.3),
            (secondKey, 1.15),
            (punctuationKey, 1.15),
            (.system(.qwertySpace), 2.7),
            (emojiKey, 1.35),
            (.system(.enter), 2.35),
        ]
        var x = 0.0
        for item in row {
            keys[position(x, 3, width: item.width)] = item.key
            x += item.width
        }
    }

    /// 日本語入力中によく使う記号をまとめたキー。長押し/フリックで他の記号を入力する。
    private static var japanesePunctuationKey: CustardInterfaceKey {
        customInputKey(
            label: "、",
            actions: [.input("、")],
            variations: [
                .init(name: "、", actions: [.input("、")]),
                .init(name: "。", actions: [.input("。")]),
                .init(name: "！", actions: [.input("！")]),
                .init(name: "？", actions: [.input("？")]),
                .init(name: "・", actions: [.input("・")]),
                .init(name: "～", actions: [.input("～")]),
                .init(name: "「」", actions: [.input("「」"), .moveCursor(-1)]),
            ]
        )
    }

    private static var englishPunctuationKey: CustardInterfaceKey {
        inputKey(",", variations: [",", ".", "!", "?", "'", "\""])
    }

    private static var emojiKey: CustardInterfaceKey {
        .custom(
            .init(
                design: .init(label: .systemImage("face.smiling"), color: .normal),
                press_actions: [.moveTab(.system(.emoji_tab))],
                longpress_actions: .none,
                variations: [],
                shows_tap_bubble: false
            )
        )
    }

    private static func inputKey(
        _ input: String,
        variations: [String] = [],
        showsTapBubble: Bool = true
    ) -> CustardInterfaceKey {
        .custom(
            .init(
                design: .init(label: .text(input), color: .normal),
                press_actions: [.input(input)],
                longpress_actions: .none,
                variations: variations.map { variation in
                    .init(
                        type: .longpressVariation,
                        key: .init(
                            design: .init(label: .text(variation)),
                            press_actions: [.input(variation)],
                            longpress_actions: .none
                        )
                    )
                },
                shows_tap_bubble: showsTapBubble
            )
        )
    }

    private static func customInputKey(
        label: String,
        actions: [CodableActionData],
        variations: [QwertyVariationKey]
    ) -> CustardInterfaceKey {
        .custom(
            .init(
                design: .init(label: .text(label), color: .normal),
                press_actions: actions,
                longpress_actions: .none,
                variations: variations.map { variation in
                    .init(
                        type: .longpressVariation,
                        key: .init(
                            design: .init(label: .text(variation.name)),
                            press_actions: variation.actions,
                            longpress_actions: .none
                        )
                    )
                },
                shows_tap_bubble: !variations.isEmpty
            )
        )
    }

    private static func tabKey(
        label: CustardKeyLabelStyle,
        destination: TabData.SystemTab,
        color: CustardKeyDesign.ColorType = .special
    ) -> CustardInterfaceKey {
        .custom(
            .init(
                design: .init(label: label, color: color),
                press_actions: [.moveTab(.system(destination))],
                longpress_actions: .init(start: [.toggleTabBar]),
                variations: [],
                shows_tap_bubble: false
            )
        )
    }

    private static var deleteKey: CustardInterfaceKey {
        .custom(
            .init(
                design: .init(
                    label: .systemImage("delete.left"),
                    color: .special
                ),
                press_actions: [.delete(1)],
                longpress_actions: .init(repeat: [.delete(1)]),
                variations: [],
                shows_tap_bubble: false
            )
        )
    }

    private static let simejiNumberMiddleKeys: [QwertyCustomKey] = [".", ",", "。", "、", "?", "!", "'"].map {
        QwertyCustomKey(name: $0, actions: [.input($0)], longpresses: [])
    }

    private static let punctuationGeometry: [(x: Double, width: Double)] = [
        (1.5, 1.4),
        (2.9, 1.4),
        (4.3, 1.4),
        (5.7, 1.4),
        (7.1, 1.4),
    ]

    private static func position(
        _ x: Double,
        _ y: Int,
        width: Double = 1
    ) -> CustardKeyPositionSpecifier {
        .gridFit(
            .init(
                x: x,
                y: Double(y),
                width: width
            )
        )
    }
}
