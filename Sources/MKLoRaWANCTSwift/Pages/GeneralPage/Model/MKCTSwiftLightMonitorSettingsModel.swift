//
//  MKCTSwiftLightMonitorSettingsModel.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Lighting Monitor Settings 页数据模型（OC 中内联在 `MKCTGeneralController.m`）
public class MKCTSwiftLightMonitorSettingsModel: NSObject, MKLoRaSwiftLightMonitorSettingsPageProtocol {

    public var isOn: Bool = false

    /// 1~3600
    public var sampleRate: String = ""

    /// 当前光照强度（只读）
    public var intensity: String = ""

    public var alarmSwitch: Bool = false

    /// 10~300
    public var lightThreshold: String = ""

    public var lightThresholdRangeText: String? {
        "10~300"
    }

    private let readQueue = DispatchQueue(label: "LightMonitorSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readMonitorStatus() {
                self.operationFailedBlock(with: "Read Lighting Monitor Status Error", block: failedBlock)
                return
            }
            if !self.readSampleRate() {
                self.operationFailedBlock(with: "Read Sample Rate Error", block: failedBlock)
                return
            }
            if !self.readLightThreshold() {
                self.operationFailedBlock(with: "Read Light Threshold Error", block: failedBlock)
                return
            }
            if !self.readLightIntensity() {
                self.operationFailedBlock(with: "Read illumination intensity Error", block: failedBlock)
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
                self.operationFailedBlock(with: "Config Lighting Monitor Status Error", block: failedBlock)
                return
            }
            if !self.configSampleRate() {
                self.operationFailedBlock(with: "Config Sample Rate Error", block: failedBlock)
                return
            }
            if !self.configLightThreshold() {
                self.operationFailedBlock(with: "Config Light Threshold Error", block: failedBlock)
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
        MKCTSwiftInterface.ct_readLightMonitorNotifyStatus(sucBlock: { returnData in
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
        MKCTSwiftInterface.ct_configLightMonitorNotifyStatus(isOn,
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
        MKCTSwiftInterface.ct_readLightDataSampleRateInterval(sucBlock: { returnData in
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
        MKCTSwiftInterface.ct_configLightDataSampleRateInterval(Int(sampleRate) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLightThreshold() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readLightThreshold(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.lightThreshold = MKCTSwiftValue.string(result?["threshold"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLightThreshold() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configLightThreshold(Int(lightThreshold) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLightIntensity() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readLightIlluminationIntensity(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.intensity = MKCTSwiftValue.string(result?["intensity"])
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
            let error = NSError(domain: "LightMonitorSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if !MKValid.isStringValid(sampleRate) || (Int(sampleRate) ?? 0) < 1 || (Int(sampleRate) ?? 0) > 3600 {
            return false
        }
        if !MKValid.isStringValid(lightThreshold)
            || (Int(lightThreshold) ?? 0) < 10
            || (Int(lightThreshold) ?? 0) > 300 {
            return false
        }
        return true
    }
}
