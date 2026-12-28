//
//  MKCTSwiftMessageTypeModel.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit

import MKBaseSwiftModule

/// Message Type Settings 页数据模型（对应 OC `MKCTMessageTypeModel`）
public class MKCTSwiftMessageTypeModel: NSObject {

    /// 0:Unconfirmed 1:Confirmed
    public var deviceInfoType: Int = 0
    /// 0~3
    public var deviceInfoMaxTimes: Int = 0

    /// 0:Unconfirmed 1:Confirmed
    public var heartbeatType: Int = 0
    /// 0~3
    public var heartbeatMaxTimes: Int = 0

    /// 0:Unconfirmed 1:Confirmed
    public var positionType: Int = 0
    /// 0~3
    public var positionMaxTimes: Int = 0

    /// 0:Unconfirmed 1:Confirmed
    public var lowPowerType: Int = 0
    /// 0~3
    public var lowPowerMaxTimes: Int = 0

    /// 0:Unconfirmed 1:Confirmed
    public var shockType: Int = 0
    /// 0~3
    public var shockMaxTimes: Int = 0

    /// 0:Unconfirmed 1:Confirmed
    public var eventType: Int = 0
    /// 0~3
    public var eventMaxTimes: Int = 0

    /// 0:Unconfirmed 1:Confirmed
    public var gpsLimitType: Int = 0
    /// 0~3
    public var gpsLimitMaxTimes: Int = 0

    private let readQueue = DispatchQueue(label: "MessageTypeQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readDeviceInfoPayload() {
                self.operationFailedBlock(with: "Read Device Info Payload Error", block: failedBlock)
                return
            }

            if !self.readHeartbeatPayload() {
                self.operationFailedBlock(with: "Read Heartbeat Payload Error", block: failedBlock)
                return
            }

            if !self.readPositioningPayload() {
                self.operationFailedBlock(with: "Read Positioning Payload Error", block: failedBlock)
                return
            }

            if !self.readLowPowerPayload() {
                self.operationFailedBlock(with: "Read Low-Power Payload Error", block: failedBlock)
                return
            }

            if !self.readShockPayload() {
                self.operationFailedBlock(with: "Read Shock Payload Error", block: failedBlock)
                return
            }

            if !self.readEventPayload() {
                self.operationFailedBlock(with: "Read Event Payload Error", block: failedBlock)
                return
            }

            if !self.readGpsPayload() {
                self.operationFailedBlock(with: "Read GPS Payload Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configDeviceInfoPayload() {
                self.operationFailedBlock(with: "Config Device Info Payload Error", block: failedBlock)
                return
            }

            if !self.configHeartbeatPayload() {
                self.operationFailedBlock(with: "Config Heartbeat Payload Error", block: failedBlock)
                return
            }

            if !self.configPositioningPayload() {
                self.operationFailedBlock(with: "Config Positioning Payload Error", block: failedBlock)
                return
            }

            if !self.configLowPowerPayload() {
                self.operationFailedBlock(with: "Config Low-Power Payload Error", block: failedBlock)
                return
            }

            if !self.configShockPayload() {
                self.operationFailedBlock(with: "Config Shock Payload Error", block: failedBlock)
                return
            }

            if !self.configEventPayload() {
                self.operationFailedBlock(with: "Config Event Payload Error", block: failedBlock)
                return
            }

            if !self.configGpsPayload() {
                self.operationFailedBlock(with: "Config GPS Payload Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func messageType(_ type: Int) -> MKCTSwiftLoRaWANMessageType {
        MKCTSwiftLoRaWANMessageType(rawValue: type) ?? .unconfirmMessage
    }

    private func readDeviceInfoPayload() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readDeviceInfoPayloadData(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.deviceInfoType = MKCTSwiftValue.int(result?["type"])
            self.deviceInfoMaxTimes = MKCTSwiftValue.int(result?["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDeviceInfoPayload() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configDeviceInfoPayload(messageType(deviceInfoType),
                                                      retransmissionTimes: deviceInfoMaxTimes + 1,
                                                      sucBlock: {
                                                          success = true
                                                          self.semaphore.signal()
                                                      }, failedBlock: { _ in
                                                          self.semaphore.signal()
                                                      })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readHeartbeatPayload() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readHeartbeatPayloadData(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.heartbeatType = MKCTSwiftValue.int(result?["type"])
            self.heartbeatMaxTimes = MKCTSwiftValue.int(result?["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configHeartbeatPayload() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configHeartbeatPayload(messageType(heartbeatType),
                                                     retransmissionTimes: heartbeatMaxTimes + 1,
                                                     sucBlock: {
                                                         success = true
                                                         self.semaphore.signal()
                                                     }, failedBlock: { _ in
                                                         self.semaphore.signal()
                                                     })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPositioningPayload() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readPositioningPayloadData(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.positionType = MKCTSwiftValue.int(result?["type"])
            self.positionMaxTimes = MKCTSwiftValue.int(result?["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPositioningPayload() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configPositioningPayload(messageType(positionType),
                                                       retransmissionTimes: positionMaxTimes + 1,
                                                       sucBlock: {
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
        MKCTSwiftInterface.ct_readLowPowerPayloadData(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.lowPowerType = MKCTSwiftValue.int(result?["type"])
            self.lowPowerMaxTimes = MKCTSwiftValue.int(result?["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerPayload() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configLowPowerPayload(messageType(lowPowerType),
                                                    retransmissionTimes: lowPowerMaxTimes + 1,
                                                    sucBlock: {
                                                        success = true
                                                        self.semaphore.signal()
                                                    }, failedBlock: { _ in
                                                        self.semaphore.signal()
                                                    })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readShockPayload() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readShockPayloadData(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.shockType = MKCTSwiftValue.int(result?["type"])
            self.shockMaxTimes = MKCTSwiftValue.int(result?["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configShockPayload() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configShockPayload(messageType(shockType),
                                                 retransmissionTimes: shockMaxTimes + 1,
                                                 sucBlock: {
                                                     success = true
                                                     self.semaphore.signal()
                                                 }, failedBlock: { _ in
                                                     self.semaphore.signal()
                                                 })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readEventPayload() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readEventPayloadData(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.eventType = MKCTSwiftValue.int(result?["type"])
            self.eventMaxTimes = MKCTSwiftValue.int(result?["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configEventPayload() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configEventPayloadWithMessageType(messageType(eventType),
                                                                retransmissionTimes: eventMaxTimes + 1,
                                                                sucBlock: {
                                                                    success = true
                                                                    self.semaphore.signal()
                                                                }, failedBlock: { _ in
                                                                    self.semaphore.signal()
                                                                })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readGpsPayload() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readGPSLimitPayloadData(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.gpsLimitType = MKCTSwiftValue.int(result?["type"])
            self.gpsLimitMaxTimes = MKCTSwiftValue.int(result?["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configGpsPayload() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_configGPSLimitPayload(messageType(gpsLimitType),
                                                    retransmissionTimes: gpsLimitMaxTimes + 1,
                                                    sucBlock: {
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
            let error = NSError(domain: "MessageTypeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
