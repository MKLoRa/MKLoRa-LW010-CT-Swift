//
//  MKCTSwiftDefines.swift
//  MKLoRaWANCTSwiftSDK
//
//  Created by aa on 2026/12/23.
//

import Foundation

// MARK: - 通知名

public extension Notification.Name {

    /// 设备连接状态变化通知
    static let mk_ct_peripheralConnectStateChangedNotification =
        Notification.Name("mk_ct_peripheralConnectStateChangedNotification")

    /// 蓝牙中心状态变化通知
    static let mk_ct_centralManagerStateChangedNotification =
        Notification.Name("mk_ct_centralManagerStateChangedNotification")

    /// 设备断开连接的类型通知
    static let mk_ct_deviceDisconnectTypeNotification =
        Notification.Name("mk_ct_deviceDisconnectTypeNotification")
}

// MARK: - 枚举

/// 设备连接状态（对应 OC `mk_ct_centralConnectStatus`）
public enum MKCTSwiftCentralConnectStatus: Int, Sendable {
    /// 未知状态
    case unknow = 0
    /// 正在连接
    case connecting
    /// 连接成功
    case connected
    /// 连接失败
    case connectedFailed
    case disconnect
}

/// 蓝牙中心状态（对应 OC `mk_ct_centralManagerStatus`）
public enum MKCTSwiftCentralManagerStatus: Int, Sendable {
    /// 不可用
    case unable = 0
    /// 可用状态
    case enable
}

/// 设备工作模式（对应 OC `mk_ct_deviceMode`）
public enum MKCTSwiftDeviceMode: Int, Sendable {
    /// Standby mode
    case standbyMode = 0
    /// Periodic mode
    case periodicMode
    /// Timing mode
    case timingMode
    /// Motion Mode
    case motionMode
    /// Time-Segmented Mode
    case timeSegmentedMode
}

/// 低电百分比（对应 OC `mk_ct_lowPowerPrompt`）
public enum MKCTSwiftLowPowerPrompt: Int, Sendable {
    case tenPercent = 0
    case twentyPercent
    case thirtyPercent
    case fortyPercent
    case fiftyPercent
    case sixtyPercent
}

/// 蜂鸣器声效选择（对应 OC `mk_ct_buzzerSoundType`）
public enum MKCTSwiftBuzzerSoundType: Int, Sendable {
    case no = 0
    case alarm
    case normal
}

/// 定位策略（对应 OC `mk_ct_positioningStrategy`）
public enum MKCTSwiftPositioningStrategy: Int, Sendable {
    /// BLE
    case ble = 0
    /// GPS
    case gps
    /// BLE + GPS
    case bleAndGps_1
    /// BLE * GPS
    case bleAndGps_2
    /// BLE & GPS
    case bleAndGps_3
}

/// 报警类型（对应 OC `mk_ct_alarmType`）
public enum MKCTSwiftAlarmType: Int, Sendable {
    case no = 0
    case alert
    case sos
}

/// 报警触发按键模式（对应 OC `mk_ct_alertAlarmTriggerMode`）
public enum MKCTSwiftAlertAlarmTriggerMode: Int, Sendable {
    case doubleClick = 0
    case tripleClick
    case longPressOneSecond
    case longPressTwoSeconds
    case longPressThreeSeconds
}

/// 过滤条件之间的关系（对应 OC `mk_ct_filterRelationship`）
public enum MKCTSwiftFilterRelationship: Int, Sendable {
    case null = 0
    case mac
    case advName
    case rawData
    case advNameAndRawData
    case macAndAdvNameAndRawData
    case advNameOrRawData
}

/// 按 TLM 版本过滤（对应 OC `mk_ct_filterByTLMVersion`）
public enum MKCTSwiftFilterByTLMVersion: Int, Sendable {
    /// Do not filter data.
    case null = 0
    /// Unencrypted TLM data.
    case version0
    /// Encrypted TLM data.
    case version1
}

