//
//  MKCTSwiftTempMonitorSettingsModel.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit

import MKBaseSwiftModule

/// Temperature Monitor Settings 页数据模型（对应 OC `MKCTTempMonitorSettingsModel`）
public class MKCTSwiftTempMonitorSettingsModel: NSObject {

    /// Function Switch
    public var isOn: Bool = false

    /// Temp Threshold Alarm Swicth
    public var alarmSwitch: Bool = false

    /// 1~3600
    public var sampleRate: String = ""

    /// -20~60
    public var maxThreshold: String = ""

    /// -20~60
    public var minThreshold: String = ""

    /// 当前温度（只读）
    public var temperature: String = ""

    private let readQueue = DispatchQueue(label: "TempMonitorSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readMonitorStatus() {
                self.operationFailedBlock(with: "Read Temperatureing Monitor Status Error", block: failedBlock)
                return
            }
            if !self.readSampleRate() {
                self.operationFailedBlock(with: "Read Sample Rate Error", block: failedBlock)
                return
            }
            if !self.readTemperatureThreshold() {
                self.operationFailedBlock(with: "Read Temperature Threshold Error", block: failedBlock)
                return
            }
            if !self.readTemperature() {
                self.operationFailedBlock(with: "Read Temperature Error", block: failedBlock)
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
            if !self.configMonitorStatus() {
                self.operationFailedBlock(with: "Config Temperatureing Monitor Status Error", block: failedBlock)
                return
            }
            if !self.configSampleRate() {
                self.operationFailedBlock(with: "Config Sample Rate Error", block: failedBlock)
                return
            }
            if !self.configTemperatureThreshold() {
                self.operationFailedBlock(with: "Config Temperature Threshold Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readMonitorStatus() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readTemperatureMonitorNotifyStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.isOn = MKCTSwiftValue.bool(result?["isOn"])
            self.alarmSwitch = MKCTSwiftValue.bool(result?["alarmSwicth"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMonitorStatus() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configTemperatureMonitorNotifyStatus(isOn,
                                                                   alarmSwicth: alarmSwitch,
                                                                   sucBlock: {
                                                                       success = true
                                                                       self.semaphore.signal()
                                                                   }, failedBlock: { _ in
                                                                       self.semaphore.signal()
                                                                   })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readSampleRate() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readTemperatureDataSampleRateInterval(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.sampleRate = MKCTSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configSampleRate() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configTemperatureDataSampleRateInterval(Int(sampleRate) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTemperatureThreshold() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readTemperatureThreshold(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.maxThreshold = MKCTSwiftValue.string(result?["max"])
            self.minThreshold = MKCTSwiftValue.string(result?["min"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTemperatureThreshold() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configTemperatureThreshold(max: Int(maxThreshold) ?? 0,
                                                         min: Int(minThreshold) ?? 0,
                                                         sucBlock: {
                                                             success = true
                                                             self.semaphore.signal()
                                                         }, failedBlock: { _ in
                                                             self.semaphore.signal()
                                                         })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTemperature() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readTemperature(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.temperature = MKCTSwiftValue.string(result?["temperature"])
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
            let error = NSError(domain: "TempMonitorSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if !MKValid.isStringValid(sampleRate) || (Int(sampleRate) ?? 0) < 1 || (Int(sampleRate) ?? 0) > 3600 {
            return false
        }
        if !MKValid.isStringValid(maxThreshold)
            || (Int(maxThreshold) ?? 0) < -20
            || (Int(maxThreshold) ?? 0) > 60 {
            return false
        }
        if !MKValid.isStringValid(minThreshold)
            || (Int(minThreshold) ?? 0) < -20
            || (Int(minThreshold) ?? 0) > 60 {
            return false
        }
        return true
    }
}
