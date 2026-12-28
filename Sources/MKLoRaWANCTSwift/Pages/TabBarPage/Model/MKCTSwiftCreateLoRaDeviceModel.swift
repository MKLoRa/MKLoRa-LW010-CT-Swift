//
//  MKCTSwiftCreateLoRaDeviceModel.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit

import MKBaseSwiftModule

/// MOKO IoT DM 创建设备参数（对应 OC `MKCTCreateLoRaDeviceModel`）
public class MKCTSwiftCreateLoRaDeviceModel {

    public var macAddress: String = ""

    /// 是否是正式环境
    public var isHome: Bool = false

    /// 网关ID，空或者八个字节
    public var gwId: String = ""

    /*
     0:AS923
     1:EU868
     2:US915-0
     3:US915-1
     4:AU915-0
     5:AU915-1
     */
    public var region: Int = 0

    /// 登录用户名
    public var username: String = ""

    public init() {}

    public func params() -> [String: Any] {
        let valid = self.valid()
        if MKValid.isStringValid(valid) {
            return ["error": valid]
        }
        let mac = macAddress.replacingOccurrences(of: ":", with: "")
        let devEui = String(mac.prefix(6)) + "ffff" + String(mac.dropFirst(6))
        let model = "100"
        let applicationIdFull = "LW010_CT"
        let profilesType = "010_CT"
        let devName = applicationIdFull + "_" + String(devEui.suffix(4)).uppercased()
        let gwIdValue = gwId.lowercased()
        var gwName = ""
        if MKValid.isStringValid(gwId) {
            gwName = username + "_" + String(gwIdValue.suffix(4)).uppercased()
        }
        let joinEui = "70b3d57ed0026b87"
        let nwkKey = "2b7e151628aed2a6abf7" + mac
        var regionString = "AS923"
        if region == 1 {
            regionString = "EU868"
        } else if region == 2 {
            regionString = "US915_0"
        } else if region == 3 {
            regionString = "US915_1"
        } else if region == 4 {
            regionString = "AU915_0"
        } else if region == 5 {
            regionString = "AU915_1"
        }
        let devProfilesSearch = regionString + "_" + profilesType

        return [
            "devEui": devEui,
            "model": model,
            "applicationIdFull": applicationIdFull,
            "devName": devName,
            "devDesc": username,
            "gwId": gwIdValue,
            "gwName": gwName,
            "gwSearch": gwName,
            "gwDesc": gwName,
            "joinEui": joinEui,
            "nwkKey": nwkKey,
            "devProfilesSearch": devProfilesSearch,
        ]
    }

    private func valid() -> String {
        let mac = macAddress.replacingOccurrences(of: ":", with: "")
        if !mac.matchesRegex(String.isHexadecimal) || mac.count != 12 {
            return "Mac error"
        }
        macAddress = mac.lowercased()
        if MKValid.isStringValid(gwId) && !gwId.matchesRegex(String.isHexadecimal) && gwId.count != 16 {
            return "gwId error"
        }
        if region < 0 || region > 5 {
            return "Region error"
        }
        if !MKValid.isStringValid(username) {
            return "Username cannot be empty"
        }
        return ""
    }
}
