//
//  MKCTSwiftPeriodicModeModel.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Periodic Mode 页数据模型（对应 OC `MKCTPeriodicModeModel`）
public class MKCTSwiftPeriodicModeModel: NSObject, MKLoRaSwiftPeriodicModePageProtocol {

    /// 0:BLE  1:GPS  2:BLE+GPS  3:BLE*GPS  4:BLE&GPS
    public var strategy: Int = 0

    public var interval: String = ""

    public var intervalPlaceholder: String {
        "1 ~ 14400"
    }

    public var intervalUnit: String {
        "Mins"
    }

    private let readQueue = DispatchQueue(label: "periodicModeQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readStrategy() {
                self.operationFailedBlock(with: "Read Positioning Strategy Error", block: failedBlock)
                return
            }

            if !self.readReportInterval() {
                self.operationFailedBlock(with: "Read Report Interval Error", block: failedBlock)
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
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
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

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readStrategy() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readPeriodicModePositioningStrategy(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.strategy = Int(MKValid.safeString(result?["strategy"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configStrategy() -> Bool {
        var success = false
        let strategy = MKCTSwiftPositioningStrategy(rawValue: self.strategy) ?? .ble
        MKCTSwiftInterface.ct_configPeriodicModePositioningStrategy(strategy, sucBlock: {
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
        MKCTSwiftInterface.ct_readPeriodicModeReportInterval(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.interval = MKValid.safeString(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportInterval() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configPeriodicModeReportInterval(Int64(interval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "periodicModeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if self.interval.isEmpty || (Int(interval) ?? 0) < 1 || (Int(interval) ?? 0) > 14400 {
            return false
        }
        return true
    }
}
