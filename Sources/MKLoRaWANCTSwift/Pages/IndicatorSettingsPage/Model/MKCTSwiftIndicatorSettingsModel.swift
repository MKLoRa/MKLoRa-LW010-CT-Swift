//
//  MKCTSwiftIndicatorSettingsModel.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit

import MKBaseSwiftModule

/// Indicator Settings 页数据模型（对应 OC `MKCTIndicatorSettingsModel`）
public class MKCTSwiftIndicatorSettingsModel: NSObject, MKCTSwiftIndicatorSettingsProtocol {

    /// Device State
    public var deviceState: Bool = false

    /// Low-power
    public var lowPower: Bool = false

    /// Charging
    public var charging: Bool = false

    /// Full Charge
    public var fullCharge: Bool = false

    /// Bluetooth Broadcast
    public var broadcast: Bool = false

    /// Network Check
    public var networkCheck: Bool = false

    /// In Fix
    public var inFix: Bool = false

    /// Fix Successful
    public var fixSuccessful: Bool = false

    /// Fail To Fix
    public var failToFix: Bool = false

    private let readQueue = DispatchQueue(label: "indicatorSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readIndicatorSettings() {
                self.operationFailedBlock(with: "Read Indicator Settings Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configIndicatorSettings() {
                self.operationFailedBlock(with: "Config Indicator Settings Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readIndicatorSettings() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readIndicatorSettings(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let settings = result?["indicatorSettings"] as? [String: Any] ?? [:]
            self.deviceState = MKCTSwiftValue.bool(settings["deviceState"])
            self.lowPower = MKCTSwiftValue.bool(settings["lowPower"])
            self.charging = MKCTSwiftValue.bool(settings["charging"])
            self.fullCharge = MKCTSwiftValue.bool(settings["fullCharge"])
            self.networkCheck = MKCTSwiftValue.bool(settings["networkCheck"])
            self.inFix = MKCTSwiftValue.bool(settings["inFix"])
            self.fixSuccessful = MKCTSwiftValue.bool(settings["fixSuccessful"])
            self.failToFix = MKCTSwiftValue.bool(settings["failToFix"])
            self.broadcast = MKCTSwiftValue.bool(settings["broadcast"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configIndicatorSettings() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configIndicatorSettings(self, sucBlock: {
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
            let error = NSError(domain: "indicatorSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
