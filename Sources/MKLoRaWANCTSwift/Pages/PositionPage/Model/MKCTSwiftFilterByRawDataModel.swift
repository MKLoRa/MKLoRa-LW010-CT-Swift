//
//  MKCTSwiftFilterByRawDataModel.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Filter by Raw Data 页数据模型（对应 OC `MKCTFilterByRawDataModel`）
public class MKCTSwiftFilterByRawDataModel: NSObject, MKLoRaSwiftFilterByRawDataPageProtocol {

    public var pageTitle: String? = "Filter by Raw Data"

    public var iBeacon: Bool = false

    public var uid: Bool = false

    public var url: Bool = false

    public var tlm: Bool = false

    public var bxpBeacon: Bool = false

    public var bxpDeviceInfo: Bool = false

    public var bxpAcc: Bool = false

    public var bxpTH: Bool = false

    public var bxpButton: Bool = false

    public var bxpTag: Bool = false

    public var pir: Bool = false

    public var tof: Bool = false

    public var nanoBeacon: Bool = false

    public var other: Bool = false

    private let readQueue = DispatchQueue(label: "FilterByRawDataQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func supportedRawDataTypesForSection2() -> [MKLoRaSwiftFilterByRawDataType] {
        return [.bxpButton, .bxpTag, .pir, .tof, .other]
    }

    public func pushFilterController(forRawType rawType: MKLoRaSwiftFilterByRawDataType,
                                     navController: UINavigationController?) {
        switch rawType {
        case .iBeacon:
            let vc = MKLoRaSwiftFilterByBeaconController()
            let model = MKCTSwiftFilterByBeaconModel()
            model.pageType = .beacon
            model.pageTitle = "iBeacon Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .eddystoneUID:
            let vc = MKLoRaSwiftFilterByUIDController()
            let model = MKCTSwiftFilterByUIDModel()
            model.pageTitle = "Eddystone-UID Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .eddystoneURL:
            let vc = MKLoRaSwiftFilterByURLController()
            let model = MKCTSwiftFilterByURLModel()
            model.pageTitle = "Eddystone-URL Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .eddystoneTLM:
            let vc = MKLoRaSwiftFilterByTLMController()
            let model = MKCTSwiftFilterByTLMModel()
            model.pageTitle = "Eddystone-TLM Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .bxpBeacon:
            let vc = MKLoRaSwiftFilterByBeaconController()
            let model = MKCTSwiftFilterByBeaconModel()
            model.pageType = .bxpBeacon
            model.pageTitle = "BXP-iBeacon Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .bxpButton:
            let vc = MKLoRaSwiftFilterByBXPButtonController()
            let model = MKCTSwiftFilterByBXPButtonModel()
            model.pageTitle = "BXP-Button Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .bxpTag:
            let vc = MKLoRaSwiftFilterByBXPTagController()
            let model = MKCTSwiftFilterByBXPTagModel()
            model.pageTitle = "BXP-T&S"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .pir:
            let vc = MKLoRaSwiftFilterByPirController()
            let model = MKCTSwiftFilterByPirModel()
            model.pageTitle = "MK-PIR Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .tof:
            let vc = MKLoRaSwiftFilterByTofController()
            let model = MKCTSwiftFilterByTofModel()
            model.pageTitle = "MK-TOF Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .other:
            let vc = MKLoRaSwiftFilterByOtherController()
            let model = MKCTSwiftFilterByOtherModel()
            model.pageTitle = "Other Type Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        default:
            return
        }
    }

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterByRawDataStatus() {
                self.operationFailedBlock(with: "Read Data Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    /// 配置 BXP-Device Info 过滤开关
    public func configBXPDeviceInfoStatus(_ isOn: Bool,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (NSError) -> Void) {
        MKCTSwiftInterface.ct_configFilterByBXPDeviceInfoStatus(isOn, sucBlock: {
            self.bxpDeviceInfo = isOn
            sucBlock()
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    /// 配置 BXP-ACC 过滤开关
    public func configBXPAccStatus(_ isOn: Bool,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (NSError) -> Void) {
        MKCTSwiftInterface.ct_configBXPAccFilterStatus(isOn, sucBlock: {
            self.bxpAcc = isOn
            sucBlock()
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    /// 配置 BXP-T&H 过滤开关
    public func configBXPTHStatus(_ isOn: Bool,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (NSError) -> Void) {
        MKCTSwiftInterface.ct_configBXPTHFilterStatus(isOn, sucBlock: {
            self.bxpTH = isOn
            sucBlock()
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    // MARK: - Private method

    private func readFilterByRawDataStatus() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readFilterTypeStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.iBeacon = MKCTSwiftValue.bool(result?["iBeacon"])
            self.uid = MKCTSwiftValue.bool(result?["uid"])
            self.url = MKCTSwiftValue.bool(result?["url"])
            self.tlm = MKCTSwiftValue.bool(result?["tlm"])
            self.bxpBeacon = MKCTSwiftValue.bool(result?["bxp_beacon"])
            self.bxpDeviceInfo = MKCTSwiftValue.bool(result?["bxp_deviceInfo"])
            self.bxpAcc = MKCTSwiftValue.bool(result?["bxp_acc"])
            self.bxpTH = MKCTSwiftValue.bool(result?["bxp_th"])
            self.bxpButton = MKCTSwiftValue.bool(result?["bxp_button"])
            self.bxpTag = MKCTSwiftValue.bool(result?["bxp_ts"])
            self.pir = MKCTSwiftValue.bool(result?["bxp_pir"])
            self.tof = MKCTSwiftValue.bool(result?["bxp_tof"])
            self.other = MKCTSwiftValue.bool(result?["other"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "FilterByRawDataParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
