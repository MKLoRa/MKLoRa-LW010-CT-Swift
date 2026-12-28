//
//  MKCTSwiftInterface+Config.swift
//  MKLoRaWANCTSwiftSDK
//
//  Created by aa on 2026/12/23.
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// 多帧指令（过滤的广播名称列表）每一帧的最大字节数
private let maxDataLen = 100

// MARK: - 设备配置接口（对应 OC `MKCTInterface (MKCTConfig)`）

public extension MKCTSwiftInterface {

    // MARK: - System

    /// Device shutdown.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_powerOff(sucBlock: @escaping () -> Void,
                            failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .powerOff,
                   data: "ed01000000",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Restart the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_restartDevice(sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .restartDevice,
                   data: "ed01000100",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Reset.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_factoryReset(sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .factoryReset,
                   data: "ed01000200",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Sync device time.
    /// - Parameters:
    ///   - timestamp: UTC
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configDeviceTime(_ timestamp: UInt,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        let value = String(format: "%1lx", timestamp)
        let commandString = "ed01002004" + value
        configData(withTaskID: .configDeviceTime,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the time zone of the device.
    /// - Parameters:
    ///   - timeZone: -24~28  //(The time zone is in units of 30 minutes, UTC-12:00~UTC+14:00)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configTimeZone(_ timeZone: Int,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        if timeZone < -24 || timeZone > 28 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let zoneString = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(timeZone)
        let commandString = "ed01002101" + zoneString
        configData(withTaskID: .configTimeZone,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Heartbeat Interval.
    /// - Parameters:
    ///   - interval: 1~14400
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configHeartbeatInterval(_ interval: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 14400 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01002202" + value
        configData(withTaskID: .configHeartbeatInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Indicator Settings.
    /// - Parameters:
    ///   - settingsProtocol: protocol.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configIndicatorSettings(_ settingsProtocol: MKCTSwiftIndicatorSettingsProtocol,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let value = MKCTSwiftSDKDataAdopter.parseIndicatorSettingsCommand(settingsProtocol)
        if value.isEmpty {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01002302" + value
        configData(withTaskID: .configIndicatorSettings,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Hall Power Off Status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configHallPowerOffStatus(_ isOn: Bool,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0100250101" : "ed0100250100")
        configData(withTaskID: .configHallPowerOffStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Shutdown Payload Status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configShutdownPayloadStatus(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0100260101" : "ed0100260100")
        configData(withTaskID: .configShutdownPayloadStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Buzzer sound selection.
    /// - Parameters:
    ///   - type: type
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configBuzzerSoundType(_ type: MKCTSwiftBuzzerSoundType,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let commandString = "ed01002701" + value
        configData(withTaskID: .configBuzzerSoundType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure three-axis sensor wake-up conditions.
    /// - Parameters:
    ///   - threshold: 1 x 16mg ~ 20 x 16mg
    ///   - duration: 1 x 10ms ~ 10 x 10ms
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configThreeAxisWakeupConditions(_ threshold: Int,
                                                   duration: Int,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        if threshold < 1 || threshold > 20 || duration < 1 || duration > 10 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let thresholdString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let durationString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 1)
        let commandString = "ed01002802" + thresholdString + durationString
        configData(withTaskID: .configThreeAxisWakeupConditions,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure three-axis data motion detection judgment parameters.
    /// - Parameters:
    ///   - threshold: 10 x 2mg ~ 250 x 2mg
    ///   - duration: 1 x 5ms ~ 50 x 5ms
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configThreeAxisMotionParameters(_ threshold: Int,
                                                   duration: Int,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        if threshold < 10 || threshold > 250 || duration < 1 || duration > 50 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let thresholdString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let durationString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 1)
        let commandString = "ed01002902" + thresholdString + durationString
        configData(withTaskID: .configThreeAxisMotionParameters,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - Battery

    /// Battery Reset.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_batteryReset(sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .batteryReset,
                   data: "ed01010000",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The power of the device is lower than how much, it is judged as a low power state.
    /// - Parameters:
    ///   - prompt: prompt
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configLowPowerPrompt(_ prompt: MKCTSwiftLowPowerPrompt,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed01010401" + MKSwiftBleSDKAdopter.fetchHexValue(UInt(prompt.rawValue), byteLen: 1)
        configData(withTaskID: .configLowPowerPrompt,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Whether to trigger a heartbeat when the device is low on battery.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configLowPowerPayloadStatus(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0101060101" : "ed0101060100")
        configData(withTaskID: .configLowPowerPayloadStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low power information packet reporting interval in low power state.
    /// - Parameters:
    ///   - interval: 1~255
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configLowPowerPayloadInterval(_ interval: Int,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 255 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01010701" + value
        configData(withTaskID: .configLowPowerPayloadInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Automatically power on after charging.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configAutoPowerOnAfterCharging(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0101080101" : "ed0101080100")
        configData(withTaskID: .configAutoPowerOnAfterCharging,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - BLE

    /// Is a password required when the device is connected.
    /// - Parameters:
    ///   - need: need
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configNeedPassword(_ need: Bool,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (need ? "ed0102000101" : "ed0102000100")
        configData(withTaskID: .configNeedPassword,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Password required to connect the device.
    /// - Parameters:
    ///   - password: 8 Characters.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configPassword(_ password: String,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        if password.isEmpty || password.count != 8 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        var commandData = ""
        for char in password.utf16 {
            commandData += String(format: "%1lx", UInt(char))
        }
        let commandString = "ed01020108" + commandData
        configData(withTaskID: .configPassword,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Broadcast timeout time in Bluetooth configuration mode.
    /// - Parameters:
    ///   - timeout: 1~60
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configBroadcastTimeout(_ timeout: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if timeout < 1 || timeout > 60 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 1)
        let commandString = "ed01020201" + value
        configData(withTaskID: .configBroadcastTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Beacon status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configBeaconStatus(_ isOn: Bool,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0102030101" : "ed0102030100")
        configData(withTaskID: .configBeaconStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The adv interval of the device.
    /// - Parameters:
    ///   - interval: 1~100, Unit:100ms
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configAdvInterval(_ interval: Int,
                                     sucBlock: @escaping () -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 100 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01020401" + value
        configData(withTaskID: .configAdvInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The txPower of device.
    /// - Parameters:
    ///   - txPower: txPower
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configTxPower(_ txPower: MKCTSwiftTxPower,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed01020501" + MKCTSwiftSDKDataAdopter.fetchTxPower(txPower)
        configData(withTaskID: .configTxPower,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The broadcast name of the device.
    /// - Parameters:
    ///   - deviceName: 1~16 Characters.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configDeviceName(_ deviceName: String,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        if deviceName.count > 16 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        var tempString = ""
        for char in deviceName.utf16 {
            tempString += String(format: "%1lx", UInt(char))
        }
        var lenString = String(format: "%1lx", deviceName.count)
        if lenString.count == 1 {
            lenString = "0" + lenString
        }
        let commandString = "ed010206" + lenString + tempString
        configData(withTaskID: .configDeviceName,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - Mode

    /// The working mode of the device.
    /// - Parameters:
    ///   - deviceMode: deviceMode
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configWorkMode(_ deviceMode: MKCTSwiftDeviceMode,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        let value = MKCTSwiftSDKDataAdopter.fetchDeviceModeValue(deviceMode)
        let commandString = "ed01030001" + value
        configData(withTaskID: .configWorkMode,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Standby Mode positioning strategy.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configStandbyModePositioningStrategy(_ strategy: MKCTSwiftPositioningStrategy,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKCTSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed01031001" + strategyString
        configData(withTaskID: .configStandbyModePositioningStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Periodic Mode positioning strategy.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configPeriodicModePositioningStrategy(_ strategy: MKCTSwiftPositioningStrategy,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKCTSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed01032001" + strategyString
        configData(withTaskID: .configPeriodicModePositioningStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Periodic Mode reporting interval.
    /// - Parameters:
    ///   - interval: 1~14400
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configPeriodicModeReportInterval(_ interval: Int64,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 14400 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01032102" + value
        configData(withTaskID: .configPeriodicModeReportInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Timing Mode positioning strategy.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configTimingModePositioningStrategy(_ strategy: MKCTSwiftPositioningStrategy,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKCTSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed01033001" + strategyString
        configData(withTaskID: .configTimingModePositioningStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Timing Mode Reporting Time Point.
    /// - Parameters:
    ///   - dataList: The max count is 10.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configTimingModeReportingTimePoint(_ dataList: [MKCTSwiftTimingModeReportingTimePointProtocol],
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let dataString = MKCTSwiftSDKDataAdopter.fetchTimingModeReportingTimePoint(dataList)
        if dataString.isEmpty {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed010331" + dataString
        configData(withTaskID: .configTimingModeReportingTimePoint,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Notify Event On Start.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configMotionModeEventsNotifyEventOnStart(_ isOn: Bool,
                                                            sucBlock: @escaping () -> Void,
                                                            failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103400101" : "ed0103400100")
        configData(withTaskID: .configMotionModeEventsNotifyEventOnStart,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Fix On Start.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configMotionModeEventsFixOnStart(_ isOn: Bool,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103410101" : "ed0103410100")
        configData(withTaskID: .configMotionModeEventsFixOnStart,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Motion Mode Pos-Strategy On Start.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configMotionModePosStrategyOnStart(_ strategy: MKCTSwiftPositioningStrategy,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKCTSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed01034201" + strategyString
        configData(withTaskID: .configMotionModePosStrategyOnStart,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Motion Mode Number Of Fix On Start.
    /// - Parameters:
    ///   - number: 1~10
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configMotionModeNumberOfFixOnStart(_ number: Int,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        if number < 1 || number > 10 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        let commandString = "ed01034301" + value
        configData(withTaskID: .configMotionModeNumberOfFixOnStart,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Notify Event In Trip.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configMotionModeEventsNotifyEventInTrip(_ isOn: Bool,
                                                           sucBlock: @escaping () -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103500101" : "ed0103500100")
        configData(withTaskID: .configMotionModeEventsNotifyEventInTrip,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Fix In Trip.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configMotionModeEventsFixInTrip(_ isOn: Bool,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103510101" : "ed0103510100")
        configData(withTaskID: .configMotionModeEventsFixInTrip,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Motion Mode Pos-Strategy In Trip.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configMotionModePosStrategyInTrip(_ strategy: MKCTSwiftPositioningStrategy,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKCTSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed01035201" + strategyString
        configData(withTaskID: .configMotionModePosStrategyInTrip,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Motion Mode Report Interval In Trip.
    /// - Parameters:
    ///   - interval: 10~86400
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configMotionModeReportIntervalInTrip(_ interval: Int64,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 86400 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 4)
        let commandString = "ed01035304" + value
        configData(withTaskID: .configMotionModeReportIntervalInTrip,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Notify Event On End.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configMotionModeEventsNotifyEventOnEnd(_ isOn: Bool,
                                                          sucBlock: @escaping () -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103600101" : "ed0103600100")
        configData(withTaskID: .configMotionModeEventsNotifyEventOnEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Fix On End.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configMotionModeEventsFixOnEnd(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103610101" : "ed0103610100")
        configData(withTaskID: .configMotionModeEventsFixOnEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Motion Mode Pos-Strategy On End.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configMotionModePosStrategyOnEnd(_ strategy: MKCTSwiftPositioningStrategy,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKCTSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed01036201" + strategyString
        configData(withTaskID: .configMotionModePosStrategyOnEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Motion Mode Report Interval On End.
    /// - Parameters:
    ///   - interval: 10~300
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configMotionModeReportIntervalOnEnd(_ interval: Int,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 300 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01036302" + value
        configData(withTaskID: .configMotionModeReportIntervalOnEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Motion Mode Number Of Fix On End.
    /// - Parameters:
    ///   - number: 1~10
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configMotionModeNumberOfFixOnEnd(_ number: Int,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        if number < 1 || number > 10 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        let commandString = "ed01036401" + value
        configData(withTaskID: .configMotionModeNumberOfFixOnEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Motion Mode Trip End Timeout.(Unit:10s)
    /// - Parameters:
    ///   - time: 1~180
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configMotionModeTripEndTimeout(_ time: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if time < 1 || time > 180 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(time), byteLen: 1)
        let commandString = "ed01036501" + value
        configData(withTaskID: .configMotionModeTripEndTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Fix On Stationary State.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configMotionModeEventsFixOnStationaryState(_ isOn: Bool,
                                                              sucBlock: @escaping () -> Void,
                                                              failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103700101" : "ed0103700100")
        configData(withTaskID: .configMotionModeEventsFixOnStationaryState,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Pos-Strategy On Stationary.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configPosStrategyOnStationary(_ strategy: MKCTSwiftPositioningStrategy,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKCTSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed01037101" + strategyString
        configData(withTaskID: .configPosStrategyOnStationary,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Report Interval On Stationary.
    /// - Parameters:
    ///   - interval: 1~14400
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configReportIntervalOnStationary(_ interval: Int,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 14400 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01037202" + value
        configData(withTaskID: .configReportIntervalOnStationary,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Time-Segmented Mode Positioning Strategy.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configTimeSegmentedModeStrategy(_ strategy: MKCTSwiftPositioningStrategy,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKCTSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed01038001" + strategyString
        configData(withTaskID: .configTimeSegmentedModeStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Time-Segmented Mode Time Period Setting.
    /// - Parameters:
    ///   - dataList: The max count is 3.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configTimeSegmentedModeTimePeriodSetting(_ dataList: [MKCTSwiftTimeSegmentedModeTimePeriodSettingProtocol],
                                                            sucBlock: @escaping () -> Void,
                                                            failedBlock: @escaping (Error) -> Void) {
        let dataString = MKCTSwiftSDKDataAdopter.fetchimeSegmentedModeTimePeriodSetting(dataList)
        if dataString.isEmpty {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed010381" + dataString
        configData(withTaskID: .configTimeSegmentedModeTimePeriodSetting,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - BLE filter

    /// Filtering RSSI.
    /// - Parameters:
    ///   - rssi: -127~0
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configRssiFilterValue(_ rssi: Int,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        if rssi < -127 || rssi > 0 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let rssiValue = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(rssi)
        let commandString = "ed01040101" + rssiValue
        configData(withTaskID: .configRssiFilterValue,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter relationship.
    /// - Parameters:
    ///   - relationship: relationship
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterRelationship(_ relationship: MKCTSwiftFilterRelationship,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(relationship.rawValue), byteLen: 1)
        let commandString = "ed01040201" + value
        configData(withTaskID: .configFilterRelationship,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by MAC Precise Match.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByMacPreciseMatch(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104100101" : "ed0104100100")
        configData(withTaskID: .configFilterByMacPreciseMatch,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by MAC Reverse Filter.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByMacReverseFilter(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104110101" : "ed0104110100")
        configData(withTaskID: .configFilterByMacReverseFilter,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by MAC Address List, the max count is 10.
    /// - Parameters:
    ///   - macList: macList
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterMACAddressList(_ macList: [String],
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        if macList.count > 10 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        var macString = ""
        if macList.count > 0 {
            for mac in macList {
                if mac.count % 2 != 0 || mac.isEmpty || mac.count > 12
                    || !MKSwiftBleSDKAdopter.checkHexCharacter(mac) {
                    failedBlock(MKCTSwiftError.operation("Params error"))
                    return
                }
                let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(mac.count / 2), byteLen: 1)
                let string = tempLen + mac
                macString += string
            }
        }
        let dataLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(macString.count / 2), byteLen: 1)
        let commandString = "ed010412" + dataLen + macString
        configData(withTaskID: .configFilterMACAddressList,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by Adv Name Precise Match.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByAdvNamePreciseMatch(_ isOn: Bool,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104180101" : "ed0104180100")
        configData(withTaskID: .configFilterByAdvNamePreciseMatch,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by Adv Name Reverse Filter.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByAdvNameReverseFilter(_ isOn: Bool,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104190101" : "ed0104190100")
        configData(withTaskID: .configFilterByAdvNameReverseFilter,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by Adv Name List, the max count is 10.
    /// - Parameters:
    ///   - nameList: nameList
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterAdvNameList(_ nameList: [String],
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        if nameList.count > 10 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        if nameList.count == 0 {
            // 无列表
            let commandString = "ee01041a010000"
            configData(withTaskID: .configFilterAdvNameList,
                       data: commandString,
                       sucBlock: sucBlock,
                       failedBlock: failedBlock)
            return
        }
        var nameString = ""
        if nameList.count > 0 {
            for name in nameList {
                guard !name.isEmpty, name.count <= 20, MKSwiftBleSDKAdopter.asciiString(name) else {
                    failedBlock(MKCTSwiftError.operation("Params error"))
                    return
                }
                var nameAscii = ""
                for char in name.utf16 {
                    nameAscii += String(format: "%1lx", UInt(char))
                }
                let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(nameAscii.count / 2), byteLen: 1)
                let string = tempLen + nameAscii
                nameString += string
            }
        }
        let totalLen = nameString.count / 2
        var totalNum = totalLen / maxDataLen
        if totalLen % maxDataLen != 0 {
            totalNum += 1
        }
        var commandList: [String] = []
        for i in 0..<totalNum {
            if i == totalNum - 1 {
                // 最后一帧
                let start = nameString.index(nameString.startIndex, offsetBy: i * 2 * maxDataLen)
                commandList.append(String(nameString[start...]))
            } else {
                let start = nameString.index(nameString.startIndex, offsetBy: i * 2 * maxDataLen)
                let end = nameString.index(start, offsetBy: 2 * maxDataLen)
                commandList.append(String(nameString[start..<end]))
            }
        }
        let totalNumberHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(totalNum), byteLen: 1)

        let dataQueue = DispatchQueue(label: "filterNameListQueue")
        let timer = DispatchSource.makeTimerSource(queue: dataQueue)
        nonisolated(unsafe) var commandIndex = 0
        timer.schedule(deadline: .now(), repeating: .milliseconds(50))
        timer.setEventHandler {
            if commandIndex >= commandList.count {
                // 停止
                timer.cancel()
                let operation = MKCTSwiftOperation(operationID: .configFilterAdvNameList, commandBlock: {
                }, completeBlock: { error, returnData in
                    let resultDic = returnData as? [String: Any]
                    let success = (resultDic?["success"] as? Bool) ?? false
                    if !success {
                        MKCTSwiftCentralManager.shared.operationFailed(MKCTSwiftError.operation("Set params error"),
                                                                       block: failedBlock)
                        return
                    }
                    MKCTSwiftCentralManager.shared.dispatchMainSafe {
                        sucBlock()
                    }
                })
                MKCTSwiftCentralManager.shared.addOperation(operation)
                return
            }
            let tempCommandString = commandList[commandIndex]
            let indexHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(commandIndex), byteLen: 1)
            let totalLenHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(tempCommandString.count / 2), byteLen: 1)
            let commandString = "ee01041a" + totalNumberHex + indexHex + totalLenHex + tempCommandString
            MKCTSwiftCentralManager.shared.saveToLogData(commandString, appToDevice: true)
            if let customCharacteristic = MKSwiftBleBaseCentralManager.shared.peripheral()?.mk_ct_custom {
                MKSwiftBleBaseCentralManager.shared.sendDataToPeripheral(commandString,
                                                                         characteristic: customCharacteristic,
                                                                         type: .withResponse)
            }
            commandIndex += 1
        }
        timer.resume()
    }

    /// Filter by Beacon Status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByBeaconStatus(_ isOn: Bool,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104200101" : "ed0104200100")
        configData(withTaskID: .configFilterByBeaconStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by Beacon Major.
    /// - Parameters:
    ///   - minValue: 0~65535
    ///   - maxValue: minValue~65535
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByBeaconMajor(minValue: Int,
                                             maxValue: Int,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed01042104" + minString + maxString
        configData(withTaskID: .configFilterByBeaconMajor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by Beacon Minor.
    /// - Parameters:
    ///   - minValue: 0~65535
    ///   - maxValue: minValue~65535
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByBeaconMinor(minValue: Int,
                                             maxValue: Int,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed01042204" + minString + maxString
        configData(withTaskID: .configFilterByBeaconMinor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by Beacon UUID.
    /// - Parameters:
    ///   - uuid: uuid, 32 Characters
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByBeaconUUID(_ uuid: String?,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if let uuid = uuid, uuid.count > 32 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let content = uuid ?? ""
        if !content.isEmpty {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(content) || content.count % 2 != 0 {
                failedBlock(MKCTSwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(content.count / 2), byteLen: 1)
        let commandString = "ed010423" + lenString + content
        configData(withTaskID: .configFilterByBeaconUUID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by UID Status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByUIDStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104280101" : "ed0104280100")
        configData(withTaskID: .configFilterByUIDStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by UID Namespace ID.
    /// - Parameters:
    ///   - namespaceID: namespaceID, 20 Characters
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByUIDNamespaceID(_ namespaceID: String?,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        if let namespaceID = namespaceID, namespaceID.count > 20 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let content = namespaceID ?? ""
        if !content.isEmpty {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(content) || content.count % 2 != 0 {
                failedBlock(MKCTSwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(content.count / 2), byteLen: 1)
        let commandString = "ed010429" + lenString + content
        configData(withTaskID: .configFilterByUIDNamespaceID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by UID Instance ID.
    /// - Parameters:
    ///   - instanceID: instanceID, 12 Characters
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByUIDInstanceID(_ instanceID: String?,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if let instanceID = instanceID, instanceID.count > 12 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let content = instanceID ?? ""
        if !content.isEmpty {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(content) || content.count % 2 != 0 {
                failedBlock(MKCTSwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(content.count / 2), byteLen: 1)
        let commandString = "ed01042a" + lenString + content
        configData(withTaskID: .configFilterByUIDInstanceID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by URL Status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByURLStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104300101" : "ed0104300100")
        configData(withTaskID: .configFilterByURLStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by URL Content.
    /// - Parameters:
    ///   - content: content, 100 Characters
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByURLContent(_ content: String,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if content.count > 100 || !MKSwiftBleSDKAdopter.asciiString(content) {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        if content.count == 0 {
            let commandString = "ed01043100"
            configData(withTaskID: .configFilterByURLContent,
                       data: commandString,
                       sucBlock: sucBlock,
                       failedBlock: failedBlock)
            return
        }
        var tempString = ""
        for char in content.utf16 {
            tempString += String(format: "%1lx", UInt(char))
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(content.count), byteLen: 1)
        let commandString = "ed010431" + lenString + tempString
        configData(withTaskID: .configFilterByURLContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by TLM Status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByTLMStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104380101" : "ed0104380100")
        configData(withTaskID: .configFilterByTLMStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by TLM Version.
    /// - Parameters:
    ///   - version: version
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByTLMVersion(_ version: MKCTSwiftFilterByTLMVersion,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        var versionString = "00"
        if version == .version0 {
            versionString = "01"
        } else if version == .version1 {
            versionString = "02"
        }
        let commandString = "ed01043901" + versionString
        configData(withTaskID: .configFilterByTLMVersion,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by BXP-beacon Status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByBXPBeaconStatus(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104400101" : "ed0104400100")
        configData(withTaskID: .configFilterByBXPBeaconStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by BXP-beacon Major.
    /// - Parameters:
    ///   - minValue: 0~65535
    ///   - maxValue: minValue~65535
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByBXPBeaconMajor(minValue: Int,
                                                 maxValue: Int,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed01044104" + minString + maxString
        configData(withTaskID: .configFilterByBXPBeaconMajor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by BXP-beacon Minor.
    /// - Parameters:
    ///   - minValue: 0~65535
    ///   - maxValue: minValue~65535
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByBXPBeaconMinor(minValue: Int,
                                                 maxValue: Int,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed01044204" + minString + maxString
        configData(withTaskID: .configFilterByBXPBeaconMinor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by BXP-beacon UUID.
    /// - Parameters:
    ///   - uuid: uuid, 32 Characters
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByBXPBeaconUUID(_ uuid: String?,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if let uuid = uuid, uuid.count > 32 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let content = uuid ?? ""
        if !content.isEmpty {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(content) || content.count % 2 != 0 {
                failedBlock(MKCTSwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(content.count / 2), byteLen: 1)
        let commandString = "ed010443" + lenString + content
        configData(withTaskID: .configFilterByBXPBeaconUUID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// BXP ACC Filter Status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configBXPAccFilterStatus(_ isOn: Bool,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104500101" : "ed0104500100")
        configData(withTaskID: .configBXPAccFilterStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// BXP TH Filter Status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configBXPTHFilterStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104580101" : "ed0104580100")
        configData(withTaskID: .configBXPTHFilterStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by BXP-Device Info Status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByBXPDeviceInfoStatus(_ isOn: Bool,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104600101" : "ed0104600100")
        configData(withTaskID: .configFilterByBXPDeviceInfoStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by BXP-Button Status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByBXPButtonStatus(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104680101" : "ed0104680100")
        configData(withTaskID: .configFilterByBXPButtonStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by BXP-Button Alarm Status.
    /// - Parameters:
    ///   - singlePress: singlePress
    ///   - doublePress: doublePress
    ///   - longPress: longPress
    ///   - abnormalInactivity: abnormalInactivity
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByBXPButtonAlarmStatus(_ singlePress: Bool,
                                                      doublePress: Bool,
                                                      longPress: Bool,
                                                      abnormalInactivity: Bool,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed01046904" + (singlePress ? "01" : "00") + (doublePress ? "01" : "00")
            + (longPress ? "01" : "00") + (abnormalInactivity ? "01" : "00")
        configData(withTaskID: .configFilterByBXPButtonAlarmStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by BXP-TagID Status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByBXPTagIDStatus(_ isOn: Bool,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104700101" : "ed0104700100")
        configData(withTaskID: .configFilterByBXPTagIDStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by BXP-TagID Precise Match.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configPreciseMatchTagIDStatus(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104710101" : "ed0104710100")
        configData(withTaskID: .configPreciseMatchTagIDStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by BXP-TagID Reverse Filter.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configReverseFilterTagIDStatus(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104720101" : "ed0104720100")
        configData(withTaskID: .configReverseFilterTagIDStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by BXP-TagID List, the max count is 10.
    /// - Parameters:
    ///   - tagIDList: tagIDList
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterBXPTagIDList(_ tagIDList: [String],
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if tagIDList.count > 10 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        var tagIDString = ""
        if tagIDList.count > 0 {
            for tagID in tagIDList {
                if tagID.count % 2 != 0 || tagID.isEmpty || tagID.count > 12
                    || !MKSwiftBleSDKAdopter.checkHexCharacter(tagID) {
                    failedBlock(MKCTSwiftError.operation("Params error"))
                    return
                }
                let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(tagID.count / 2), byteLen: 1)
                let string = tempLen + tagID
                tagIDString += string
            }
        }
        let dataLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(tagIDString.count / 2), byteLen: 1)
        let commandString = "ed010473" + dataLen + tagIDString
        configData(withTaskID: .configFilterBXPTagIDList,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by TOF Status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByTofStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104780101" : "ed0104780100")
        configData(withTaskID: .configFilterByTofStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by TOF List, the max count is 10.
    /// - Parameters:
    ///   - codeList: codeList
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterBXPTofList(_ codeList: [String],
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if codeList.count > 10 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        var codeString = ""
        if codeList.count > 0 {
            for code in codeList {
                if code.count % 2 != 0 || code.isEmpty || code.count > 4
                    || !MKSwiftBleSDKAdopter.checkHexCharacter(code) {
                    failedBlock(MKCTSwiftError.operation("Params error"))
                    return
                }
                let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(code.count / 2), byteLen: 1)
                let string = tempLen + code
                codeString += string
            }
        }
        let dataLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(codeString.count / 2), byteLen: 1)
        let commandString = "ed010479" + dataLen + codeString
        configData(withTaskID: .configFilterBXPTofList,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by PIR Status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByPirStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104800101" : "ed0104800100")
        configData(withTaskID: .configFilterByPirStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by PIR Detection Status.
    /// - Parameters:
    ///   - status: status
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByPirDetectionStatus(_ status: MKCTSwiftDetectionStatus,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(status.rawValue), byteLen: 1)
        let commandString = "ed01048101" + valueString
        configData(withTaskID: .configFilterByPirDetectionStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by PIR Sensor Sensitivity.
    /// - Parameters:
    ///   - sensitivity: sensitivity
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByPirSensorSensitivity(_ sensitivity: MKCTSwiftSensorSensitivity,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(sensitivity.rawValue), byteLen: 1)
        let commandString = "ed01048201" + valueString
        configData(withTaskID: .configFilterByPirSensorSensitivity,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by PIR Door Status.
    /// - Parameters:
    ///   - status: status
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByPirDoorStatus(_ status: MKCTSwiftDoorStatus,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(status.rawValue), byteLen: 1)
        let commandString = "ed01048301" + valueString
        configData(withTaskID: .configFilterByPirDoorStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by PIR Delay Response Status.
    /// - Parameters:
    ///   - status: status
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByPirDelayResponseStatus(_ status: MKCTSwiftDelayResponseStatus,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(status.rawValue), byteLen: 1)
        let commandString = "ed01048401" + valueString
        configData(withTaskID: .configFilterByPirDelayResponseStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by PIR Major.
    /// - Parameters:
    ///   - minValue: 0~65535
    ///   - maxValue: minValue~65535
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByPirMajor(minValue: Int,
                                          maxValue: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed01048504" + minString + maxString
        configData(withTaskID: .configFilterByPirMajor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by PIR Minor.
    /// - Parameters:
    ///   - minValue: 0~65535
    ///   - maxValue: minValue~65535
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByPirMinor(minValue: Int,
                                          maxValue: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed01048604" + minString + maxString
        configData(withTaskID: .configFilterByPirMinor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by Other Status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByOtherStatus(_ isOn: Bool,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104f80101" : "ed0104f80100")
        configData(withTaskID: .configFilterByOtherStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by Other Relationship.
    /// - Parameters:
    ///   - relationship: relationship
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByOtherRelationship(_ relationship: MKCTSwiftFilterByOther,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        let type = MKCTSwiftSDKDataAdopter.parseOtherRelationshipToCmd(relationship)
        let commandString = "ed0104f901" + type
        configData(withTaskID: .configFilterByOtherRelationship,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filter by Other Conditions, the max count is 3.
    /// - Parameters:
    ///   - conditions: conditions
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configFilterByOtherConditions(_ conditions: [MKCTSwiftBLEFilterRawDataProtocol],
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if conditions.count > 3 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        var dataContent = ""
        for filterProtocol in conditions {
            if !MKCTSwiftSDKDataAdopter.isConfirmRawFilterProtocol(filterProtocol) {
                failedBlock(MKCTSwiftError.operation("Params error"))
                return
            }
            let start = MKSwiftBleSDKAdopter.fetchHexValue(UInt(filterProtocol.minIndex), byteLen: 1)
            let end = MKSwiftBleSDKAdopter.fetchHexValue(UInt(filterProtocol.maxIndex), byteLen: 1)
            let content = filterProtocol.dataType + start + end + filterProtocol.rawData
            let tempLenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(content.count / 2), byteLen: 1)
            dataContent += (tempLenString + content)
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(dataContent.count / 2), byteLen: 1)
        let commandString = "ed0104fa" + lenString + dataContent
        configData(withTaskID: .configFilterByOtherConditions,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - LoRaWAN

    /// LoRaWAN Region.
    /// - Parameters:
    ///   - region: region
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configRegion(_ region: MKCTSwiftLoRaWANRegion,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed01050101" + MKCTSwiftSDKDataAdopter.lorawanRegionString(region)
        configData(withTaskID: .configRegion,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// LoRaWAN Modem.
    /// - Parameters:
    ///   - modem: modem
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configModem(_ modem: MKCTSwiftLoRaWANModem,
                               sucBlock: @escaping () -> Void,
                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (modem == .abp) ? "ed0105020101" : "ed0105020102"
        configData(withTaskID: .configModem,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// DevEUI.
    /// - Parameters:
    ///   - devEUI: 16 Characters
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configDEVEUI(_ devEUI: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if devEUI.isEmpty || devEUI.count != 16 || !MKSwiftBleSDKAdopter.checkHexCharacter(devEUI) {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050308" + devEUI
        configData(withTaskID: .configDEVEUI,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// AppEUI.
    /// - Parameters:
    ///   - appEUI: 16 Characters
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configAPPEUI(_ appEUI: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if appEUI.isEmpty || appEUI.count != 16 || !MKSwiftBleSDKAdopter.checkHexCharacter(appEUI) {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050408" + appEUI
        configData(withTaskID: .configAPPEUI,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// AppKey.
    /// - Parameters:
    ///   - appKey: 32 Characters
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configAPPKEY(_ appKey: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if appKey.isEmpty || appKey.count != 32 || !MKSwiftBleSDKAdopter.checkHexCharacter(appKey) {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050510" + appKey
        configData(withTaskID: .configAPPKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// DevAddr.
    /// - Parameters:
    ///   - devAddr: 8 Characters
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configDEVADDR(_ devAddr: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if devAddr.isEmpty || devAddr.count != 8 || !MKSwiftBleSDKAdopter.checkHexCharacter(devAddr) {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050604" + devAddr
        configData(withTaskID: .configDEVADDR,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// AppSkey.
    /// - Parameters:
    ///   - appSkey: 32 Characters
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configAPPSKEY(_ appSkey: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if appSkey.isEmpty || appSkey.count != 32 || !MKSwiftBleSDKAdopter.checkHexCharacter(appSkey) {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050710" + appSkey
        configData(withTaskID: .configAPPSKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// NwkSkey.
    /// - Parameters:
    ///   - nwkSkey: 32 Characters
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configNWKSKEY(_ nwkSkey: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if nwkSkey.isEmpty || nwkSkey.count != 32 || !MKSwiftBleSDKAdopter.checkHexCharacter(nwkSkey) {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050810" + nwkSkey
        configData(withTaskID: .configNWKSKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// ADR ACK LIMIT.
    /// - Parameters:
    ///   - value: 1~255
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configLorawanADRACKLimit(_ value: Int,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if value < 1 || value > 255 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value), byteLen: 1)
        let commandString = "ed01050a01" + valueString
        configData(withTaskID: .configLorawanADRACKLimit,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// ADR ACK DELAY.
    /// - Parameters:
    ///   - value: 1~255
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configLorawanADRACKDelay(_ value: Int,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if value < 1 || value > 255 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value), byteLen: 1)
        let commandString = "ed01050b01" + valueString
        configData(withTaskID: .configLorawanADRACKDelay,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// CH.
    /// - Parameters:
    ///   - chlValue: 0~95
    ///   - chhValue: chlValue~95
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configCHL(_ chlValue: Int,
                             CHH chhValue: Int,
                             sucBlock: @escaping () -> Void,
                             failedBlock: @escaping (Error) -> Void) {
        if chlValue < 0 || chlValue > 95 || chhValue < chlValue || chhValue > 95 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let lowValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(chlValue), byteLen: 1)
        let highValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(chhValue), byteLen: 1)
        let commandString = "ed01052002" + lowValue + highValue
        configData(withTaskID: .configCHValue,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// DR.
    /// - Parameters:
    ///   - drValue: 0~5
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configDR(_ drValue: Int,
                            sucBlock: @escaping () -> Void,
                            failedBlock: @escaping (Error) -> Void) {
        if drValue < 0 || drValue > 5 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(drValue), byteLen: 1)
        let commandString = "ed01052101" + value
        configData(withTaskID: .configDRValue,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Uplink sending strategy.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - transmissions: 1~2
    ///   - DRL: 0~6
    ///   - DRH: DRL~6
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configUplinkStrategy(_ isOn: Bool,
                                        transmissions: Int,
                                        DRL: Int,
                                        DRH: Int,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        if !isOn && (DRL < 0 || DRL > 6 || DRH < DRL || DRH > 6 || transmissions < 1 || transmissions > 2) {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let lowValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(DRL), byteLen: 1)
        let highValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(DRH), byteLen: 1)
        let transmissionsValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(transmissions), byteLen: 1)
        let commandString = "ed01052204" + (isOn ? "01" : "00") + transmissionsValue + lowValue + highValue
        configData(withTaskID: .configUplinkStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Duty cycle status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configDutyCycleStatus(_ isOn: Bool,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0105230101" : "ed0105230100")
        configData(withTaskID: .configDutyCycleStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Time sync interval.
    /// - Parameters:
    ///   - interval: 0~255
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configTimeSyncInterval(_ interval: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if interval < 0 || interval > 255 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01054001" + value
        configData(withTaskID: .configTimeSyncInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Network check interval.
    /// - Parameters:
    ///   - interval: 0~255
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configLorawanNetworkCheckInterval(_ interval: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        if interval < 0 || interval > 255 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01054101" + value
        configData(withTaskID: .configNetworkCheckInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Device Info Payload With MessageType.
    /// - Parameters:
    ///   - type: type
    ///   - times: 1~4
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configDeviceInfoPayload(_ type: MKCTSwiftLoRaWANMessageType,
                                           retransmissionTimes times: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055002" + typeValue + timeValue
        configData(withTaskID: .configDeviceInfoPayload,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Heartbeat Payload With MessageType.
    /// - Parameters:
    ///   - type: type
    ///   - times: 1~4
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configHeartbeatPayload(_ type: MKCTSwiftLoRaWANMessageType,
                                          retransmissionTimes times: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055102" + typeValue + timeValue
        configData(withTaskID: .configHeartbeatPayload,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low Power Payload With MessageType.
    /// - Parameters:
    ///   - type: type
    ///   - times: 1~4
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configLowPowerPayload(_ type: MKCTSwiftLoRaWANMessageType,
                                         retransmissionTimes times: Int,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055202" + typeValue + timeValue
        configData(withTaskID: .configLowPowerPayload,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Event Payload With MessageType.
    /// - Parameters:
    ///   - type: type
    ///   - times: 1~4
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configEventPayloadWithMessageType(_ type: MKCTSwiftLoRaWANMessageType,
                                                     retransmissionTimes times: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055402" + typeValue + timeValue
        configData(withTaskID: .configEventPayloadWithMessageType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Positioning Payload With MessageType.
    /// - Parameters:
    ///   - type: type
    ///   - times: 1~4
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configPositioningPayload(_ type: MKCTSwiftLoRaWANMessageType,
                                            retransmissionTimes times: Int,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055502" + typeValue + timeValue
        configData(withTaskID: .configPositioningPayload,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Shock Payload With MessageType.
    /// - Parameters:
    ///   - type: type
    ///   - times: 1~4
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configShockPayload(_ type: MKCTSwiftLoRaWANMessageType,
                                      retransmissionTimes times: Int,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055702" + typeValue + timeValue
        configData(withTaskID: .configShockPayload,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Man Down Detection Payload With MessageType.
    /// - Parameters:
    ///   - type: type
    ///   - times: 1~4
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configManDownDetectionPayload(_ type: MKCTSwiftLoRaWANMessageType,
                                                 retransmissionTimes times: Int,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055802" + typeValue + timeValue
        configData(withTaskID: .configManDownDetectionPayload,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// GPS Limit Payload With MessageType.
    /// - Parameters:
    ///   - type: type
    ///   - times: 1~4
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configGPSLimitPayload(_ type: MKCTSwiftLoRaWANMessageType,
                                         retransmissionTimes times: Int,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055b02" + typeValue + timeValue
        configData(withTaskID: .configGPSLimitPayload,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - Auxiliary function

    /// Downlink positioning strategy.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configDownlinkPositioningStrategy(_ strategy: MKCTSwiftPositioningStrategy,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKCTSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed01060001" + strategyString
        configData(withTaskID: .configDownlinkPositioningStrategyy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Shock detection status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configShockDetectionStatus(_ isOn: Bool,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0106100101" : "ed0106100100")
        configData(withTaskID: .configShockDetectionStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Shock detection thresholds. Unit:10ms
    /// - Parameters:
    ///   - threshold: 10~255
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configShockThresholds(_ threshold: Int,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        if threshold < 10 || threshold > 255 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let thresholdString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let commandString = "ed01061101" + thresholdString
        configData(withTaskID: .configShockThresholds,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Shock detection report interval. Unit:1min
    /// - Parameters:
    ///   - interval: 3~255
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configShockDetectionReportInterval(_ interval: Int,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        if interval < 3 || interval > 255 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let intervalString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01061201" + intervalString
        configData(withTaskID: .configShockDetectionReportInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Shock timeout. Unit:1min
    /// - Parameters:
    ///   - interval: 1~20
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configShockTimeout(_ interval: Int,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 20 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let intervalString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01061301" + intervalString
        configData(withTaskID: .configShockTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Ambient Light Monitor notify status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - alarmSwicth: alarmSwicth
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configLightMonitorNotifyStatus(_ isOn: Bool,
                                                  alarmSwicth: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let resultValue = "000000" + (alarmSwicth ? "1" : "0") + (isOn ? "1" : "0")
        let cmdValue = MKSwiftBleSDKAdopter.getHexByBinary(resultValue)
        let commandString = "ed01064001" + cmdValue
        configData(withTaskID: .configLightMonitorNotifyStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Ambient Light Data Sample Rate Interval.
    /// - Parameters:
    ///   - interval: 1~3600, Unit:1s
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configLightDataSampleRateInterval(_ interval: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 3600 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01064102" + valueString
        configData(withTaskID: .configLightDataSampleRateInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Ambient Light Threshold.
    /// - Parameters:
    ///   - threshold: 10~200
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configLightThreshold(_ threshold: Int,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        if threshold < 10 || threshold > 200 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let commandString = "ed01064201" + valueString
        configData(withTaskID: .configLightThreshold,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Ambient Temperature Monitor notify status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - alarmSwicth: alarmSwicth
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configTemperatureMonitorNotifyStatus(_ isOn: Bool,
                                                        alarmSwicth: Bool,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        let resultValue = "000000" + (alarmSwicth ? "1" : "0") + (isOn ? "1" : "0")
        let cmdValue = MKSwiftBleSDKAdopter.getHexByBinary(resultValue)
        let commandString = "ed01065001" + cmdValue
        configData(withTaskID: .configTemperatureMonitorNotifyStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Ambient Temperature Data Sample Rate Interval.
    /// - Parameters:
    ///   - interval: 1~3600, Unit:1s
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configTemperatureDataSampleRateInterval(_ interval: Int,
                                                           sucBlock: @escaping () -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 3600 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01065102" + valueString
        configData(withTaskID: .configTemperatureDataSampleRateInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Ambient Temperature Threshold.
    /// - Parameters:
    ///   - max: -20~60
    ///   - min: -20~60
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configTemperatureThreshold(max: Int,
                                              min: Int,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        if max < -20 || max > 60 || min < -20 || min > 60 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let maxValue = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(max)
        let minValue = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(min)
        let commandString = "ed01065202" + minValue + maxValue
        configData(withTaskID: .configTemperatureThreshold,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Alarm Type.
    /// - Parameters:
    ///   - type: type
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configAlarmType(_ type: MKCTSwiftAlarmType,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        let typeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let commandString = "ed01066001" + typeString
        configData(withTaskID: .configAlarmType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Alarm exit time. Unit:1min
    /// - Parameters:
    ///   - time: 5~15
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configExitAlarmTypeTime(_ time: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        if time < 5 || time > 15 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(time), byteLen: 1)
        let commandString = "ed01066101" + valueString
        configData(withTaskID: .configExitAlarmTypeTime,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Alert Alarm Trigger Mode.
    /// - Parameters:
    ///   - mode: mode
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configAlertAlarmTriggerMode(_ mode: MKCTSwiftAlertAlarmTriggerMode,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(mode.rawValue), byteLen: 1)
        let commandString = "ed01066201" + valueString
        configData(withTaskID: .configAlertAlarmTriggerMode,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Alert Alarm Positioning Strategy.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configAlertAlarmPositioningStrategy(_ strategy: MKCTSwiftPositioningStrategy,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKCTSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed01066301" + strategyString
        configData(withTaskID: .configAlertAlarmPositioningStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Alert Alarm Notify Event With Start.
    /// - Parameters:
    ///   - start: start
    ///   - end: end
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configAlertAlarmNotifyEvent(start: Bool,
                                               end: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let resultValue = "000000" + (end ? "1" : "0") + (start ? "1" : "0")
        let cmdValue = MKSwiftBleSDKAdopter.getHexByBinary(resultValue)
        let commandString = "ed01066401" + cmdValue
        configData(withTaskID: .configAlertAlarmNotifyEvent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// SOS Alarm Trigger Mode.
    /// - Parameters:
    ///   - mode: mode
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configSosAlarmTriggerMode(_ mode: MKCTSwiftAlertAlarmTriggerMode,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(mode.rawValue), byteLen: 1)
        let commandString = "ed01066501" + valueString
        configData(withTaskID: .configSosAlarmTriggerMode,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// SOS Alarm Positioning Strategy.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configSosAlarmPositioningStrategy(_ strategy: MKCTSwiftPositioningStrategy,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKCTSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed01066601" + strategyString
        configData(withTaskID: .configSosAlarmPositioningStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// SOS Alarm Report Interval.
    /// - Parameters:
    ///   - interval: 10~600
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configSosAlarmReportInterval(_ interval: Int,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 600 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01066702" + valueString
        configData(withTaskID: .configSosAlarmReportInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// SOS Alarm Notify Event With Start.
    /// - Parameters:
    ///   - start: start
    ///   - end: end
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configSosAlarmNotifyEvent(start: Bool,
                                             end: Bool,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        let resultValue = "000000" + (end ? "1" : "0") + (start ? "1" : "0")
        let cmdValue = MKSwiftBleSDKAdopter.getHexByBinary(resultValue)
        let commandString = "ed01066801" + cmdValue
        configData(withTaskID: .configSosAlarmNotifyEvent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Man Down Detection Status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - notifyEventOnManDownStart: notifyEventOnManDownStart
    ///   - notifyEventOnManDownEnd: notifyEventOnManDownEnd
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configManDownDetectionStatus(_ isOn: Bool,
                                                notifyEventOnManDownStart: Bool,
                                                notifyEventOnManDownEnd: Bool,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        let binary = "00000" + (notifyEventOnManDownEnd ? "1" : "0")
            + (notifyEventOnManDownStart ? "1" : "0") + (isOn ? "1" : "0")
        let commandString = "ed01067001" + MKSwiftBleSDKAdopter.getHexByBinary(binary)
        configData(withTaskID: .configManDownDetectionStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Man Down Detection Timeout. Unit:1s
    /// - Parameters:
    ///   - timeout: 1~120
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configManDownDetectionTimeout(_ timeout: Int,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if timeout < 1 || timeout > 120 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let timeoutString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 1)
        let commandString = "ed01067101" + timeoutString
        configData(withTaskID: .configManDownDetectionTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Man Down Positioning Strategy.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configManDownPositioningStrategy(_ strategy: MKCTSwiftPositioningStrategy,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKCTSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed01067201" + strategyString
        configData(withTaskID: .configManDownPositioningStrategyy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Man Down Detection Report Interval. Unit:1s
    /// - Parameters:
    ///   - interval: 10~600
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configManDownDetectionReportInterval(_ interval: Int,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 600 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let intervalString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01067302" + intervalString
        configData(withTaskID: .configManDownDetectionReportInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// GPS limit upload status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configGpsLimitUploadStatus(_ isOn: Bool,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0108010101" : "ed0108010100")
        configData(withTaskID: .configGpsLimitUploadStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Outdoor BLE report interval. Unit:1min
    /// - Parameters:
    ///   - interval: 1~100
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configOutdoorBLEReportInterval(_ interval: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 100 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01080801" + value
        configData(withTaskID: .configOutdoorBLEReportInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Outdoor GPS report interval. Unit:1min
    /// - Parameters:
    ///   - interval: 1~14400
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configOutdoorGPSReportInterval(_ interval: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 14400 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01080902" + value
        configData(withTaskID: .configOutdoorGPSReportInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Bluetooth fix mechanism.
    /// - Parameters:
    ///   - priority: priority
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configBluetoothFixMechanism(_ priority: MKCTSwiftBluetoothFixMechanism,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let type = MKCTSwiftSDKDataAdopter.fetchBluetoothFixMechanismString(priority)
        let commandString = "ed01082001" + type
        configData(withTaskID: .configBluetoothFixMechanism,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// BLE positioning timeout. Unit:1s
    /// - Parameters:
    ///   - timeout: 1~10
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configBlePositioningTimeout(_ timeout: Int,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if timeout < 1 || timeout > 10 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 1)
        let commandString = "ed01082101" + value
        configData(withTaskID: .configBlePositioningTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// BLE positioning number of mac.
    /// - Parameters:
    ///   - number: 1~15
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configBlePositioningNumberOfMac(_ number: Int,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        if number < 1 || number > 15 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        let commandString = "ed01082201" + value
        configData(withTaskID: .configBlePositioningNumberOfMac,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Beacon voltage report in BLE fix status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configBeaconVoltageReportInBleFixStatus(_ isOn: Bool,
                                                           sucBlock: @escaping () -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0108230101" : "ed0108230100")
        configData(withTaskID: .configBeaconVoltageReportInBleFixStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// GPS fix positioning timeout. Unit:1s
    /// - Parameters:
    ///   - timeout: 30~600
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configGPSFixPositioningTimeout(_ timeout: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if timeout < 30 || timeout > 600 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 2)
        let commandString = "ed01083002" + value
        configData(withTaskID: .configGPSFixPositioningTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// GPS fix PDOP. Unit:0.1
    /// - Parameters:
    ///   - pdop: 25~100
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_configGPSFixPDOP(_ pdop: Int,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        if pdop < 25 || pdop > 100 {
            failedBlock(MKCTSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(pdop), byteLen: 1)
        let commandString = "ed01083101" + value
        configData(withTaskID: .configGPSFixPDOP,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }
}

// MARK: - Private method

extension MKCTSwiftInterface {

    /// 发送配置命令，`ed` 开头的自定义协议
    private static func configData(withTaskID taskID: MKCTSwiftTaskOperationID,
                                   data: String,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        MKCTSwiftCentralManager.shared.addTaskWithTaskID(taskID,
                                                         characteristic: MKCTSwiftCentralManager.shared.peripheral()?.mk_ct_custom,
                                                         commandData: data,
                                                         successBlock: { _ in
                                                             sucBlock()
                                                         },
                                                         failureBlock: failedBlock)
    }
}
