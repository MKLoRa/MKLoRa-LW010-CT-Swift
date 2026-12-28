//
//  MKCTSwiftAboutModel.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// About 页面数据模型（对应 OC `MKCTAboutModel`）
public class MKCTSwiftAboutModel: MKLoRaSwiftAboutPageProtocol {

    public var appName = ""

    public var appVersionLabel = ""

    public var firmwareLabel = ""

    public init() {
        appName = "LW010-CT"
        // 与 OC 一致：App 版本号写死在模型里
        appVersionLabel = "APP Version:1.0.3"
        firmwareLabel = "FW Version:V1.0"
    }

    public var aboutIcon: UIImage? {
        MKCTSwiftResource.icon(name: "ct_aboutIcon")
    }

    public var bottomIcon: UIImage? {
        MKCTSwiftResource.icon(name: "ct_aboutBottomIcon")
    }
}
