//
//  MKCTSwiftModuleRouter.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit

import MKLoRaSwiftCommonModule

/// 模块页面路由（替代 OC CTMediator 的 `Target_LoRaWANCT_Module`）
///
/// OC 通过 `Action_LoRaWANCT_Module_ScanController:` / `Action_LoRaWANCT_Module_AboutController:`
/// 对外提供页面，Swift 直接用静态方法返回控制器，宿主自行决定 push 还是 present。
@MainActor
public enum MKCTSwiftModuleRouter {

    /// 扫描页面
    public static func scanController() -> UIViewController {
        MKCTSwiftScanController()
    }

    /// 关于页面
    public static func aboutController() -> UIViewController {
        let vc = MKLoRaSwiftAboutController()
        vc.pageProtocol = MKCTSwiftAboutModel()
        return vc
    }
}