/// 按其他条件过滤（对应 OC `mk_ct_filterByOther`）
public enum MKCTSwiftFilterByOther: Int, Sendable {
    /// Filter by A condition.
    case a = 0
    /// Filter by A & B condition.
    case ab
    /// Filter by A | B condition.
    case aOrB
    /// Filter by A & B & C condition.
    case abc
    /// Filter by (A & B) | C condition.
    case abOrC
    /// Filter by A | B | C condition.
    case aOrBOrC
}

/// 数据格式（对应 OC `mk_ct_dataFormat`）
public enum MKCTSwiftDataFormat: Int, Sendable {
    case das = 0
    case customer
}

/// 定位系统（对应 OC `mk_ct_positioningSystem`）
public enum MKCTSwiftPositioningSystem: Int, Sendable {
    case gps = 0
    case beidou
    case gpsAndBeidou
}

/// LoRaWAN 频段（对应 OC `mk_ct_loraWanRegion`）
public enum MKCTSwiftLoRaWANRegion: Int, Sendable {
    case as923 = 0
    case au915
    case eu868
    case kr920
    case in865
    case us915
    case ru864
    case as923_1
    case as923_2
    case as923_3
    case as923_4
}

/// LoRaWAN 入网方式（对应 OC `mk_ct_loraWanModem`）
public enum MKCTSwiftLoRaWANModem: Int, Sendable {
    case abp = 0
    case otaa
}

/// LoRaWAN 消息类型（对应 OC `mk_ct_loraWanMessageType`）
public enum MKCTSwiftLoRaWANMessageType: Int, Sendable {
    /// Non-acknowledgement frame.
    case unconfirmMessage = 0
    /// Confirm the frame.
    case confirmMessage
}

/// 蓝牙发射功率（对应 OC `mk_ct_txPower`）
public enum MKCTSwiftTxPower: Int, Sendable {
    /// RadioTxPower:-40dBm
    case neg40dBm = 0
    /// -20dBm
    case neg20dBm
    /// -16dBm
    case neg16dBm
    /// -12dBm
    case neg12dBm
    /// -8dBm
    case neg8dBm
    /// -4dBm
    case neg4dBm
    /// 0dBm
    case zero0dBm
    /// 3dBm
    case three3dBm
    /// 4dBm
    case four4dBm
}

/// 蓝牙定位机制（对应 OC `mk_ct_bluetoothFixMechanism`）
public enum MKCTSwiftBluetoothFixMechanism: Int, Sendable {
    case timePriority = 0
    case rssiPriority
}

/// 运动检测状态（对应 OC `mk_ct_detectionStatus`）
public enum MKCTSwiftDetectionStatus: Int, Sendable {
    case noMotionDetected = 0
    case motionDetected
    case all
}

/// 传感器灵敏度（对应 OC `mk_ct_sensorSensitivity`）
public enum MKCTSwiftSensorSensitivity: Int, Sendable {
    case low = 0
    case medium
    case high
    case all
}

/// 门磁状态（对应 OC `mk_ct_doorStatus`）
public enum MKCTSwiftDoorStatus: Int, Sendable {
    case close = 0
    case open
    case all
}

/// 延迟响应状态（对应 OC `mk_ct_delayResponseStatus`）
public enum MKCTSwiftDelayResponseStatus: Int, Sendable {
    case low = 0
    case medium
    case high
    case all
}

// MARK: - 协议

/// 指示灯开关状态（对应 OC `mk_ct_indicatorSettingsProtocol`）
public protocol MKCTSwiftIndicatorSettingsProtocol: AnyObject {
    var deviceState: Bool { get set }
    var lowPower: Bool { get set }
    var charging: Bool { get set }
    var fullCharge: Bool { get set }
    var broadcast: Bool { get set }
    var networkCheck: Bool { get set }
    var inFix: Bool { get set }
    var fixSuccessful: Bool { get set }
    var failToFix: Bool { get set }
}

