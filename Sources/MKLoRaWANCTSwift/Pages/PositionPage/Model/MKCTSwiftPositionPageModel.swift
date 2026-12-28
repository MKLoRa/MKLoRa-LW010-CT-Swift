//
//  MKCTSwiftPositionPageModel.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit

import MKBaseSwiftModule

/// Positioning Strategy 页数据模型（对应 OC `MKCTPositionPageModel`）
public class MKCTSwiftPositionPageModel: NSObject {

    /// GPS Extreme Mode
    public var gpsExtremeMode: Bool = false

    /// Beacon Voltage Report in Bluetooth Fix
    public var bleFix: Bool = false

    private let readQueue = DispatchQueue(label: "PositioningStrategyQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readGpsLimitUploadStatus() {
                self.operationFailedBlock(with: "Read Gps Limit Upload Status Error", block: failedBlock)
                return
            }

            if !self.readBluetoothFix() {
                self.operationFailedBlock(with: "Read Beacon Voltage Report in Bluetooth Fix Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configGpsLimitUploadStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configGpsLimitStatus(isOn) {
                self.operationFailedBlock(with: "Config Gps Limit Upload Status Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configBeaconVoltageStatus(_ isOn: Bool,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configBluetoothFix(isOn) {
                self.operationFailedBlock(with: "Config Beacon Voltage Report in Bluetooth Fix Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readGpsLimitUploadStatus() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readGpsLimitUploadStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.gpsExtremeMode = MKCTSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configGpsLimitStatus(_ isOn: Bool) -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configGpsLimitUploadStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBluetoothFix() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readBeaconVoltageReportInBleFix(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.bleFix = MKCTSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBluetoothFix(_ isOn: Bool) -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configBeaconVoltageReportInBleFixStatus(isOn, sucBlock: {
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
            let error = NSError(domain: "PositioningStrategy",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
