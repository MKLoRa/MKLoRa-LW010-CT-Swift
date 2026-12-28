//
//  MKCTSwiftManDownDataModel.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit

import MKBaseSwiftModule

/// ManDown Detection 页数据模型（对应 OC `MKCTManDownDataModel`）
public class MKCTSwiftManDownDataModel: NSObject {

    /// Man Down Detection
    public var isOn: Bool = false

    /// Notify Event On Man Down Start
    public var startIsOn: Bool = false

    /// Notify Event On Man Down End
    public var endIsOn: Bool = false

    /// 0:BLE 1:GPS 2:BLE+GPS 3:BLE*GPS
    public var strategy: Int = 0

    /// 1~120
    public var timeout: String = ""

    /// 10~600
    public var interval: String = ""

    private let readQueue = DispatchQueue(label: "manDownQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readManDownDetection() {
                self.operationFailedBlock(with: "Read Man Down Detection Error", block: failedBlock)
                return
            }
            if !self.readStrategy() {
                self.operationFailedBlock(with: "Read Man Down Strategy Error", block: failedBlock)
                return
            }
            if !self.readDetectionTimeout() {
                self.operationFailedBlock(with: "Read Man Down Detection Timeout Error", block: failedBlock)
                return
            }
            if !self.readDetectionReportInterval() {
                self.operationFailedBlock(with: "Read Man Down Detection Report Interval Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func config(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.checkParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }
            if !self.configManDownDetection() {
                self.operationFailedBlock(with: "Config Man Down Detection Error", block: failedBlock)
                return
            }
            if !self.configStrategy() {
                self.operationFailedBlock(with: "Config Man Down Strategy Error", block: failedBlock)
                return
            }
            if !self.configDetectionTimeout() {
                self.operationFailedBlock(with: "Config Man Down Detection Timeout Error", block: failedBlock)
                return
            }
            if !self.configDetectionReportInterval() {
                self.operationFailedBlock(with: "Config Man Down Detection Report Interval Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readManDownDetection() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readManDownDetection(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.isOn = MKCTSwiftValue.bool(result?["isOn"])
            self.startIsOn = MKCTSwiftValue.bool(result?["notifyEventOnManDownStart"])
            self.endIsOn = MKCTSwiftValue.bool(result?["notifyEventOnManDownEnd"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configManDownDetection() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configManDownDetectionStatus(isOn,
                                                           notifyEventOnManDownStart: startIsOn,
                                                           notifyEventOnManDownEnd: endIsOn,
                                                           sucBlock: {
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
        MKCTSwiftInterface.ct_readManDownDetectionStrategy(sucBlock: { returnData in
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
        MKCTSwiftInterface.ct_configManDownPositioningStrategy(MKCTSwiftPositioningStrategy(rawValue: strategy) ?? .ble,
                                                               sucBlock: {
                                                                   success = true
                                                                   self.semaphore.signal()
                                                               }, failedBlock: { _ in
                                                                   self.semaphore.signal()
                                                               })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDetectionTimeout() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readManDownDetectionTimeout(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.timeout = MKCTSwiftValue.string(result?["timeout"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDetectionTimeout() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configManDownDetectionTimeout(Int(timeout) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDetectionReportInterval() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readManDownDetectionReportInterval(sucBlock: { returnData in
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

    private func configDetectionReportInterval() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configManDownDetectionReportInterval(Int(interval) ?? 0, sucBlock: {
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
            let error = NSError(domain: "manDownParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func checkParams() -> Bool {
        if !MKValid.isStringValid(timeout) || (Int(timeout) ?? 0) < 1 || (Int(timeout) ?? 0) > 120 {
            return false
        }
        if !MKValid.isStringValid(interval) || (Int(interval) ?? 0) < 10 || (Int(interval) ?? 0) > 600 {
            return false
        }
        return true
    }
}
