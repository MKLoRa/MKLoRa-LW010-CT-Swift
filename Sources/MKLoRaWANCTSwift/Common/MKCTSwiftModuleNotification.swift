//
//  MKCTSwiftModuleNotification.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/23.
//

import Foundation

/// CT 模块内部使用的通知名（SDK 层的通知名见 `MKCTSwiftDefines.swift`）
public extension Notification.Name {

    /// 返回扫描页面
    static let mk_ct_popToRootViewControllerNotification =
        Notification.Name("mk_ct_popToRootViewControllerNotification")

    /// DFU 升级完成后中央管理器被销毁
    static let mk_ct_centralDeallocNotification =
        Notification.Name("mk_ct_centralDeallocNotification")

    /// DFU 升级开始
    static let mk_ct_startDfuProcessNotification =
        Notification.Name("mk_ct_startDfuProcessNotification")

    /// 进入 Debugger 模式
    static let mk_ct_startDebuggerMode = Notification.Name("mk_ct_startDebuggerMode")

    /// 退出 Debugger 模式
    static let mk_ct_stopDebuggerMode = Notification.Name("mk_ct_stopDebuggerMode")

    /// 需要关闭当前弹窗
    static let mk_ct_needDismissAlert = Notification.Name("mk_ct_needDismissAlert")
}
