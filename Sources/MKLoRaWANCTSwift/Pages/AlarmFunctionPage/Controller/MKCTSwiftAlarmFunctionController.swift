//
//  MKCTSwiftAlarmFunctionController.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Alarm Function 页入口（对应 OC `MKCTAlarmFunctionController`）
/// 公共库 `MKLoRaSwiftAlarmFunctionController` 未开放继承，这里按 OC 的方式注入数据源后使用
public enum MKCTSwiftAlarmFunctionPage {

    public static func makeController() -> MKLoRaSwiftAlarmFunctionController {
        let vc = MKLoRaSwiftAlarmFunctionController()
        vc.pageProtocol = MKCTSwiftAlarmFunctionModel()
        return vc
    }
}
