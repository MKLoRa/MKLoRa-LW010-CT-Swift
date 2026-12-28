//
//  MKCTSwiftSosAlarmSettingsModel.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// SOS Alarm Settings 页数据模型（对应 OC `MKCTSosAlarmSettingsModel`）
public class MKCTSwiftSosAlarmSettingsModel: NSObject, MKLoRaSwiftSosAlarmSettingsPageProtocol {

    /// 0:Double Click  1:Triple  Click  2:Long Press 1s 3:Long Press 2s 4:Long Press 3s
    public var mode: Int = 0

    /// 0:BLE 1:GPS 2:BLE+GPS 3:BLE*GPS
    public var strategy: Int = 0

    /// 10~600
    public var interval: String = ""

    public var start: Bool = false

    public var end: Bool = false

    public var strategyDataList: [String]? {
        ["BLE", "GPS", "BLE+GPS", "BLE*GPS"]
    }

    private let readQueue = DispatchQueue(label: "SosAlarmSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readTriggerMode() {
                self.operationFailedBlock(with: "Read Trigger Mode Error", block: failedBlock)
                return
            }
            if !self.readStrategy() {
                self.operationFailedBlock(with: "Read Positioning Strategy Error", block: failedBlock)
                return
            }
            if !self.readReportInterval() {
                self.operationFailedBlock(with: "Read Report Interval Error", block: failedBlock)
                return
            }
            if !self.readNotifyEvent() {
                self.operationFailedBlock(with: "Read Notify Event Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configTriggerMode() {
                self.operationFailedBlock(with: "Config Trigger Mode Error", block: failedBlock)
                return
            }
            if !self.configStrategy() {
                self.operationFailedBlock(with: "Config Positioning Strategy Error", block: failedBlock)
                return
            }
            if !self.configReportInterval() {
                self.operationFailedBlock(with: "Config Report Interval Error", block: failedBlock)
                return
            }
            if !self.configNotifyEvent() {
                self.operationFailedBlock(with: "Config Notify Event Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readTriggerMode() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readSosAlarmTriggerMode(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.mode = MKCTSwiftValue.int(result?["mode"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTriggerMode() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configSosAlarmTriggerMode(MKCTSwiftAlertAlarmTriggerMode(rawValue: mode) ?? .doubleClick, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readStrategy() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readSosAlarmPositioningStrategy(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.strategy = MKCTSwiftValue.int(result?["strategy"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configStrategy() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configSosAlarmPositioningStrategy(MKCTSwiftPositioningStrategy(rawValue: strategy) ?? .ble, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportInterval() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readSosAlarmReportInterval(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.interval = MKCTSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportInterval() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configSosAlarmReportInterval(Int(interval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNotifyEvent() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readSosAlarmNotifyStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.start = MKCTSwiftValue.bool(result?["start"])
            self.end = MKCTSwiftValue.bool(result?["end"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNotifyEvent() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configSosAlarmNotifyEvent(start: start, end: end, sucBlock: {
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
            let error = NSError(domain: "SosAlarmSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if !MKValid.isStringValid(interval) || (Int(interval) ?? 0) < 10 || (Int(interval) ?? 0) > 600 {
            return false
        }
        return true
    }
}
