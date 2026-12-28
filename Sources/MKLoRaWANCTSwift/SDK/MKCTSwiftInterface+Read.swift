//
//  MKCTSwiftInterface+Read.swift
//  MKLoRaWANCTSwiftSDK
//
//  Created by aa on 2026/12/23.
//

import Foundation
@preconcurrency import CoreBluetooth

// MARK: - 读接口（对应 OC `MKCTInterface.h` 中的全部 `+ ct_readXxxWithSucBlock:failedBlock:`）

public extension MKCTSwiftInterface {

    /// Read product model
    /// ```
    /// @{
    ///    @"modeID":@"LW006"
    /// }
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readDeviceModel(sucBlock: @escaping (Any) -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        MKCTSwiftCentralManager.shared.addReadTaskWithTaskID(.readDeviceModel,
                                                             characteristic: MKCTSwiftCentralManager.shared.peripheral()?.mk_ct_deviceModel,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    /// Read firmware
    /// ```
    /// @{
    ///    @"firmware":@"1.0.0"
    /// }
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFirmware(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        MKCTSwiftCentralManager.shared.addReadTaskWithTaskID(.readFirmware,
                                                             characteristic: MKCTSwiftCentralManager.shared.peripheral()?.mk_ct_firmware,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    /// Read hardware
    /// ```
    /// @{
    ///    @"hardware":@"1.0.0"
    /// }
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readHardware(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        MKCTSwiftCentralManager.shared.addReadTaskWithTaskID(.readHardware,
                                                             characteristic: MKCTSwiftCentralManager.shared.peripheral()?.mk_ct_hardware,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    /// Read software
    /// ```
    /// @{
    ///    @"software":@"1.0.0"
    /// }
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readSoftware(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        MKCTSwiftCentralManager.shared.addReadTaskWithTaskID(.readSoftware,
                                                             characteristic: MKCTSwiftCentralManager.shared.peripheral()?.mk_ct_software,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    /// Read manufacturer
    /// ```
    /// @{
    ///    @"manufacturer":@"MOKO"
    /// }
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readManufacturer(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        MKCTSwiftCentralManager.shared.addReadTaskWithTaskID(.readManufacturer,
                                                             characteristic: MKCTSwiftCentralManager.shared.peripheral()?.mk_ct_manufacturer,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    /// Read the mac address of the device.
    /// ```
    /// @{
    /// @"macAddress":@"AA:BB:CC:DD:EE:FF"
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readMacAddress(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMacAddress,
                 cmdFlag: "0015",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the time zone of the device.
    /// ```
    /// @{
    /// @"timeZone":@(-23)       //UTC-11:30
    /// }
    /// //-24~28((The time zone is in units of 30 minutes, UTC-12:00~UTC+14:00))
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readTimeZone(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimeZone,
                 cmdFlag: "0021",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Heartbeat Interval.
    /// ```
    /// @{
    /// @"interval":@"720"     //Unit:Min.
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readHeartbeatInterval(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readHeartbeatInterval,
                 cmdFlag: "0022",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Indicator Settings.
    /// ```
    /// @{
    /// @"charging":@(YES),
    /// @"fullCharge":@(YES),
    /// @"lowPower":@(YES),
    /// @"networkCheck":@(YES),
    /// @"inFix":@(YES),
    /// @"fixSuccessful":@(YES),
    /// @"failToFix":@(YES),
    /// @"broadcast":@(YES),
    /// @"deviceState":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readIndicatorSettings(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readIndicatorSettings,
                 cmdFlag: "0023",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Hall Power Off Status.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readHallPowerOffStatus(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readHallPowerOffStatus,
                 cmdFlag: "0025",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Shutdown Payload Status.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readShutdownPayloadStatus(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readShutdownPayloadStatus,
                 cmdFlag: "0026",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Buzzer sound selection.
    /// ```
    /// @{
    /// @"buzzer":@"0",     //"0":No  "1":Alarm  "2":Normal
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readBuzzerSoundType(sucBlock: @escaping (Any) -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBuzzerSoundType,
                 cmdFlag: "0027",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read three-axis sensor wake-up conditions.
    /// ```
    /// @{
    /// @"threshold":threshold,        //x 16mg
    /// @"duration":duration,          //x 10ms
    /// };
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readThreeAxisWakeupConditions(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readThreeAxisWakeupConditions,
                 cmdFlag: "0028",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read three-axis data motion detection judgment parameters.
    /// ```
    /// @{
    /// @"threshold":threshold,        //x 2mg
    /// @"duration":duration,          //x 5ms
    /// };
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readThreeAxisMotionParameters(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readThreeAxisMotionParameters,
                 cmdFlag: "0029",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read battery voltage.
    /// ```
    /// @{
    /// @"voltage":@"3000",        //Unit:mV
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readBatteryVoltage(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBatteryVoltage,
                 cmdFlag: "0040",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the PCBA Status of the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readPCBAStatus(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPCBAStatus,
                 cmdFlag: "0041",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the Selftest Status of the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readSelftestStatus(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readSelftestStatus,
                 cmdFlag: "0042",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Temperature.If the temperature monitoring function is turned off, the value is 0x80.
    /// ```
    /// @{
    /// @"temperature":@"10", //Unit: ℃
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readTemperature(sucBlock: @escaping (Any) -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTemperature,
                 cmdFlag: "0043",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// illumination intensity.If the light monitoring function is turned off, the value is 0xFFFF.
    /// ```
    /// @{
    /// @"intensity":@"10", //Unit: Lux
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLightIlluminationIntensity(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLightIlluminationIntensity,
                 cmdFlag: "0044",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// All Cycles Battery Information.
    /// ```
    /// @{
    /// @"workTimes":@"65535",         //Device working times.(Unit:s)
    /// @"advCount":@"65535",          //The number of Bluetooth broadcasts by the device.
    /// @"axisWakeupTimes":@"11111",       //Three-axis sensor wake-up times.(Unit:s)
    /// @"blePostionTimes":@"11111",       //Bluetooth positioning times.(Unit:s)
    /// @"gpsPostionTimes":@"11111",       //GPS positioning times.(Unit:s)
    /// @"loraPowerConsumption":@"50000",      //Power consumption of LoRaWAN sending and receiving data.(Unit:mAS)
    /// @"loraSendCount":@"10000",     //Number of LoRaWAN transmissions.
    /// @"batteryPower":@"33500"       //Total battery power consumption.(Unit:0.001mAH)
    /// @"staticPositionCount":@"100", //Number of static positioning reports of the device in motion mode
    /// @"movePositionCount":@"100",   //Number of movement positioning reports of the device in motion mode
    /// };
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readAllCycleBatteryInformation(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAllCycleBatteryInformation,
                 cmdFlag: "0103",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// When the power of the device is lower than how much, it is judged as a low power state.
    /// ```
    /// @{
    /// @"prompt":@"0",         //@"0":10%   @"1":20%   @"2":30%    @"3":40%    @"4":50%    @"5":60%
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLowPowerPrompt(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerPrompt,
                 cmdFlag: "0104",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Whether to trigger a heartbeat when the device is low on battery.
    /// ```
    /// @{
    /// @"isOn":@(YES),
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLowPowerPayloadStatus(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerPayloadStatus,
                 cmdFlag: "0106",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Low power information packet reporting interval in low power state.
    /// ```
    /// @{
    /// @"interval":@"30",  //Unit:x30mins
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLowPowerPayloadInterval(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerPayloadInterval,
                 cmdFlag: "0107",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Automatically power on after charging.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readAutoPowerOnAfterCharging(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAutoPowerOnAfterCharging,
                 cmdFlag: "0108",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Is a password required when the device is connected.
    /// ```
    /// @{
    /// @"need":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readConnectationNeedPassword(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readConnectationNeedPassword,
                 cmdFlag: "0200",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// When the connected device requires a password, read the current connection password.
    /// ```
    /// @{
    /// @"password":@"xxxxxxxxx"
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readPassword(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPassword,
                 cmdFlag: "0201",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the broadcast timeout time in Bluetooth configuration mode.
    /// ```
    /// @{
    /// @"timeout":@"10"
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readBroadcastTimeout(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBroadcastTimeout,
                 cmdFlag: "0202",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Beacon status.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readBeaconStatus(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBeaconStatus,
                 cmdFlag: "0203",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the adv interval of the device.
    /// ```
    /// @{
    /// @"interval":@"10", //Unit:100ms
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readAdvInterval(sucBlock: @escaping (Any) -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAdvInterval,
                 cmdFlag: "0204",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the txPower of device.
    /// ```
    /// @{
    /// @"txPower":@"0dBm"
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readTxPower(sucBlock: @escaping (Any) -> Void,
                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTxPower,
                 cmdFlag: "0205",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the broadcast name of the device.
    /// ```
    /// @{
    /// @"deviceName":@"MOKO"
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readDeviceName(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readDeviceName,
                 cmdFlag: "0206",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the working mode of the device.
    /// ```
    /// @{
    /// @"mode":@"2"
    /// }
    /// 0：Standby mode
    /// 1：Timing mode
    /// 2：Periodic mode
    /// 3：Motion Mode
    /// 4:Time-Segmented Mode
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readWorkMode(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readWorkMode,
                 cmdFlag: "0300",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Standby Mode positioning strategy.
    /// ```
    /// @{
    /// @"strategy":@(1)
    /// }
    /// 0:BLE
    /// 1:GPS
    /// 2:BLE+GPS
    /// 3:BLE*GPS
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readStandbyModePositioningStrategy(sucBlock: @escaping (Any) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readStandbyModePositioningStrategy,
                 cmdFlag: "0310",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Periodic Mode positioning strategy.
    /// ```
    /// @{
    /// @"strategy":@(1)
    /// }
    /// 0:BLE
    /// 1:GPS
    /// 2:BLE+GPS
    /// 3:BLE*GPS
    /// 4:BLE&GPS
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readPeriodicModePositioningStrategy(sucBlock: @escaping (Any) -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPeriodicModePositioningStrategy,
                 cmdFlag: "0320",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Periodic Mode reporting interval.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readPeriodicModeReportInterval(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPeriodicModeReportInterval,
                 cmdFlag: "0321",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Timing Mode positioning strategy.
    /// ```
    /// @{
    /// @"strategy":@(1)
    /// }
    /// 0:BLE
    /// 1:GPS
    /// 2:BLE+GPS
    /// 3:BLE*GPS
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readTimingModePositioningStrategy(sucBlock: @escaping (Any) -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimingModePositioningStrategy,
                 cmdFlag: "0330",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Timing Mode Reporting Time Point.
    /// ```
    /// @[@{
    /// @"hour":@(0),
    /// @"minuteGear":@(0)
    /// },
    /// @{
    /// @"hour":@(0),
    /// @"minuteGear":@(1)
    /// }]
    /// hour:0~23,
    /// minuteGear: 0-59
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readTimingModeReportingTimePoint(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimingModeReportingTimePoint,
                 cmdFlag: "0331",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Notify Event On Start.
    /// ```
    /// @{
    /// @"isOn":@(YES),
    /// };
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readMotionModeEventsNotifyEventOnStart(sucBlock: @escaping (Any) -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEventsNotifyEventOnStart,
                 cmdFlag: "0340",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Fix On Start.
    /// ```
    /// @{
    /// @"isOn":@(YES),
    /// };
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readMotionModeEventsFixOnStart(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEventsFixOnStart,
                 cmdFlag: "0341",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Pos-Strategy On Start.
    /// ```
    /// @{
    /// @"strategy":@(1)
    /// }
    /// 0:BLE
    /// 1:GPS
    /// 2:BLE+GPS
    /// 3:BLE*GPS
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readMotionModePosStrategyOnStart(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModePosStrategyOnStart,
                 cmdFlag: "0342",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Number Of Fix On Start.
    /// ```
    /// @{
    /// @"number":@"1"
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readMotionModeNumberOfFixOnStart(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeNumberOfFixOnStart,
                 cmdFlag: "0343",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Notify Event In Trip.
    /// ```
    /// @{
    /// @"isOn":@(YES),
    /// };
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readMotionModeEventsNotifyEventInTrip(sucBlock: @escaping (Any) -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEventsNotifyEventInTrip,
                 cmdFlag: "0350",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Fix In Trip.
    /// ```
    /// @{
    /// @"isOn":@(YES),
    /// };
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readMotionModeEventsFixInTrip(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEventsFixInTrip,
                 cmdFlag: "0351",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Pos-Strategy In Trip.
    /// ```
    /// @{
    /// @"strategy":@(1)
    /// }
    /// 0:BLE
    /// 1:GPS
    /// 2:BLE+GPS
    /// 3:BLE*GPS
    /// 4:BLE&GPS
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readMotionModePosStrategyInTrip(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModePosStrategyInTrip,
                 cmdFlag: "0352",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Report Interval In Trip.
    /// ```
    /// @{
    /// @"interval":@"5"
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readMotionModeReportIntervalInTrip(sucBlock: @escaping (Any) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeReportIntervalInTrip,
                 cmdFlag: "0353",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Notify Event On End.
    /// ```
    /// @{
    /// @"isOn":@(YES),
    /// };
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readMotionModeEventsNotifyEventOnEnd(sucBlock: @escaping (Any) -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEventsNotifyEventOnEnd,
                 cmdFlag: "0360",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Fix On End.
    /// ```
    /// @{
    /// @"isOn":@(YES),
    /// };
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readMotionModeEventsFixOnEnd(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEventsFixOnEnd,
                 cmdFlag: "0361",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Pos-Strategy On End.
    /// ```
    /// @{
    /// @"strategy":@(1)
    /// }
    /// 0:BLE
    /// 1:GPS
    /// 2:BLE+GPS
    /// 3:BLE*GPS
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readMotionModePosStrategyOnEnd(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModePosStrategyOnEnd,
                 cmdFlag: "0362",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Report Interval On End.
    /// ```
    /// @{
    /// @"interval":@"120"
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readMotionModeReportIntervalOnEnd(sucBlock: @escaping (Any) -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeReportIntervalOnEnd,
                 cmdFlag: "0363",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Number Of Fix On End.
    /// ```
    /// @{
    /// @"number":@"1"
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readMotionModeNumberOfFixOnEnd(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeNumberOfFixOnEnd,
                 cmdFlag: "0364",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Trip End Timeout.(Unit:10s)
    /// ```
    /// @{
    /// @"time":@"5"
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readMotionModeTripEndTimeout(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeTripEndTimeout,
                 cmdFlag: "0365",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Fix On Stationary State.
    /// ```
    /// @{
    /// @"isOn":@(YES),
    /// };
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readMotionModeEventsFixOnStationaryState(sucBlock: @escaping (Any) -> Void,
                                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEventsFixOnStationaryState,
                 cmdFlag: "0370",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Pos-Strategy On Stationary.
    /// ```
    /// @{
    /// @"strategy":@(1)
    /// }
    /// 0:BLE
    /// 1:GPS
    /// 2:BLE+GPS
    /// 3:BLE*GPS
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readPosStrategyOnStationary(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPosStrategyOnStationary,
                 cmdFlag: "0371",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Report Interval On Stationary.
    /// ```
    /// @{
    /// @"interval":@"120"
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readReportIntervalOnStationary(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readReportIntervalOnStationary,
                 cmdFlag: "0372",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Time-Segmented Mode Positioning Strategy.
    /// ```
    /// @{
    /// @"strategy":@(1)
    /// }
    /// 0:BLE
    /// 1:GPS
    /// 2:BLE+GPS
    /// 3:BLE*GPS
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readTimeSegmentedModeStrategy(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimeSegmentedModeStrategy,
                 cmdFlag: "0380",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Time-Segmented Mode Time Period Setting.
    /// ```
    /// @{
    /// @"startHour":@(0),
    /// @"startMinuteGear":@(0),
    /// @"endHour":@(1),
    /// @"endMinuteGear":@(1),
    /// @"reportInterval":@"50",   //Report Interval. Unit:s
    /// }
    /// startHour:0~23,
    /// startMinuteGear:0-59,
    /// endHour:0~23,
    /// endMinuteGear:0-59,
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readTimeSegmentedModeTimePeriodSetting(sucBlock: @escaping (Any) -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimeSegmentedModeTimePeriodSetting,
                 cmdFlag: "0381",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// The device will uplink valid ADV data with RSSI no less than xx dBm.
    /// ```
    /// @{
    /// @"rssi":@"-127"
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readRssiFilterValue(sucBlock: @escaping (Any) -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readRssiFilterValue,
                 cmdFlag: "0401",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Broadcast content filtering logic.
    /// ```
    /// @{
    /// @"relationship":@"4"
    /// }
    /// @"0":Null
    /// @"1":MAC
    /// @"2":ADV Name
    /// @"3":Raw Data
    /// @"4":ADV Name & Raw Data
    /// @"5":MAC & ADV Name & Raw Data
    /// @"6":ADV Name | Raw Data
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterRelationship(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterRelationship,
                 cmdFlag: "0402",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read switch status of filtered device types.
    /// ```
    /// @{
    /// @"other":@(YES),
    /// @"iBeacon":@(YES),
    /// @"uid":@(YES),
    /// @"url":@(YES),
    /// @"tlm":@(YES),
    /// @"bxp_acc":@(YES),
    /// @"bxp_th":@(YES),
    /// @"bxp_ts":@(YES),
    /// @"bxp_deviceInfo":@(YES),
    /// @"bxp_button":@(YES),
    /// @"bxp_pir":@(YES),
    /// @"bxp_tof":@(YES),
    /// @"bxp_beacon":@(YES),
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterTypeStatus(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterTypeStatus,
                 cmdFlag: "0403",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// A switch to accurately filter Mac addresses.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByMacPreciseMatch(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByMacPreciseMatch,
                 cmdFlag: "0410",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch for reverse filtering of MAC addresses.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByMacReverseFilter(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByMacReverseFilter,
                 cmdFlag: "0411",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Filtered list of mac addresses.
    /// ```
    /// @{
    /// @"macList":@[
    /// @"aabb",
    /// @"aabbccdd",
    /// @"ddeeff"
    /// ],
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterMACAddressList(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterMACAddressList,
                 cmdFlag: "0412",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// A switch to accurately filter Adv Name.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByAdvNamePreciseMatch(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByAdvNamePreciseMatch,
                 cmdFlag: "0418",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch for reverse filtering of Adv Name.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByAdvNameReverseFilter(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByAdvNameReverseFilter,
                 cmdFlag: "0419",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the filter Adv Name list.
    /// ```
    /// @{
    /// @"nameList":@[@"MOKO"]
    /// }
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterAdvNameList(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let commandString = "ee00041a00"
        MKCTSwiftCentralManager.shared.addTaskWithTaskID(.readFilterAdvNameList,
                                                         characteristic: MKCTSwiftCentralManager.shared.peripheral()?.mk_ct_custom,
                                                         commandData: commandString,
                                                         successBlock: { returnData in
            let advList = MKCTSwiftSDKDataAdopter.parseFilterAdvNameList(returnData["result"] as? [Data] ?? [])
            let resultDic: [String: Any] = [
                "msg": "success",
                "code": "1",
                "result": [
                    "nameList": advList,
                ],
            ]
            MKCTSwiftCentralManager.shared.dispatchMainSafe {
                sucBlock(resultDic)
            }
        }, failureBlock: failedBlock)
    }

    /// Switch status of filter by iBeacon.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByBeaconStatus(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBeaconStatus,
                 cmdFlag: "0420",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Major filter range of iBeacon.
    /// ```
    /// @{
    /// @"isOn":@(YES),
    /// @"minValue":@"00",         //isOn=YES
    /// @"maxValue":@"11",         //isOn=YES
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByBeaconMajorRange(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBeaconMajorRange,
                 cmdFlag: "0421",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Minor filter range of iBeacon.
    /// ```
    /// @{
    /// @"isOn":@(YES),
    /// @"minValue":@"00",         //isOn=YES
    /// @"maxValue":@"11",         //isOn=YES
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByBeaconMinorRange(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBeaconMinorRange,
                 cmdFlag: "0422",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// UUID status of filter by iBeacon.
    /// ```
    /// @{
    /// @"uuid":@"xx"
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByBeaconUUID(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBeaconUUID,
                 cmdFlag: "0423",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by UID.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByUIDStatus(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByUIDStatus,
                 cmdFlag: "0428",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Namespace ID of filter by UID.
    /// ```
    /// @{
    /// @"namespaceID":@"aabb"
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByUIDNamespaceID(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByUIDNamespaceID,
                 cmdFlag: "0429",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Instance ID of filter by UID.
    /// ```
    /// @{
    /// @"instanceID":@"aabb"
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByUIDInstanceID(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByUIDInstanceID,
                 cmdFlag: "042a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by URL.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByURLStatus(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByURLStatus,
                 cmdFlag: "0430",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content of filter by URL.
    /// ```
    /// @{
    /// @"url":@"moko.com"
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByURLContent(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByURLContent,
                 cmdFlag: "0431",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by TLM.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByTLMStatus(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByTLMStatus,
                 cmdFlag: "0438",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// TLM Version of filter by TLM.
    /// ```
    /// @{
    /// @"version":@"0",           //@"0":Null(Do not filter data)   @"1":Unencrypted TLM data. @"2":Encrypted TLM data.
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByTLMVersion(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByTLMVersion,
                 cmdFlag: "0439",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by BXP-iBeacon.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByBXPBeaconStatus(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBXPBeaconStatus,
                 cmdFlag: "0440",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Major filter range of BXP-iBeacon.
    /// ```
    /// @{
    /// @"isOn":@(YES),
    /// @"minValue":@"00",         //isOn=YES
    /// @"maxValue":@"11",         //isOn=YES
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByBXPBeaconMajorRange(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBXPBeaconMajorRange,
                 cmdFlag: "0441",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Minor filter range of BXP-iBeacon.
    /// ```
    /// @{
    /// @"isOn":@(YES),
    /// @"minValue":@"00",         //isOn=YES
    /// @"maxValue":@"11",         //isOn=YES
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByBXPBeaconMinorRange(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBXPBeaconMinorRange,
                 cmdFlag: "0442",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// UUID status of filter by BXP-iBeacon.
    /// ```
    /// @{
    /// @"uuid":@"xx"
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByBXPBeaconUUID(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBXPBeaconUUID,
                 cmdFlag: "0443",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the filter status of the BeaconX Pro-ACC device.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readBXPAccFilterStatus(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPAccFilterStatus,
                 cmdFlag: "0450",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the filter status of the BeaconX Pro-T&H device.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readBXPTHFilterStatus(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPTHFilterStatus,
                 cmdFlag: "0458",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the filter status of the BXP Device Info.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByBXPDeviceInfoStatus(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPDeviceInfoFilterStatus,
                 cmdFlag: "0460",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the filter status of the BXP Button Info.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readBXPButtonFilterStatus(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPButtonFilterStatus,
                 cmdFlag: "0468",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the Alarm Filter status of the BXP Button Info.
    /// ```
    /// @{
    /// @"singlePresse":@(YES),
    /// @"doublePresse":@(YES),
    /// @"longPresse":@(YES),
    /// @"abnormal":@(YES),
    /// };
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readBXPButtonAlarmFilterStatus(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPButtonAlarmFilterStatus,
                 cmdFlag: "0469",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by BXP-T&S.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByBXPTagIDStatus(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBXPTagIDStatus,
                 cmdFlag: "0470",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Precise Match Tag ID.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readPreciseMatchTagIDStatus(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPreciseMatchTagIDStatus,
                 cmdFlag: "0471",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Reverse Filter Tag ID.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readReverseFilterTagIDStatus(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readReverseFilterTagIDStatus,
                 cmdFlag: "0472",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Filtered list of BXP-T&S TagID addresses.
    /// ```
    /// @{
    /// @"tagIDList":@[
    /// @"aabb",
    /// @"aabbccdd",
    /// @"ddeeff"
    /// ],
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterBXPTagIDList(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterBXPTagIDList,
                 cmdFlag: "0473",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// BXP-TOF equipment filter switch.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterBXPTofStatus(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterBXPTofStatus,
                 cmdFlag: "0478",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// BXP-TOF equipment filter MFG code.
    /// ```
    /// @{
    /// @"codeList":@[@"AABB",@"CCDD"]
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterBXPTofMfgCodeList(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterBXPTofMfgCodeList,
                 cmdFlag: "0479",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by MK-PIR.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByPirStatus(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByPirStatus,
                 cmdFlag: "0480",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Detection Status of filter by MK-PIR.
    /// ```
    /// @{
    /// @"status":@"0",            //0: No motion detected  1:Motion detected   2:All
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByPirDetectionStatus(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByPirDetectionStatus,
                 cmdFlag: "0481",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Sensor Sensitivity of filter by MK-PIR.
    /// ```
    /// @{
    /// @"sensitivity":@"0",            //0:Low 1:Medium 2:High 3:All
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByPirSensorSensitivity(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByPirSensorSensitivity,
                 cmdFlag: "0482",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Door status of filter by MK-PIR.
    /// ```
    /// @{
    /// @"status":@"0",            //0:Close  1:Open  2:All
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByPirDoorStatus(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByPirDoorStatus,
                 cmdFlag: "0483",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Delay response status of filter by MK-PIR.
    /// ```
    /// @{
    /// @"status":@"0",            //0:Low delay     1:Medium delay      2:High delay   3:All
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByPirDelayResponseStatus(sucBlock: @escaping (Any) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByPirDelayResponseStatus,
                 cmdFlag: "0484",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Major filter range of MK-PIR.
    /// ```
    /// @{
    /// @"minValue":@"00",
    /// @"maxValue":@"11",
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByPirMajorRange(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByPirMajorRange,
                 cmdFlag: "0485",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Minor filter range of MK-PIR.
    /// ```
    /// @{
    /// @"minValue":@"00",
    /// @"maxValue":@"11",
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByPirMinorRange(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByPirMinorRange,
                 cmdFlag: "0486",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by Other.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByOtherStatus(sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByOtherStatus,
                 cmdFlag: "04f8",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Add logical relationships for up to three sets of filter conditions.
    /// ```
    /// @{
    /// @"relationship":@"0",
    /// }
    /// 0:A
    /// 1:A & B
    /// 2:A | B
    /// 3:A & B & C
    /// 4:(A & B) | C
    /// 5:A | B | C
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByOtherRelationship(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByOtherRelationship,
                 cmdFlag: "04f9",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Current filter.
    /// ```
    /// @{
    /// @"conditionList":@[
    /// @{
    /// @"type":@"00",
    /// @"start":@"0"
    /// @"end":@"3",
    /// @"data":@"001122"
    /// },
    /// @{
    /// @"type":@"03",
    /// @"start":@"1"
    /// @"end":@"2",
    /// @"data":@"0011"
    /// }
    /// ]
    /// }
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readFilterByOtherConditions(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByOtherConditions,
                 cmdFlag: "04fa",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the current network status of LoRaWAN.
    /// ```
    /// 0:Connecting
    /// 1:OTAA network access or ABP mode.
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLorawanNetworkStatus(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanNetworkStatus,
                 cmdFlag: "0500",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the region information of LoRaWAN.
    /// ```
    /// 0:AS923
    /// 1:AU915
    /// 2:CN470
    /// 3:CN779
    /// 4:EU433
    /// 5:EU868
    /// 6:KR920
    /// 7:IN865
    /// 8:US915
    /// 9:RU864
    /// 10:AS923-1
    /// 11:AS923-2
    /// 12:AS923-3
    /// 13:AS923-4
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLorawanRegion(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanRegion,
                 cmdFlag: "0501",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read LoRaWAN network access type.
    /// ```
    /// 1:ABP
    /// 2:OTAA
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLorawanModem(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanModem,
                 cmdFlag: "0502",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the DEVEUI of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLorawanDEVEUI(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDEVEUI,
                 cmdFlag: "0503",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the APPEUI of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLorawanAPPEUI(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanAPPEUI,
                 cmdFlag: "0504",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the APPKEY of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLorawanAPPKEY(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanAPPKEY,
                 cmdFlag: "0505",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the DEVADDR of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLorawanDEVADDR(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDEVADDR,
                 cmdFlag: "0506",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the APPSKEY of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLorawanAPPSKEY(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanAPPSKEY,
                 cmdFlag: "0507",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the NWKSKEY of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLorawanNWKSKEY(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanNWKSKEY,
                 cmdFlag: "0508",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read The ADR ACK LIMIT Of Lorawan.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLorawanADRACKLimit(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanADRACKLimit,
                 cmdFlag: "050a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read The ADR ACK DELAY Of Lorawan.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLorawanADRACKDelay(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanADRACKDelay,
                 cmdFlag: "050b",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan CH.It is only used for US915,AU915,CN470.
    /// ```
    /// @{
    /// @"CHL":0
    /// @"CHH":2
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLorawanCH(sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanCH,
                 cmdFlag: "0520",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan DR.It is only used for CN470, CN779, EU433, EU868,KR920, IN865, RU864.
    /// ```
    /// @{
    /// @"DR":1
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLorawanDR(sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDR,
                 cmdFlag: "0521",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Uplink Strategy  Of Lorawan.
    /// ```
    /// @{
    /// @"isOn":@(isOn),
    /// @"transmissions":transmissions,
    /// @"DRL":DRL,            //DR For Payload Low.
    /// @"DRH":DRH,            //DR For Payload High.
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLorawanUplinkStrategy(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanUplinkStrategy,
                 cmdFlag: "0522",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan duty cycle status.It is only used for EU868,CN779, EU433 and RU864.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLorawanDutyCycleStatus(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDutyCycleStatus,
                 cmdFlag: "0523",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan devtime command synchronization interval.(Hour)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLorawanTimeSyncInterval(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDevTimeSyncInterval,
                 cmdFlag: "0540",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Network Check Interval Of Lorawan.(Hour)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLorawanNetworkCheckInterval(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanNetworkCheckInterval,
                 cmdFlag: "0541",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Device Information Payload Type.
    /// ```
    /// @{
    /// @"type":@"0",                   //@"0":Unconfirmed @"1":Confirmed
    /// @"retransmissionTimes":@"1",
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readDeviceInfoPayloadData(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readDeviceInfoPayloadData,
                 cmdFlag: "0550",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Heartbeat Payload Type.
    /// ```
    /// @{
    /// @"type":@"0",                   //@"0":Unconfirmed @"1":Confirmed
    /// @"retransmissionTimes":@"1",
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readHeartbeatPayloadData(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readHeartbeatPayloadData,
                 cmdFlag: "0551",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Low-Power Payload Type.
    /// ```
    /// @{
    /// @"type":@"0",                   //@"0":Unconfirmed @"1":Confirmed
    /// @"retransmissionTimes":@"1",
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLowPowerPayloadData(sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerPayloadData,
                 cmdFlag: "0552",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Event Payload Type.
    /// ```
    /// @{
    /// @"type":@"0",                   //@"0":Unconfirmed @"1":Confirmed
    /// @"retransmissionTimes":@"1",
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readEventPayloadData(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readEventPayloadData,
                 cmdFlag: "0554",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Positioning Payload Type.
    /// ```
    /// @{
    /// @"type":@"0",                   //@"0":Unconfirmed @"1":Confirmed
    /// @"retransmissionTimes":@"1",
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readPositioningPayloadData(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPositioningPayloadData,
                 cmdFlag: "0555",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Shock Payload Type.
    /// ```
    /// @{
    /// @"type":@"0",                   //@"0":Unconfirmed @"1":Confirmed
    /// @"retransmissionTimes":@"1",
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readShockPayloadData(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readShockPayloadData,
                 cmdFlag: "0557",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Man Down Detection Payload Type.
    /// ```
    /// @{
    /// @"type":@"0",                   //@"0":Unconfirmed @"1":Confirmed
    /// @"retransmissionTimes":@"1",
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readManDownDetectionPayloadData(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readManDownDetectionPayloadData,
                 cmdFlag: "0558",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// GPS Limit Payload Type.
    /// ```
    /// @{
    /// @"type":@"0",                   //@"0":Unconfirmed @"1":Confirmed
    /// @"retransmissionTimes":@"1",
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readGPSLimitPayloadData(sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGPSLimitPayloadData,
                 cmdFlag: "055b",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the Positioning Strategy Downlink  For Position.
    /// ```
    /// @{
    /// @"strategy":@(1)
    /// }
    /// 0:BLE
    /// 1:GPS
    /// 2:BLE+GPS
    /// 3:BLE*GPS
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readDownlinkPositioningStrategy(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readDownlinkPositioningStrategy,
                 cmdFlag: "0600",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the state of the Shock detection switch.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readShockDetectionStatus(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readShockDetectionStatus,
                 cmdFlag: "0610",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the Shock detection threshold.
    /// ```
    /// @{
    /// @"threshold":threshold,        //x 10mg
    /// };
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readShockThresholds(sucBlock: @escaping (Any) -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readShockThresholds,
                 cmdFlag: "0611",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the report interval of the Shock detection.(Unit:s)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readShockDetectionReportInterval(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readShockDetectionReportInterval,
                 cmdFlag: "0612",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Shock Timeout.(Unit:s)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readShockTimeout(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readShockTimeout,
                 cmdFlag: "0613",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Lighting Monitor Notify Status.
    /// ```
    /// @{
    /// @"isOn":@(YES), //Lighting Monitor Status
    /// @"alarmSwicth":@(YES),  //Alarm Swicth Status
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLightMonitorNotifyStatus(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLightMonitorNotifyStatus,
                 cmdFlag: "0640",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Lighting data simple rate interval.
    /// ```
    /// @{
    /// @"interval":@"60", //Unit: S
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLightDataSampleRateInterval(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLightDataSampleRateInterval,
                 cmdFlag: "0641",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Lighting Threshold.
    /// ```
    /// @{
    /// @"threshold":@"10", //Unit: Lux
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readLightThreshold(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLightThreshold,
                 cmdFlag: "0642",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Temperature Monitor Notify Status.
    /// ```
    /// @{
    /// @"isOn":@(YES), //Lighting Monitor Status
    /// @"alarmSwicth":@(YES),  //Alarm Swicth Status
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readTemperatureMonitorNotifyStatus(sucBlock: @escaping (Any) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTemperatureMonitorNotifyStatus,
                 cmdFlag: "0650",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Temperature data simple rate interval.
    /// ```
    /// @{
    /// @"interval":@"60", //Unit: S
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readTemperatureDataSampleRateInterval(sucBlock: @escaping (Any) -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTemperatureDataSampleRateInterval,
                 cmdFlag: "0651",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Temperature Threshold.
    /// ```
    /// @{
    /// @"max":@"10", //Unit: ℃
    /// @"min":@"-10", //Unit: ℃
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readTemperatureThreshold(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTemperatureThreshold,
                 cmdFlag: "0652",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Type of Alarm Function.
    /// ```
    /// @{
    /// @"type":@"0",       //@"0":NO,  @"1":Alert, @"2":SOS
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readAlarmType(sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAlarmType,
                 cmdFlag: "0660",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// The time required to press and hold the button to exit the alarm.
    /// ```
    /// @{
    /// @"time":@"15",      //Unit:s
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readExitAlarmTypeTime(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readExitAlarmTypeTime,
                 cmdFlag: "0661",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Trigger Mode Of Alert Alarm.
    /// ```
    /// @{
    /// @"mode":@"0",   //0:Single Click  1:Double Click  2:Long Press 1s 3:Long Press 2s 4:Long Press 3s
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readAlertAlarmTriggerMode(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAlertAlarmTriggerMode,
                 cmdFlag: "0662",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Positioning Strategy  For Alert Alarm.
    /// ```
    /// @{
    /// @"strategy":@(1)
    /// }
    /// 0:BLE
    /// 1:GPS
    /// 2:BLE+GPS
    /// 3:BLE*GPS
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readAlertAlarmPositioningStrategy(sucBlock: @escaping (Any) -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAlertAlarmPositioningStrategy,
                 cmdFlag: "0663",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Notify Event On Alert Start/End For Alert Alarm.
    /// ```
    /// @{
    /// @"start":@(YES),
    /// @"end":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readAlertAlarmNotifyStatus(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAlertAlarmNotifyStatus,
                 cmdFlag: "0664",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Trigger Mode Of SOS Alarm.
    /// ```
    /// @{
    /// @"mode":@"0",   //0:Double Click  1:Triple Click  2:Long Press 1s 3:Long Press 2s 4:Long Press 3s
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readSosAlarmTriggerMode(sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readSosAlarmTriggerMode,
                 cmdFlag: "0665",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Positioning Strategy  For SOS Alarm.
    /// ```
    /// @{
    /// @"strategy":@(1)
    /// }
    /// 0:BLE
    /// 1:GPS
    /// 2:BLE+GPS
    /// 3:BLE*GPS
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readSosAlarmPositioningStrategy(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readSosAlarmPositioningStrategy,
                 cmdFlag: "0666",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Report Interval For SOS Alarm.
    /// ```
    /// @{
    /// @"interval":@"10",      //Unit:s
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readSosAlarmReportInterval(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readSosAlarmReportInterval,
                 cmdFlag: "0667",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Notify Event On Alert Start/End For SOS Alarm.
    /// ```
    /// @{
    /// @"start":@(YES),
    /// @"end":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readSosAlarmNotifyStatus(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readSosAlarmNotifyStatus,
                 cmdFlag: "0668",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read  Man Down Detection.
    /// ```
    /// @{
    /// @"isOn":@(YES),    //Man Down Detection Status
    /// @"notifyEventOnManDownStart":@(YES),
    /// @"notifyEventOnManDownEnd":@(YES),
    /// };
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readManDownDetection(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readManDownDetection,
                 cmdFlag: "0670",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read ManDown Detection Timeout.(Unit:Minute)
    /// ```
    /// @{
    /// @"timeout":@"10",   //Unit:Minute
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readManDownDetectionTimeout(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readManDownDetectionTimeout,
                 cmdFlag: "0671",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the Positioning Strategy for ManDown Detection.
    /// ```
    /// @{
    /// @"strategy":@(1)
    /// }
    /// 0:BLE
    /// 1:GPS
    /// 2:BLE+GPS
    /// 3:BLE*GPS
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readManDownDetectionStrategy(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readManDownDetectionStrategy,
                 cmdFlag: "0672",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read ManDown Detection Report Interval.
    /// ```
    /// @{
    /// @"interval":@"10",   //Unit:s
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readManDownDetectionReportInterval(sucBlock: @escaping (Any) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readManDownDetectionReportInterval,
                 cmdFlag: "0673",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// GPS limit upload switch.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readGpsLimitUploadStatus(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGpsLimitUploadStatus,
                 cmdFlag: "0801",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Outdoor BLE Report Interval.
    /// ```
    /// @{
    /// @"interval":@"3",   //Unit:min
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readOutdoorBLEReportInterval(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readOutdoorBLEReportInterval,
                 cmdFlag: "0808",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Outdoor GPS Report Interval.
    /// ```
    /// @{
    /// @"interval":@"3",   //Unit:min
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readOutdoorGPSReportInterval(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readOutdoorGPSReportInterval,
                 cmdFlag: "0809",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Bluetooth Fix Mechanism.
    /// ```
    /// @{
    /// @"priority":@"0",       //@"0":Time Priority, @"1":Rssi Priority.
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readBluetoothFixMechanism(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBluetoothFixMechanism,
                 cmdFlag: "0820",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Positioning Timeout Of Ble.
    /// ```
    /// @{
    /// @"timeout":@"5"            //unit:s
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readBlePositioningTimeout(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBlePositioningTimeout,
                 cmdFlag: "0821",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// The number of MACs for Bluetooth positioning.
    /// ```
    /// @{
    /// @"number":@"3"
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readBlePositioningNumberOfMac(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBlePositioningNumberOfMac,
                 cmdFlag: "0822",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Beacon Voltage Report in Bluetooth Fix.
    /// ```
    /// @{
    /// @"isOn":@(YES)
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readBeaconVoltageReportInBleFix(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBeaconVoltageReportInBleFix,
                 cmdFlag: "0823",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// L76K GPS Fix Positioning Timeout.
    /// ```
    /// @{
    /// @"timeout":@"3",   //Unit:s
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readGPSFixPositioningTimeout(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGPSFixPositioningTimeout,
                 cmdFlag: "0830",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// L76K GPS Fix PDOP.
    /// ```
    /// @{
    /// @"pdop":@"3",   //Unit:0.1
    /// }
    ///
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ct_readGPSFixPDOP(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGPSFixPDOP,
                 cmdFlag: "0831",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

}

// MARK: - Private method

extension MKCTSwiftInterface {

    /// 通过自定义特征下发读命令：`ed00 + cmdFlag + 00`
    private static func readData(withTaskID taskID: MKCTSwiftTaskOperationID,
                                 cmdFlag: String,
                                 sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed00" + cmdFlag + "00"
        MKCTSwiftCentralManager.shared.addTaskWithTaskID(taskID,
                                                         characteristic: MKCTSwiftCentralManager.shared.peripheral()?.mk_ct_custom,
                                                         commandData: commandString,
                                                         successBlock: { sucBlock($0) },
                                                         failureBlock: failedBlock)
    }
}
