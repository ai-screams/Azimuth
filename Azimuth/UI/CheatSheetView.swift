//
//  CheatSheetView.swift
//  Azimuth
//
//  단축키 치트시트(#182, C1 키보드 지도). 누르고 있는 수정키 층의 명령을 자판 위 키에 그림과 짧은 이름으로
//  올리고, 쓰지 않는 키는 흐리게 그린다. 위에는 누른 수정키와 층 이름, 닫는 법 안내.
//  명령이 있는 키와 "Other keys" 항목은 클릭하면 그 명령을 실행하고(#226), 마우스가 올라가면 강조하며 살짝 키운다.
//  어떤 키에 어떤 명령이 오는지는 `CheatSheetLayer`가 정한다.
//

import SwiftUI

struct CheatSheetView: View {
    let layer: CheatSheetLayer
    /// 키를 클릭했을 때. 실행과 패널 닫기는 부르는 쪽(`CheatSheetController`)이 한다.
    let run: (WindowCommand) -> Void

    /// 키 크기와 간격은 hover 배율 테스트도 보도록 `CheatSheetKeyboard`에 둔다.
    static let keySize = CGSize(width: CheatSheetKeyboard.keyWidth, height: CheatSheetKeyboard.keyHeight)
    private static let spacing = CheatSheetKeyboard.spacing
    /// 패널 바탕(`CheatSheetController`)의 모서리와 키 칸까지의 여백. 키 칸 모서리는 둘에서 정한다.
    static let cornerRadius: CGFloat = 16
    static let padding: CGFloat = 18
    private static let widths = CheatSheetKeyboard.widths(unit: keySize.width, spacing: spacing)

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            VStack(alignment: .leading, spacing: Self.spacing) {
                ForEach(Array(CheatSheetKeyboard.rows.enumerated()), id: \.offset) { rowIndex, row in
                    HStack(spacing: Self.spacing) {
                        ForEach(Array(row.enumerated()), id: \.offset) { keyIndex, key in
                            KeyCell(
                                keyCode: key.keyCode,
                                command: key.keyCode.flatMap { layer.mapped[$0] },
                                width: Self.widths[rowIndex][keyIndex],
                                run: run
                            )
                        }
                    }
                }
            }
            if !layer.others.isEmpty {
                othersStrip
            }
        }
        .padding(Self.padding)
        .fixedSize()
    }

    private var header: some View {
        HStack(spacing: 10) {
            HStack(spacing: 3) {
                ForEach(Array(CarbonModifier.glyphs(for: layer.modifiers)), id: \.self) { glyph in
                    Keycap(label: String(glyph))
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(CarbonModifier.glyphs(for: layer.modifiers))
            Text(layer.title).font(.headline)
            Spacer(minLength: 24)
            Text("Click a key to run · Release to close").font(.caption).foregroundStyle(.secondary)
        }
    }

    private var othersStrip: some View {
        HStack(spacing: 14) {
            Text("Other keys").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            ForEach(Array(layer.others.enumerated()), id: \.offset) { _, item in
                OtherKeyItem(item: item, run: run)
            }
        }
    }
}

/// 마우스가 올라간 항목의 강조. 클릭하면 그 명령이 실행된다는 표시라 선택 표시(`selectionGlass`)와 같은 모양을 쓰고,
/// 살짝 키운다(배율은 `CheatSheetHover`). 동작 줄이기(Reduce Motion)가 켜져 있으면 키우지 않고 색만 바꾼다.
private struct HoverHighlight: ViewModifier {
    let shape: RoundedRectangle
    @State private var isHovered = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let grows = isHovered && !reduceMotion
        content
            .selectionGlass(isHovered, in: shape)
            // 그릴 때만 키운다. 자리와 패널 크기는 그대로라 옆 키가 밀리지 않고 패널도 크기를 다시 맞추지 않는다.
            .visualEffect { effect, geometry in
                let scale = CheatSheetHover.scale(width: geometry.size.width, height: geometry.size.height)
                return effect.scaleEffect(grows ? scale : 1)
            }
            .zIndex(isHovered ? 1 : 0) // 커진 항목을 옆 항목 위에 그린다
            .animation(.snappy(duration: 0.15), value: grows)
            .onHover { isHovered = $0 }
    }
}

private struct OtherKeyItem: View {
    let item: HotkeyShortcutCommand
    let run: (WindowCommand) -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 6, style: .continuous)
        Button { run(item.command) } label: {
            HStack(spacing: 6) {
                CommandGlyphView(command: item.command)
                Text(item.command.displayName).font(.caption)
                KeycapsView(shortcut: item.shortcut)
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .modifier(HoverHighlight(shape: shape))
        .padding(.horizontal, -6) // 글자는 "Other keys"와 같은 간격에 두고 강조 바탕만 양옆으로 넓힌다
    }
}

private struct KeyCell: View {
    let keyCode: UInt32?
    let command: WindowCommand?
    let width: CGFloat
    let run: (WindowCommand) -> Void

    private var shape: RoundedRectangle {
        AdaptiveShapes.inner(outer: CheatSheetView.cornerRadius, inset: CheatSheetView.padding, minimum: 7)
    }

    var body: some View {
        if let command {
            Button { run(command) } label: { face.contentShape(shape) }
                .buttonStyle(.plain)
                .modifier(HoverHighlight(shape: shape))
                .accessibilityLabel(accessibilityText)
        } else {
            face.accessibilityHidden(true)
        }
    }

    private var face: some View {
        VStack(spacing: 2) {
            HStack {
                Text(keyCode.map(HotkeyShortcut.keyLabel(for:)) ?? "")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(command == nil ? .tertiary : .secondary)
                Spacer(minLength: 0)
            }
            if let command {
                CommandGlyphView(command: command)
                Text(command.displayName)
                    .font(.system(size: 8))
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.7)
            } else {
                Spacer(minLength: 0)
            }
        }
        .padding(4)
        .frame(width: width, height: CheatSheetView.keySize.height)
        .background(command == nil ? Color.primary.opacity(0.03) : Color.primary.opacity(0.08), in: shape)
        .overlay { shape.stroke(Color.primary.opacity(command == nil ? 0.08 : 0.2), lineWidth: 0.5) }
        .accessibilityElement(children: .ignore)
    }

    private var accessibilityText: String {
        guard let command, let keyCode else { return "" }
        return "\(HotkeyShortcut.keyLabel(for: keyCode)): \(command.displayName)"
    }
}