/// 定时模式上报时间点（对应 OC `mk_ct_timingModeReportingTimePointProtocol`）
public protocol MKCTSwiftTimingModeReportingTimePointProtocol: AnyObject {
    /// 0~23
    var hour: Int { get set }
    /// 0:00   1:15   2:30   3:45
    var minuteGear: Int { get set }
}

/// 时间段模式的时间段设置（对应 OC `mk_ct_timeSegmentedModeTimePeriodSettingProtocol`）
public protocol MKCTSwiftTimeSegmentedModeTimePeriodSettingProtocol: AnyObject {
    /// 0~24
    var startHour: Int { get set }
    /// 0-59
    var startMinuteGear: Int { get set }
    /// 0~24
    var endHour: Int { get set }
    /// 0-59
    var endMinuteGear: Int { get set }
    /// Report Interval   30s - 86400s
    var interval: Int { get set }
}

/// BLE 过滤原始数据（对应 OC `mk_ct_BLEFilterRawDataProtocol`）
public protocol MKCTSwiftBLEFilterRawDataProtocol: AnyObject {
    /// The currently filtered data type, refer to the definition of different Bluetooth data types by the
    /// International Bluetooth Organization, 1 byte of hexadecimal data
    var dataType: String { get set }
    /// Data location to start filtering.
    var minIndex: Int { get set }
    /// Data location to end filtering.
    var maxIndex: Int { get set }
    /// The currently filtered content. If minIndex==0,maxIndex must be 0.The data length should be
    /// maxIndex-minIndex, if maxIndex=0&&minIndex==0, the item length is not checked whether it meets the
    /// requirements.MAX length:29 Bytes
    var rawData: String { get set }
}

// MARK: - Delegate

/// 扫描代理（对应 OC `mk_ct_centralManagerScanDelegate`）
public protocol MKCTSwiftCentralManagerScanDelegate: AnyObject {

    /// 扫描到新设备
    ///
    /// ```
    /// [
    ///   "rssi": -55,
    ///   "peripheral": CBPeripheral,
    ///   "deviceName": "LW008-MT",
    ///   "deviceType": "00",
    ///   "batteryPercent": "80",
    ///   "voltage": "3.333",                 // V
    ///   "macAddress": "AA:BB:CC:DD:EE:FF",
    ///   "needPassword": true,
    ///   "workMode": "0",                    // 0 (Standby Mode), 1 (Timing Mode), 2 (Periodic Mode), 3 (Motion Mode)
    ///   "lightOverThreshold": false,
    ///   "highTemperatureOverThreshold": true,
    ///   "lowTemperatureBelowThreshold": true,
    ///   "alarm": false,
    ///   "manDown": true,
    ///   "vibrate": false,
    ///   "downLink": true,
    ///   "connectable": true
    /// ]
    /// ```
    func mk_ct_receiveDevice(_ deviceModel: [String: Any])
}

public extension MKCTSwiftCentralManagerScanDelegate {

    /// 开始扫描
    func mk_ct_startScan() {}

    /// 停止扫描
    func mk_ct_stopScan() {}
}

/// 日志代理（对应 OC `mk_ct_centralManagerLogDelegate`）
public protocol MKCTSwiftCentralManagerLogDelegate: AnyObject {
    func mk_ct_receiveLog(_ deviceLog: String)
}

// MARK: - 错误构造

public enum MKCTSwiftError {

    /// 中心管理器错误（domain: com.moko.MPCentralManager）
    public static func centralManager(_ message: String) -> NSError {
        NSError(domain: "com.moko.MPCentralManager",
                code: -999,
                userInfo: ["errorInfo": message])
    }

    /// 通信任务超时/参数错误（domain: com.moko.operationError）
    public static func operation(_ message: String) -> NSError {
        NSError(domain: "com.moko.operationError",
                code: -999,
                userInfo: ["errorInfo": message])
    }
}
