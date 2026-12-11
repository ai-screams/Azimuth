//
//  NSPanel+Overlay.swift
//  Azimuth
//
//  Azimuth가 다른 앱 위에 띄우는 제목 없는 패널(단축키 치트시트, 명령 팔레트, 팔레트의 미리 보기 윤곽)의 공통 설정.
//  패널마다 다른 것(level, 클릭·key 여부, 그림자, 내용)은 만드는 쪽이 정한다.
//

import AppKit

extension NSPanel {
    /// 제목 없는 비활성 패널. `.nonactivatingPanel`이라 눌러도 Azimuth가 앞으로 오지 않고, 제목이 없어야
    /// `updateActivationPolicy`가 Dock 아이콘을 띄우지 않는다. 모든 Space와 전체 화면 앱 위에 보이고, 창 순환(⌘`)에서
    /// 빠지고 Mission Control에서 숨으며, Azimuth가 비활성이어도 숨지 않는다. 바탕은 투명해 SwiftUI 내용이 모양을 정한다.
    ///
    /// `floating`은 `isFloatingPanel`이다. AppKit은 이 값을 정할 때 level도 바꾸므로(켜면 `.floating`, 끄면 보통 level)
    /// level보다 먼저 정한다. 이것을 실패시키는 것: 두 줄의 순서를 바꾸는 것(치트시트가 `.statusBar` 대신 `.floating`에,
    /// 윤곽이 `.floating` 대신 보통 level에 뜬다).
    convenience init(overlayLevel level: NSWindow.Level, floating: Bool, contentRect: NSRect = .zero) {
        self.init(
            contentRect: contentRect,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: true
        )
        isFloatingPanel = floating
        self.level = level
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        hidesOnDeactivate = false
        isOpaque = false
        backgroundColor = .clear
    }
}
