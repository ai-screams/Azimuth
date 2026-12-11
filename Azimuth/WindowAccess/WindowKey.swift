//
//  WindowKey.swift
//  Azimuth
//
//  창별 저장소(`WindowUndoStore`, `SnapStateStore`)가 같은 창을 알아보는 키. 두 저장소가 같은 구조체를 따로 두던 것을 모았다.
//

import ApplicationServices

/// AXUIElement는 CFEqual/CFHash로 같은 창을 알아본다. pid를 키에 포함해, 서로 다른 프로세스가 AXUIElement 포인터 재사용으로
/// 같은 슬롯을 공유(다른 앱의 기록을 덮어씀)하는 것을 막는다.
struct WindowKey: Hashable {
    let element: AXUIElement
    let pid: pid_t

    static func == (lhs: WindowKey, rhs: WindowKey) -> Bool {
        lhs.pid == rhs.pid && CFEqual(lhs.element, rhs.element)
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(pid)
        hasher.combine(CFHash(element))
    }
}
