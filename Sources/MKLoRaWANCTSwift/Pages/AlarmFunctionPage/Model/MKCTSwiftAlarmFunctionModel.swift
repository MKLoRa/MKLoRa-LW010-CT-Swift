//
//  MKCTSwiftAlarmFunctionModel.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Alarm Function 页数据模型（对应 OC `MKCTAlarmFunctionModel`）
public class MKCTSwiftAlarmFunctionModel: NSObject, MKLoRaSwiftAlarmFunctionPageProtocol {

    /// 0:No  1:Alert  2:SOS
    public var alarmType: Int = 0

    /// 5~15
    public var exitTime: String = ""

    public var alertAlarmSettingsProtocol: MKLoRaSwiftAlertAlarmSettingsPageProtocol? {
        MKCTSwiftAlertAlarmSettingsModel()
    }

    public var sosAlarmSettingsProtocol: MKLoRaSwiftSosAlarmSettingsPageProtocol? {
        MKCTSwiftSosAlarmSettingsModel()
    }

    private let readQueue = DispatchQueue(label: "AlarmFunctionQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readAlarmType() {
                self.operationFailedBlock(with: "Read Alarm Type Error", block: failedBlock)
                return
            }
            if !self.readExitAlarmType() {
                self.operationFailedBlock(with: "Read Exit Alarm Type Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.checkParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configAlarmType() {
                self.operationFailedBlock(with: "Config Alarm Type Error", block: failedBlock)
                return
            }
            if !self.configExitAlarmType() {
                self.operationFailedBlock(with: "Config Exit Alarm Type Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readAlarmType() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readAlarmType(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.alarmType = MKCTSwiftValue.int(result?["type"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAlarmType() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configAlarmType(MKCTSwiftAlarmType(rawValue: alarmType) ?? .no, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readExitAlarmType() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readExitAlarmTypeTime(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.exitTime = MKCTSwiftValue.string(result?["time"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configExitAlarmType() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configExitAlarmTypeTime(Int(exitTime) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "AlarmFunctionParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func checkParams() -> Bool {
        if !MKValid.isStringValid(exitTime) || (Int(exitTime) ?? 0) < 5 || (Int(exitTime) ?? 0) > 15 {
            return false
        }
        return true
    }
}
