//
//  MKCTSwiftDeviceSettingModel.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/18.
//

import Foundation

import MKBaseSwiftModule

public class MKCTSwiftDeviceSettingModel: NSObject {

    /// Current Time Zone
    public var timeZone: Int = 0

    /// 0:No 1:Alarm 2:Normal
    public var buzzer: Int = 0

    /// Low-power Payload
    public var lowPowerPayload: Bool = false

    /// Low Power Prompt
    public var prompt: Int = 0

    /// Low-power Report Interval
    public var interval: String = ""

    private let readQueue = DispatchQueue(label: "DeviceSettingQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBuzzerType() {
                self.operationFailedBlock(with: "Read Buzzer Type Error", block: failedBlock)
                return
            }
            if !self.readTimeZone() {
                self.operationFailedBlock(with: "Read Time Zone Error", block: failedBlock)
                return
            }
            if !self.readLowPowerPayload() {
                self.operationFailedBlock(with: "Read Low Power Payload Error", block: failedBlock)
                return
            }
            if !self.readLowPowerPrompt() {
                self.operationFailedBlock(with: "Read Low Power Prompt Error", block: failedBlock)
                return
            }
            if !self.readLowPowerPayloadInterval() {
                self.operationFailedBlock(with: "Read Low-power Report Interval Error", block: failedBlock)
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
            if !self.configBuzzerType() {
                self.operationFailedBlock(with: "Config Buzzer Type Error", block: failedBlock)
                return
            }
            if !self.configTimeZone() {
                self.operationFailedBlock(with: "Config Time Zone Error", block: failedBlock)
                return
            }
            if !self.configLowPowerPayload() {
                self.operationFailedBlock(with: "Config Low Power Payload Error", block: failedBlock)
                return
            }
            if !self.configLowPowerPrompt() {
                self.operationFailedBlock(with: "Config Low Power Prompt Error", block: failedBlock)
                return
            }
            if !self.configLowPowerPayloadInterval() {
                self.operationFailedBlock(with: "Config Low-power Report Interval Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Interface

    private func readBuzzerType() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readBuzzerSoundType(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.buzzer = MKCTSwiftValue.int(result?["buzzer"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBuzzerType() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configBuzzerSoundType(MKCTSwiftBuzzerSoundType(rawValue: buzzer) ?? .no,
                                                    sucBlock: {
                                                        success = true
                                                        self.semaphore.signal()
                                                    }, failedBlock: { _ in
                                                        self.semaphore.signal()
                                                    })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTimeZone() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readTimeZone(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.timeZone = MKCTSwiftValue.int(result?["timeZone"]) + 24
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTimeZone() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configTimeZone(timeZone - 24, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerPayload() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readLowPowerPayloadStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.lowPowerPayload = MKCTSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerPayload() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configLowPowerPayloadStatus(lowPowerPayload, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerPrompt() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readLowPowerPrompt(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.prompt = Int(MKValid.safeString(result?["prompt"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerPrompt() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configLowPowerPrompt(MKCTSwiftLowPowerPrompt(rawValue: prompt) ?? .tenPercent, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerPayloadInterval() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readLowPowerPayloadInterval(sucBlock: { returnData in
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

    private func configLowPowerPayloadInterval() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configLowPowerPayloadInterval(Int(interval) ?? 0, sucBlock: {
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
            let error = NSError(domain: "DeviceSettingParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        guard MKValid.isStringValid(interval), let value = Int(interval) else {
            return false
        }
        return value >= 1 && value <= 255
    }
}
