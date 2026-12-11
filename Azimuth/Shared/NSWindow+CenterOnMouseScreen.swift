//
//  NSWindow+CenterOnMouseScreen.swift
//  Azimuth
//
//  Azimuth 자신의 창(설정 창, 연습 창)을 띄울 때의 배치를 한 곳에 모은다. 마우스가 있는 화면 찾기(`NSScreen.underMouse`)는
//  명령 팔레트도 쓴다.
//

import AppKit

extension NSWindow {
    /// 멀티모니터에서 창이 다른 디스플레이에 묻히지 않게, 마우스가 있는 화면 중앙에 배치한다.
    func centerOnMouseScreen() {
        guard let screen = NSScreen.underMouse else { return }
        let visible = screen.visibleFrame
        let size = frame.size
        setFrameOrigin(NSPoint(
            x: visible.midX - size.width / 2,
            y: visible.midY - size.height / 2
        ))
    }
}

extension NSScreen {
    /// 마우스가 있는 화면. 마우스 위치가 어느 화면 frame에도 들지 않으면 main.
    static var underMouse: NSScreen? {
        let mouse = NSEvent.mouseLocation
        return screens.first { $0.frame.contains(mouse) } ?? main
    }
}
