//
//  MKCTSwiftTaskAdopter.swift
//  MKLoRaWANCTSwiftSDK
//
//  Created by aa on 2026/12/23.
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// 通信数据解析（对应 OC `MKCTTaskAdopter`）
public enum MKCTSwiftTaskAdopter {

    // MARK: - Public method

    /// 解析读特征返回的数据
    public static func parseReadData(with characteristic: CBCharacteristic) -> [String: Any] {
        guard let readData = characteristic.value else {
            return [:]
        }
        switch characteristic.uuid.uuidString.uppercased() {
        case "2A24":
            // 产品型号
            return dataParserGetDataSuccess(["modeID": utf8String(readData)], .readDeviceModel)
        case "2A26":
            // firmware
            return dataParserGetDataSuccess(["firmware": utf8String(readData)], .readFirmware)
        case "2A27":
            // hardware
            return dataParserGetDataSuccess(["hardware": utf8String(readData)], .readHardware)
        case "2A28":
            // soft ware
            return dataParserGetDataSuccess(["software": utf8String(readData)], .readSoftware)
        case "2A29":
            // manufacturerKey
            return dataParserGetDataSuccess(["manufacturer": utf8String(readData)], .readManufacturer)
        case "AA00":
            // 密码相关
            let content = MKSwiftBleSDKAdopter.hexStringFromData(readData)
            var state = ""
            if content.count == 12 {
                state = hexSubstring(content, 10, 2)
            }
            return dataParserGetDataSuccess(["state": state], .connectPassword)
        case "AA02":
            return parseCustomData(readData)
        default:
            return [:]
        }
    }

    /// 解析写特征返回的数据
    public static func parseWriteData(with characteristic: CBCharacteristic) -> [String: Any] {
        [:]
    }

    // MARK: - 数据解析

    /// 解析自定义特征（AA02）返回的数据
    private static func parseCustomData(_ readData: Data) -> [String: Any] {
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        let headerString = hexSubstring(readString, 0, 2)
        if headerString == "ee" {
            // 分包协议
            return parsePacketData(readData)
        }
        if headerString != "ed" {
            return [:]
        }
        let dataLen = MKSwiftBleSDKAdopter.getDecimalWithHex(readString, range: NSRange(location: 8, length: 2))
        if readData.count != dataLen + 5 {
            return [:]
        }
        let flag = hexSubstring(readString, 2, 2)
        let cmd = hexSubstring(readString, 4, 4)
        let content = hexSubstring(readString, 10, dataLen * 2)
        // 不分包协议
        if flag == "00" {
            // 读取
            return parseCustomReadData(content, cmd: cmd, data: readData)
        }
        if flag == "01" {
            return parseCustomConfigData(content, cmd: cmd)
        }
        return [:]
    }

    /// 解析分包数据
    private static func parsePacketData(_ readData: Data) -> [String: Any] {
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        let flag = hexSubstring(readString, 2, 2)
        let cmd = hexSubstring(readString, 4, 4)
        if flag == "00" {
            // 读取
            let totalNum = decimalString(readString, 8, 2)
            let index = decimalString(readString, 10, 2)
            let len = MKSwiftBleSDKAdopter.getDecimalWithHex(readString, range: NSRange(location: 12, length: 2))
            if (Int(index) ?? 0) >= (Int(totalNum) ?? 0) {
                return [:]
            }
            var operationID: MKCTSwiftTaskOperationID = .default
            var subData = Data()
            if 7 + len <= readData.count {
                subData = readData.subdata(in: 7..<(7 + len))
            }
            let resultDic: [String: Any] = [
                MKCTSwiftTaskAdopterKey.totalNum: totalNum,
                MKCTSwiftTaskAdopterKey.totalIndex: index,
                MKCTSwiftTaskAdopterKey.content: subData,
            ]
            if cmd == "041a" {
                // 读取Adv Name过滤规则
                operationID = .readFilterAdvNameList
            }
            return dataParserGetDataSuccess(resultDic, operationID)
        }
        if flag == "01" {
            // 配置
            var operationID: MKCTSwiftTaskOperationID = .default
            let content = hexSubstring(readString, 10, 2)
            let success = (content == "01")
            if cmd == "041a" {
                // 配置Adv Name过滤规则
                operationID = .configFilterAdvNameList
            }
            return dataParserGetDataSuccess(["success": success], operationID)
        }
        return [:]
    }

    /// 解析不分包的读取数据
    private static func parseCustomReadData(_ content: String, cmd: String, data: Data) -> [String: Any] {
        var operationID: MKCTSwiftTaskOperationID = .default
        var resultDic: [String: Any] = [:]
        switch cmd {
        case "0015":
            // 读取MAC地址
            let macAddress = [
                hexSubstring(content, 0, 2),
                hexSubstring(content, 2, 2),
                hexSubstring(content, 4, 2),
                hexSubstring(content, 6, 2),
                hexSubstring(content, 8, 2),
                hexSubstring(content, 10, 2),
            ].joined(separator: ":")
            resultDic = [
                "macAddress": macAddress.uppercased(),
            ]
            return dataParserGetDataSuccess(resultDic, .readMacAddress)
        case "0021":
            // 读取时区
            resultDic = [
                "timeZone": signedHexTurnString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readTimeZone)
        case "0022":
            // 读取设备心跳间隔
            resultDic = [
                "interval": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readHeartbeatInterval)
        case "0023":
            // 读取指示灯功能
            let indicatorSettings = MKCTSwiftSDKDataAdopter.fetchIndicatorSettings(content)
            resultDic = [
                "indicatorSettings": indicatorSettings,
            ]
            return dataParserGetDataSuccess(resultDic, .readIndicatorSettings)
        case "0025":
            // 读取霍尔关机功能
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readHallPowerOffStatus)
        case "0026":
            // 读取关机信息上报
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readShutdownPayloadStatus)
        case "0027":
            // 读取蜂鸣器声效选择
            resultDic = [
                "buzzer": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readBuzzerSoundType)
        case "0028":
            // 读取三轴唤醒条件
            let threshold = decimalString(content, 0, 2)
            let duration = decimalString(content, 2, 2)
            resultDic = [
                "threshold": threshold,
                "duration": duration,
            ]
            return dataParserGetDataSuccess(resultDic, .readThreeAxisWakeupConditions)
        case "0029":
            // 读取运动检测判断
            let threshold = decimalString(content, 0, 2)
            let duration = decimalString(content, 2, 2)
            resultDic = [
                "threshold": threshold,
                "duration": duration,
            ]
            return dataParserGetDataSuccess(resultDic, .readThreeAxisMotionParameters)
        case "0040":
            // 读取电池电压
            resultDic = [
                "voltage": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readBatteryVoltage)
        case "0041":
            // 读取产测状态
            let status = decimalString(content)
            resultDic = [
                "status": status,
            ]
            return dataParserGetDataSuccess(resultDic, .readPCBAStatus)
        case "0042":
            // 读取自检故障原因
            // NSString *status = [MKBLEBaseSDKAdopter getDecimalStringWithHex:content range:NSMakeRange(0, content.length)];
            resultDic = [
                "status": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readSelftestStatus)
        case "0043":
            // 读取温度
            let temperature = signedHexTurnString(content)
            resultDic = [
                "temperature": temperature,
            ]
            return dataParserGetDataSuccess(resultDic, .readTemperature)
        case "0044":
            // 读取光照
            let intensity = decimalString(content)
            resultDic = [
                "intensity": intensity,
            ]
            return dataParserGetDataSuccess(resultDic, .readLightIlluminationIntensity)
        case "0103":
            // 读取所有周期电池电量消耗
            let workTimes = decimalString(content, 0, 8)
            let advCount = decimalString(content, 8, 8)
            let axisWakeupTimes = decimalString(content, 16, 8)
            let blePostionTimes = decimalString(content, 24, 8)
            let gpsPostionTimes = decimalString(content, 32, 8)
            let loraSendCount = decimalString(content, 40, 8)
            let loraPowerConsumption = decimalString(content, 48, 8)
            let batteryPower = decimalString(content, 56, 8)
            let staticPositionCount = decimalString(content, 64, 8)
            let movePositionCount = decimalString(content, 72, 8)
            resultDic = [
                "workTimes": workTimes,
                "advCount": advCount,
                "axisWakeupTimes": axisWakeupTimes,
                "blePostionTimes": blePostionTimes,
                "gpsPostionTimes": gpsPostionTimes,
                "loraSendCount": loraSendCount,
                "loraPowerConsumption": loraPowerConsumption,
                "batteryPower": batteryPower,
                "staticPositionCount": staticPositionCount,
                "movePositionCount": movePositionCount,
            ]
            return dataParserGetDataSuccess(resultDic, .readAllCycleBatteryInformation)
        case "0104":
            // 读取低电百分比
            resultDic = [
                "prompt": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLowPowerPrompt)
        case "0106":
            // 读取低电触发心跳开关状态
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readLowPowerPayloadStatus)
        case "0107":
            // 读取低电状态下低电信息包上报间隔
            resultDic = [
                "interval": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLowPowerPayloadInterval)
        case "0108":
            // 读取充电自动开机功能
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readAutoPowerOnAfterCharging)
        case "0200":
            // 读取密码开关
            let need = (content == "01")
            resultDic = [
                "need": need,
            ]
            return dataParserGetDataSuccess(resultDic, .readConnectationNeedPassword)
        case "0201":
            // 读取密码
            let passwordData = data.subdata(in: 4..<data.count)
            let password = utf8String(passwordData)
            resultDic = [
                "password": password,
            ]
            return dataParserGetDataSuccess(resultDic, .readPassword)
        case "0202":
            // 读取广播超时时长
            resultDic = [
                "timeout": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readBroadcastTimeout)
        case "0203":
            // 读取Beacon模式开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readBeaconStatus)
        case "0204":
            // 读取广播间隔
            resultDic = [
                "interval": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readAdvInterval)
        case "0205":
            // 读取设备Tx Power
            let txPower = MKCTSwiftSDKDataAdopter.fetchTxPowerValueString(content)
            resultDic = [
                "txPower": txPower,
            ]
            return dataParserGetDataSuccess(resultDic, .readTxPower)
        case "0206":
            // 读取设备广播名称
            let nameData = data.subdata(in: 5..<data.count)
            let deviceName = utf8String(nameData)
            resultDic = [
                "deviceName": deviceName,
            ]
            return dataParserGetDataSuccess(resultDic, .readDeviceName)
        case "0300":
            // 读取工作模式
            let mode = decimalString(content)
            resultDic = [
                "mode": mode,
            ]
            return dataParserGetDataSuccess(resultDic, .readWorkMode)
        case "0310":
            // 读取待机模式定位策略
            let strategy = decimalString(content)
            resultDic = [
                "strategy": strategy,
            ]
            return dataParserGetDataSuccess(resultDic, .readStandbyModePositioningStrategy)
        case "0320":
            // 读取定期模式定位策略
            let strategy = decimalString(content)
            resultDic = [
                "strategy": strategy,
            ]
            return dataParserGetDataSuccess(resultDic, .readPeriodicModePositioningStrategy)
        case "0321":
            // 读取定期模式上报间隔
            let interval = decimalString(content)
            resultDic = [
                "interval": interval,
            ]
            return dataParserGetDataSuccess(resultDic, .readPeriodicModeReportInterval)
        case "0330":
            // 读取定时模式定位策略
            let strategy = decimalString(content)
            resultDic = [
                "strategy": strategy,
            ]
            return dataParserGetDataSuccess(resultDic, .readTimingModePositioningStrategy)
        case "0331":
            // 读取定时模式时间点
            let list = MKCTSwiftSDKDataAdopter.parseTimingModeReportingTimePoint(content)
            resultDic = [
                "pointList": list,
            ]
            return dataParserGetDataSuccess(resultDic, .readTimingModeReportingTimePoint)
        case "0340":
            // 读取运动模式-运动开始事件信息开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeEventsNotifyEventOnStart)
        case "0341":
            // 读取运动模式-运动开始定位开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeEventsFixOnStart)
        case "0342":
            // 读取运动开始定位策略
            let strategy = decimalString(content)
            resultDic = [
                "strategy": strategy,
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModePosStrategyOnStart)
        case "0343":
            // 读取运动开始定位上报次数
            let number = decimalString(content)
            resultDic = [
                "number": number,
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeNumberOfFixOnStart)
        case "0350":
            // 读取运动模式-运动中事件信息开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeEventsNotifyEventInTrip)
        case "0351":
            // 读取运动模式-运动中定位开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeEventsFixInTrip)
        case "0352":
            // 读取运动中定位策略
            let strategy = decimalString(content)
            resultDic = [
                "strategy": strategy,
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModePosStrategyInTrip)
        case "0353":
            // 读取运动中定位间隔
            let interval = decimalString(content)
            resultDic = [
                "interval": interval,
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeReportIntervalInTrip)
        case "0360":
            // 读取运动模式-运动结束事件信息开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeEventsNotifyEventOnEnd)
        case "0361":
            // 读取运动模式-运动结束定位开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeEventsFixOnEnd)
        case "0362":
            // 读取运动结束定位策略
            let strategy = decimalString(content)
            resultDic = [
                "strategy": strategy,
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModePosStrategyOnEnd)
        case "0363":
            // 读取运动结束定位间隔
            resultDic = [
                "interval": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeReportIntervalOnEnd)
        case "0364":
            // 读取运动结束定位次数
            let number = decimalString(content)
            resultDic = [
                "number": number,
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeNumberOfFixOnEnd)
        case "0365":
            // 读取运动结束判断时间
            let time = decimalString(content)
            resultDic = [
                "time": time,
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeTripEndTimeout)
        case "0370":
            // 读取运动模式-静止定位开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeEventsFixOnStationaryState)
        case "0371":
            // 读取运动静止状态定位策略
            let strategy = decimalString(content)
            resultDic = [
                "strategy": strategy,
            ]
            return dataParserGetDataSuccess(resultDic, .readPosStrategyOnStationary)
        case "0372":
            // 读取运动禁止状态上报间隔
            resultDic = [
                "interval": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readReportIntervalOnStationary)
        case "0380":
            // 读取定时+定期模式-定位策略
            let strategy = decimalString(content)
            resultDic = [
                "strategy": strategy,
            ]
            return dataParserGetDataSuccess(resultDic, .readTimeSegmentedModeStrategy)
        case "0381":
            // 读取定时+定期模式-定时时间段
            let list = MKCTSwiftSDKDataAdopter.parseTimeSegmentedModeTimePeriodSetting(content)
            resultDic = [
                "timeList": list,
            ]
            return dataParserGetDataSuccess(resultDic, .readTimeSegmentedModeTimePeriodSetting)
        case "0401":
            // 读取RSSI过滤规则
            resultDic = [
                "rssi": String(format: "%ld", Int(signedHexTurnString(content)) ?? 0),
            ]
            return dataParserGetDataSuccess(resultDic, .readRssiFilterValue)
        case "0402":
            // 读取广播内容过滤逻辑
            resultDic = [
                "relationship": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterRelationship)
        case "0403":
            // 读取过滤设备类型开关
            let other = (hexSubstring(content, 0, 2) == "01")
            let iBeacon = (hexSubstring(content, 2, 2) == "01")
            let uid = (hexSubstring(content, 4, 2) == "01")
            let url = (hexSubstring(content, 6, 2) == "01")
            let tlm = (hexSubstring(content, 8, 2) == "01")
            let bxp_acc = (hexSubstring(content, 10, 2) == "01")
            let bxp_th = (hexSubstring(content, 12, 2) == "01")
            let bxp_ts = (hexSubstring(content, 14, 2) == "01")
            let bxp_deviceInfo = (hexSubstring(content, 16, 2) == "01")
            let bxp_button = (hexSubstring(content, 18, 2) == "01")
            let bxp_pir = (hexSubstring(content, 20, 2) == "01")
            let bxp_tof = (hexSubstring(content, 22, 2) == "01")
            let bxp_beacon = (hexSubstring(content, 24, 2) == "01")
            resultDic = [
                "other": other,
                "iBeacon": iBeacon,
                "uid": uid,
                "url": url,
                "tlm": tlm,
                "bxp_acc": bxp_acc,
                "bxp_th": bxp_th,
                "bxp_ts": bxp_ts,
                "bxp_deviceInfo": bxp_deviceInfo,
                "bxp_button": bxp_button,
                "bxp_pir": bxp_pir,
                "bxp_tof": bxp_tof,
                "bxp_beacon": bxp_beacon,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterTypeStatus)
        case "0410":
            // 读取精准过滤MAC开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByMacPreciseMatch)
        case "0411":
            // 读取反向过滤MAC开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByMacReverseFilter)
        case "0412":
            // 读取MAC过滤列表
            let macList = MKCTSwiftSDKDataAdopter.parseFilterMacList(content)
            resultDic = [
                "macList": macList,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterMACAddressList)
        case "0418":
            // 读取精准过滤Adv Name开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByAdvNamePreciseMatch)
        case "0419":
            // 读取反向过滤Adv Name开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByAdvNameReverseFilter)
        case "0420":
            // 读取iBeacon类型过滤开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByBeaconStatus)
        case "0421":
            // 读取iBeacon类型过滤的Major范围
            let minValue = decimalString(content, 0, 4)
            let maxValue = decimalString(content, 4, 4)
            resultDic = [
                "maxValue": maxValue,
                "minValue": minValue,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByBeaconMajorRange)
        case "0422":
            // 读取iBeacon类型过滤的Minor范围
            let minValue = decimalString(content, 0, 4)
            let maxValue = decimalString(content, 4, 4)
            resultDic = [
                "maxValue": maxValue,
                "minValue": minValue,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByBeaconMinorRange)
        case "0423":
            // 读取iBeacon类型过滤的UUID
            resultDic = [
                "uuid": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByBeaconUUID)
        case "0428":
            // 读取UID类型过滤开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByUIDStatus)
        case "0429":
            // 读取UID类型过滤的Namespace ID
            resultDic = [
                "namespaceID": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByUIDNamespaceID)
        case "042a":
            // 读取UID类型过滤的Instance ID
            resultDic = [
                "instanceID": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByUIDInstanceID)
        case "0430":
            // 读取URL类型过滤开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByURLStatus)
        case "0431":
            // 读取URL类型过滤内容
            var url = ""
            if content.count > 0 {
                let urlData = data.subdata(in: 5..<data.count)
                url = utf8String(urlData)
            }
            resultDic = [
                "url": url,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByURLContent)
        case "0438":
            // 读取TLM类型过滤开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByTLMStatus)
        case "0439":
            // 读取TLM过滤数据类型
            let version = decimalString(content)
            resultDic = [
                "version": version,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByTLMVersion)
        case "0440":
            // 读取BXP-iBeacon类型过滤开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByBXPBeaconStatus)
        case "0441":
            // 读取BXP-iBeacon类型过滤的Major范围
            let minValue = decimalString(content, 0, 4)
            let maxValue = decimalString(content, 4, 4)
            resultDic = [
                "maxValue": maxValue,
                "minValue": minValue,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByBXPBeaconMajorRange)
        case "0442":
            // 读取BXP-iBeacon类型过滤的Minor范围
            let minValue = decimalString(content, 0, 4)
            let maxValue = decimalString(content, 4, 4)
            resultDic = [
                "maxValue": maxValue,
                "minValue": minValue,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByBXPBeaconMinorRange)
        case "0443":
            // 读取BXP-iBeacon类型过滤的UUID
            resultDic = [
                "uuid": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByBXPBeaconUUID)
        case "0450":
            // 读取BeaconX Pro-ACC设备过滤开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPAccFilterStatus)
        case "0458":
            // 读取BeaconX Pro-T&H设备过滤开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPTHFilterStatus)
        case "0460":
            // 读取BXP-DeviceInfo类型过滤开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPDeviceInfoFilterStatus)
        case "0468":
            // 读取BXP-Button过滤条件开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPButtonFilterStatus)
        case "0469":
            // 读取BXP-Button报警过滤开关
            let singlePresse = (hexSubstring(content, 0, 2) == "01")
            let doublePresse = (hexSubstring(content, 2, 2) == "01")
            let longPresse = (hexSubstring(content, 4, 2) == "01")
            let abnormal = (hexSubstring(content, 6, 2) == "01")
            resultDic = [
                "singlePresse": singlePresse,
                "doublePresse": doublePresse,
                "longPresse": longPresse,
                "abnormal": abnormal,
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPButtonAlarmFilterStatus)
        case "0470":
            // 读取BXP-T&S TagID类型开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByBXPTagIDStatus)
        case "0471":
            // 读取BXP-T&S TagID类型精准过滤tagID开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readPreciseMatchTagIDStatus)
        case "0472":
            // 读取读取BXP-T&S TagID类型反向过滤tagID开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readReverseFilterTagIDStatus)
        case "0473":
            // 读取BXP-T&S TagID过滤规则
            let tagIDList = MKCTSwiftSDKDataAdopter.parseFilterMacList(content)
            resultDic = [
                "tagIDList": tagIDList,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterBXPTagIDList)
        case "0478":
            // 读取BXP-TOF设备过滤开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterBXPTofStatus)
        case "0479":
            // 读取BXP-TOF设备过滤MFG code
            let codeList = MKCTSwiftSDKDataAdopter.parseFilterMacList(content)
            resultDic = [
                "codeList": codeList,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterBXPTofMfgCodeList)
        case "0480":
            // 读取PIR过滤开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByPirStatus)
        case "0481":
            // 读取PIR设备过滤sensor_detection_status
            let status = decimalString(content)
            resultDic = [
                "status": status,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByPirDetectionStatus)
        case "0482":
            // 读取PIR设备过滤sensor_sensitivity
            let sensitivity = decimalString(content)
            resultDic = [
                "sensitivity": sensitivity,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByPirSensorSensitivity)
        case "0483":
            // 读取PIR设备过滤door_status
            let status = decimalString(content)
            resultDic = [
                "status": status,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByPirDoorStatus)
        case "0484":
            // 读取PIR设备过滤delay_response_status
            let status = decimalString(content)
            resultDic = [
                "status": status,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByPirDelayResponseStatus)
        case "0485":
            // 读取PIR设备Major过滤范围
            let minValue = decimalString(content, 0, 4)
            let maxValue = decimalString(content, 4, 4)
            resultDic = [
                "maxValue": maxValue,
                "minValue": minValue,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByPirMajorRange)
        case "0486":
            // 读取PIR设备Minor过滤范围
            let minValue = decimalString(content, 0, 4)
            let maxValue = decimalString(content, 4, 4)
            resultDic = [
                "maxValue": maxValue,
                "minValue": minValue,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByPirMinorRange)
        case "04f8":
            // 读取Other过滤条件开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByOtherStatus)
        case "04f9":
            // 读取Other过滤条件的逻辑关系
            let relationship = MKCTSwiftSDKDataAdopter.parseOtherRelationship(content)
            resultDic = [
                "relationship": relationship,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByOtherRelationship)
        case "04fa":
            // 读取Other的过滤条件列表
            let conditionList = MKCTSwiftSDKDataAdopter.parseOtherFilterConditionList(content)
            resultDic = [
                "conditionList": conditionList,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByOtherConditions)
        case "0500":
            // 读取LoRaWAN网络状态
            resultDic = [
                "status": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanNetworkStatus)
        case "0501":
            // 读取LoRaWAN频段
            resultDic = [
                "region": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanRegion)
        case "0502":
            // 读取LoRaWAN入网类型
            resultDic = [
                "modem": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanModem)
        case "0503":
            // 读取LoRaWAN DEVEUI
            resultDic = [
                "devEUI": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanDEVEUI)
        case "0504":
            // 读取LoRaWAN APPEUI
            resultDic = [
                "appEUI": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanAPPEUI)
        case "0505":
            // 读取LoRaWAN APPKEY
            resultDic = [
                "appKey": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanAPPKEY)
        case "0506":
            // 读取LoRaWAN DEVADDR
            resultDic = [
                "devAddr": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanDEVADDR)
        case "0507":
            // 读取LoRaWAN APPSKEY
            resultDic = [
                "appSkey": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanAPPSKEY)
        case "0508":
            // 读取LoRaWAN nwkSkey
            resultDic = [
                "nwkSkey": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanNWKSKEY)
        case "050a":
            // 读取ADR_ACK_LIMIT
            resultDic = [
                "value": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanADRACKLimit)
        case "050b":
            // 读取ADR_ACK_DELAY
            resultDic = [
                "value": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanADRACKDelay)
        case "0520":
            // 读取LoRaWAN CH
            resultDic = [
                "CHL": decimalString(content, 0, 2),
                "CHH": decimalString(content, 2, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanCH)
        case "0521":
            // 读取LoRaWAN DR
            resultDic = [
                "DR": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanDR)
        case "0522":
            // 读取LoRaWAN 数据发送策略
            let isOn = (hexSubstring(content, 0, 2) == "01")
            let transmissions = decimalString(content, 2, 2)
            let DRL = decimalString(content, 4, 2)
            let DRH = decimalString(content, 6, 2)
            resultDic = [
                "isOn": isOn,
                "transmissions": transmissions,
                "DRL": DRL,
                "DRH": DRH,
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanUplinkStrategy)
        case "0523":
            // 读取LoRaWAN duty cycle
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanDutyCycleStatus)
        case "0540":
            // 读取LoRaWAN devtime指令同步间隔
            resultDic = [
                "interval": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanDevTimeSyncInterval)
        case "0541":
            // 读取LoRaWAN LinkCheckReq指令间隔
            resultDic = [
                "interval": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanNetworkCheckInterval)
        case "0550":
            // 读取设备信息包上行配置
            resultDic = [
                "type": decimalString(content, 0, 2),
                "retransmissionTimes": decimalString(content, 2, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readDeviceInfoPayloadData)
        case "0551":
            // 读取心跳数据包上行配置
            resultDic = [
                "type": decimalString(content, 0, 2),
                "retransmissionTimes": decimalString(content, 2, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readHeartbeatPayloadData)
        case "0552":
            // 读取低电包上行配置
            resultDic = [
                "type": decimalString(content, 0, 2),
                "retransmissionTimes": decimalString(content, 2, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readLowPowerPayloadData)
        case "0554":
            // 读取事件信息包上行配置
            resultDic = [
                "type": decimalString(content, 0, 2),
                "retransmissionTimes": decimalString(content, 2, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readEventPayloadData)
        case "0555":
            // 读取定位包上行配置
            resultDic = [
                "type": decimalString(content, 0, 2),
                "retransmissionTimes": decimalString(content, 2, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readPositioningPayloadData)
        case "0557":
            // 读取震动检测包上行配置
            resultDic = [
                "type": decimalString(content, 0, 2),
                "retransmissionTimes": decimalString(content, 2, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readShockPayloadData)
        case "0558":
            // 读取闲置检测包上行配置
            resultDic = [
                "type": decimalString(content, 0, 2),
                "retransmissionTimes": decimalString(content, 2, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readManDownDetectionPayloadData)
        case "055b":
            // 读取GPS极限定位包上行配置
            resultDic = [
                "type": decimalString(content, 0, 2),
                "retransmissionTimes": decimalString(content, 2, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readGPSLimitPayloadData)
        case "0600":
            // 读取下行请求定位策略
            let strategy = decimalString(content)
            resultDic = [
                "strategy": strategy,
            ]
            return dataParserGetDataSuccess(resultDic, .readDownlinkPositioningStrategy)
        case "0610":
            // 读取震动检测开关状态
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readShockDetectionStatus)
        case "0611":
            // 读取震动检测阈值
            let threshold = decimalString(content)
            resultDic = [
                "threshold": threshold,
            ]
            return dataParserGetDataSuccess(resultDic, .readShockThresholds)
        case "0612":
            // 读取震动上发间隔
            resultDic = [
                "interval": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readShockDetectionReportInterval)
        case "0613":
            // 读取震动次数判断间隔
            resultDic = [
                "interval": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readShockTimeout)
        case "0640":
            // 读取光照监测开关
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content)
            let isOn = (hexSubstring(binary, 7, 1) == "1")
            let alarmSwicth = (hexSubstring(binary, 6, 1) == "1")
            resultDic = [
                "isOn": isOn,
                "alarmSwicth": alarmSwicth,
            ]
            return dataParserGetDataSuccess(resultDic, .readLightMonitorNotifyStatus)
        case "0641":
            // 读取光照数据采样间隔
            let interval = decimalString(content)
            resultDic = [
                "interval": interval,
            ]
            return dataParserGetDataSuccess(resultDic, .readLightDataSampleRateInterval)
        case "0642":
            // 读取光照阈值
            let threshold = decimalString(content)
            resultDic = [
                "threshold": threshold,
            ]
            return dataParserGetDataSuccess(resultDic, .readLightThreshold)
        case "0650":
            // 读取温度监测开关
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content)
            let isOn = (hexSubstring(binary, 7, 1) == "1")
            let alarmSwicth = (hexSubstring(binary, 6, 1) == "1")
            resultDic = [
                "isOn": isOn,
                "alarmSwicth": alarmSwicth,
            ]
            return dataParserGetDataSuccess(resultDic, .readTemperatureMonitorNotifyStatus)
        case "0651":
            // 读取温度数据采样间隔
            let interval = decimalString(content)
            resultDic = [
                "interval": interval,
            ]
            return dataParserGetDataSuccess(resultDic, .readTemperatureDataSampleRateInterval)
        case "0652":
            // 读取温度阈值
            let min = signedHexTurnString(hexSubstring(content, 0, 2))
            let max = signedHexTurnString(hexSubstring(content, 2, 2))
            resultDic = [
                "min": min,
                "max": max,
            ]
            return dataParserGetDataSuccess(resultDic, .readTemperatureThreshold)
        case "0660":
            // 读取报警类型选择
            resultDic = [
                "type": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readAlarmType)
        case "0661":
            // 读取退出报警按键时长
            resultDic = [
                "time": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readExitAlarmTypeTime)
        case "0662":
            // 读取Alert报警触发按键模式
            resultDic = [
                "mode": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readAlertAlarmTriggerMode)
        case "0663":
            // 读取Alert报警定位策略
            let strategy = decimalString(content)
            resultDic = [
                "strategy": strategy,
            ]
            return dataParserGetDataSuccess(resultDic, .readAlertAlarmPositioningStrategy)
        case "0664":
            // 读取Alert报警事件通知
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content)
            let start = (hexSubstring(binary, 7, 1) == "1")
            let end = (hexSubstring(binary, 6, 1) == "1")
            resultDic = [
                "start": start,
                "end": end,
            ]
            return dataParserGetDataSuccess(resultDic, .readAlertAlarmNotifyStatus)
        case "0665":
            // 读取SOS报警触发按键模式
            resultDic = [
                "mode": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readSosAlarmTriggerMode)
        case "0666":
            // 读取SOS报警定位策略
            let strategy = decimalString(content)
            resultDic = [
                "strategy": strategy,
            ]
            return dataParserGetDataSuccess(resultDic, .readSosAlarmPositioningStrategy)
        case "0667":
            // 读取SOS报警数据上报时间间隔
            let interval = decimalString(content)
            resultDic = [
                "interval": interval,
            ]
            return dataParserGetDataSuccess(resultDic, .readSosAlarmReportInterval)
        case "0668":
            // 读取SOS报警事件通知
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content)
            let start = (hexSubstring(binary, 7, 1) == "1")
            let end = (hexSubstring(binary, 6, 1) == "1")
            resultDic = [
                "start": start,
                "end": end,
            ]
            return dataParserGetDataSuccess(resultDic, .readSosAlarmNotifyStatus)
        case "0670":
            // 读取闲置功能使能
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content)
            let isOn = (hexSubstring(binary, 7, 1) == "1")
            let notifyEventOnManDownStart = (hexSubstring(binary, 6, 1) == "1")
            let notifyEventOnManDownEnd = (hexSubstring(binary, 5, 1) == "1")
            resultDic = [
                "isOn": isOn,
                "notifyEventOnManDownStart": notifyEventOnManDownStart,
                "notifyEventOnManDownEnd": notifyEventOnManDownEnd,
            ]
            return dataParserGetDataSuccess(resultDic, .readManDownDetection)
        case "0671":
            // 读取Man Down检测超时时间
            resultDic = [
                "timeout": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readManDownDetectionTimeout)
        case "0672":
            // 读取Man Down定位策略
            let strategy = decimalString(content)
            resultDic = [
                "strategy": strategy,
            ]
            return dataParserGetDataSuccess(resultDic, .readManDownDetectionStrategy)
        case "0673":
            // 读取Man Down的定位数据上报间隔
            resultDic = [
                "interval": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readManDownDetectionReportInterval)
        case "0801":
            // 读取GPS极限上传开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readGpsLimitUploadStatus)
        case "0808":
            // 读取室外蓝牙定位上报间隔
            resultDic = [
                "interval": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readOutdoorBLEReportInterval)
        case "0809":
            // 读取室外GPS定位上报间隔
            resultDic = [
                "interval": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readOutdoorGPSReportInterval)
        case "0820":
            // 读取蓝牙定位机制
            resultDic = [
                "priority": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readBluetoothFixMechanism)
        case "0821":
            // 读取蓝牙定位超时时间
            resultDic = [
                "timeout": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readBlePositioningTimeout)
        case "0822":
            // 读取蓝牙定位MAC数量
            resultDic = [
                "number": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readBlePositioningNumberOfMac)
        case "0823":
            // 读取蓝牙beacon电压上报开关
            let isOn = (content == "01")
            resultDic = [
                "isOn": isOn,
            ]
            return dataParserGetDataSuccess(resultDic, .readBeaconVoltageReportInBleFix)
        case "0830":
            // 读取GPS定位超时时间
            resultDic = [
                "timeout": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readGPSFixPositioningTimeout)
        case "0831":
            // 读取GPS定位PDOP
            resultDic = [
                "pdop": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readGPSFixPDOP)
        default:
            break
        }
        return dataParserGetDataSuccess(resultDic, operationID)
    }

    /// 解析不分包的配置数据
    private static func parseCustomConfigData(_ content: String, cmd: String) -> [String: Any] {
        var operationID: MKCTSwiftTaskOperationID = .default
        let success = (content == "01")
        switch cmd {
        case "0000":
            // 关机
            operationID = .powerOff
        case "0001":
            // 配置LoRaWAN 入网
            operationID = .restartDevice
        case "0002":
            // 恢复出厂设置
            operationID = .factoryReset
        case "0020":
            // 配置时间戳
            operationID = .configDeviceTime
        case "0021":
            // 配置时区
            operationID = .configTimeZone
        case "0022":
            // 配置设备心跳间隔
            operationID = .configHeartbeatInterval
        case "0023":
            // 配置指示灯开关状态
            operationID = .configIndicatorSettings
        case "0025":
            // 配置霍尔关机功能
            operationID = .configHallPowerOffStatus
        case "0026":
            // 配置关机信息上报状态
            operationID = .configShutdownPayloadStatus
        case "0027":
            // 配置蜂鸣器声效选择
            operationID = .configBuzzerSoundType
        case "0028":
            // 配置三轴唤醒条件
            operationID = .configThreeAxisWakeupConditions
        case "0029":
            // 配置运动检测判断
            operationID = .configThreeAxisMotionParameters
        case "0100":
            // 清除电池电量数据
            operationID = .batteryReset
        case "0104":
            // 配置低电百分比
            operationID = .configLowPowerPrompt
        case "0106":
            // 配置低电触发心跳开关状态
            operationID = .configLowPowerPayloadStatus
        case "0107":
            // 配置低电状态下低电信息包上报间隔
            operationID = .configLowPowerPayloadInterval
        case "0108":
            // 配置充电自动开机功能
            operationID = .configAutoPowerOnAfterCharging
        case "0200":
            // 配置是否需要连接密码
            operationID = .configNeedPassword
        case "0201":
            // 配置连接密码
            operationID = .configPassword
        case "0202":
            // 配置蓝牙广播超时时间
            operationID = .configBroadcastTimeout
        case "0203":
            // 配置Beacon模式开关
            operationID = .configBeaconStatus
        case "0204":
            // 配置广播间隔
            operationID = .configAdvInterval
        case "0205":
            // 配置蓝牙TX Power
            operationID = .configTxPower
        case "0206":
            // 配置蓝牙广播名称
            operationID = .configDeviceName
        case "0300":
            // 配置工作模式
            operationID = .configWorkMode
        case "0310":
            // 配置待机模式定位策略
            operationID = .configStandbyModePositioningStrategy
        case "0320":
            // 设置定期模式定位策略
            operationID = .configPeriodicModePositioningStrategy
        case "0321":
            // 设置定期模式上报间隔
            operationID = .configPeriodicModeReportInterval
        case "0330":
            // 设置定时模式定位策略
            operationID = .configTimingModePositioningStrategy
        case "0331":
            // 设置定时模式时间点
            operationID = .configTimingModeReportingTimePoint
        case "0340":
            // 配置运动模式-运动开始事件信息开关
            operationID = .configMotionModeEventsNotifyEventOnStart
        case "0341":
            // 配置运动模式-运动开始定位开关
            operationID = .configMotionModeEventsFixOnStart
        case "0342":
            // 设置运动开始定位策略
            operationID = .configMotionModePosStrategyOnStart
        case "0343":
            // 设置运动开始定位上报次数
            operationID = .configMotionModeNumberOfFixOnStart
        case "0350":
            // 配置运动模式-运动中事件信息开关
            operationID = .configMotionModeEventsNotifyEventInTrip
        case "0351":
            // 配置运动模式-运动中定位开关
            operationID = .configMotionModeEventsFixInTrip
        case "0352":
            // 设置运动中定位策略
            operationID = .configMotionModePosStrategyInTrip
        case "0353":
            // 设置运动中定位间隔
            operationID = .configMotionModeReportIntervalInTrip
        case "0360":
            // 配置运动模式-运动结束事件信息开关
            operationID = .configMotionModeEventsNotifyEventOnEnd
        case "0361":
            // 配置运动模式-运动结束定位开关
            operationID = .configMotionModeEventsFixOnEnd
        case "0362":
            // 设置运动结束定位策略
            operationID = .configMotionModePosStrategyOnEnd
        case "0363":
            // 设置运动结束定位间隔
            operationID = .configMotionModeReportIntervalOnEnd
        case "0364":
            // 设置运动结束定位次数
            operationID = .configMotionModeNumberOfFixOnEnd
        case "0365":
            // 设置运动结束判断时间
            operationID = .configMotionModeTripEndTimeout
        case "0370":
            // 配置运动模式-静止定位开关
            operationID = .configMotionModeEventsFixOnStationaryState
        case "0371":
            // 配置运动静止状态定位策略
            operationID = .configPosStrategyOnStationary
        case "0372":
            // 配置运动禁止状态上报间隔
            operationID = .configReportIntervalOnStationary
        case "0380":
            // 配置定时+定期模式-定位策略
            operationID = .configTimeSegmentedModeStrategy
        case "0381":
            // 定时+定期模式-定时时间段
            operationID = .configTimeSegmentedModeTimePeriodSetting
        case "0401":
            // 配置rssi过滤规则
            operationID = .configRssiFilterValue
        case "0402":
            // 配置广播内容过滤逻辑
            operationID = .configFilterRelationship
        case "0410":
            // 配置精准过滤MAC开关
            operationID = .configFilterByMacPreciseMatch
        case "0411":
            // 配置反向过滤MAC开关
            operationID = .configFilterByMacReverseFilter
        case "0412":
            // 配置MAC过滤规则
            operationID = .configFilterMACAddressList
        case "0418":
            // 配置精准过滤Adv Name开关
            operationID = .configFilterByAdvNamePreciseMatch
        case "0419":
            // 配置反向过滤Adv Name开关
            operationID = .configFilterByAdvNameReverseFilter
        case "0420":
            // 配置iBeacon类型过滤开关
            operationID = .configFilterByBeaconStatus
        case "0421":
            // 配置iBeacon类型过滤Major范围
            operationID = .configFilterByBeaconMajor
        case "0422":
            // 配置iBeacon类型过滤Minor范围
            operationID = .configFilterByBeaconMinor
        case "0423":
            // 配置iBeacon类型过滤UUID
            operationID = .configFilterByBeaconUUID
        case "0428":
            // 配置UID类型过滤开关
            operationID = .configFilterByUIDStatus
        case "0429":
            // 配置UID类型过滤Namespace ID.
            operationID = .configFilterByUIDNamespaceID
        case "042a":
            // 配置UID类型过滤Instace ID.
            operationID = .configFilterByUIDInstanceID
        case "0430":
            // 配置URL类型过滤开关
            operationID = .configFilterByURLStatus
        case "0431":
            // 配置URL类型过滤的内容
            operationID = .configFilterByURLContent
        case "0438":
            // 配置TLM类型开关
            operationID = .configFilterByTLMStatus
        case "0439":
            // 配置TLM过滤数据类型
            operationID = .configFilterByTLMVersion
        case "0440":
            // 配置BXP-iBeacon类型过滤开关
            operationID = .configFilterByBXPBeaconStatus
        case "0441":
            // 配置BXP-iBeacon类型过滤Major范围
            operationID = .configFilterByBXPBeaconMajor
        case "0442":
            // 配置BXP-iBeacon类型过滤Minor范围
            operationID = .configFilterByBXPBeaconMinor
        case "0443":
            // 配置BXP-iBeacon类型过滤UUID
            operationID = .configFilterByBXPBeaconUUID
        case "0450":
            // 配置BeaconX Pro-ACC设备过滤开关
            operationID = .configBXPAccFilterStatus
        case "0458":
            // 配置BeaconX Pro-TH设备过滤开关
            operationID = .configBXPTHFilterStatus
        case "0460":
            // 配置BXP-DeviceInfo过滤开关
            operationID = .configFilterByBXPDeviceInfoStatus
        case "0468":
            // 配置BXP-Button过滤开关
            operationID = .configFilterByBXPButtonStatus
        case "0469":
            // 配置BXP-Button类型过滤内容
            operationID = .configFilterByBXPButtonAlarmStatus
        case "0470":
            // 配置BXP-T&S TagID类型过滤开关
            operationID = .configFilterByBXPTagIDStatus
        case "0471":
            // 配置BXP-T&S TagID类型精准过滤Tag-ID开关
            operationID = .configPreciseMatchTagIDStatus
        case "0472":
            // 配置BXP-T&S TagID类型反向过滤Tag-ID开关
            operationID = .configReverseFilterTagIDStatus
        case "0473":
            // 配置BXP-T&S TagID过滤规则
            operationID = .configFilterBXPTagIDList
        case "0478":
            // 配置BXP-TOF设备过滤开关
            operationID = .configFilterByTofStatus
        case "0479":
            // 配置BXP-TOF设备过滤开关
            operationID = .configFilterBXPTofList
        case "0480":
            // 配置PIR设备过滤开关
            operationID = .configFilterByPirStatus
        case "0481":
            // 配置PIR设备过滤sensor_detection_status
            operationID = .configFilterByPirDetectionStatus
        case "0482":
            // 配置PIR设备过滤sensor_sensitivity
            operationID = .configFilterByPirSensorSensitivity
        case "0483":
            // 配置PIR设备过滤door_status
            operationID = .configFilterByPirDoorStatus
        case "0484":
            // 配置PIR设备过滤delay_response_status
            operationID = .configFilterByPirDelayResponseStatus
        case "0485":
            // 配置PIR设备Major过滤范围
            operationID = .configFilterByPirMajor
        case "0486":
            // 配置PIR设备Minor过滤范围
            operationID = .configFilterByPirMinor
        case "04f8":
            // 配置Other过滤关系开关
            operationID = .configFilterByOtherStatus
        case "04f9":
            // 配置Other过滤条件逻辑关系
            operationID = .configFilterByOtherRelationship
        case "04fa":
            // 配置Other过滤条件列表
            operationID = .configFilterByOtherConditions
        case "0501":
            // 配置LoRaWAN频段
            operationID = .configRegion
        case "0502":
            // 配置LoRaWAN入网类型
            operationID = .configModem
        case "0503":
            // 配置LoRaWAN DEVEUI
            operationID = .configDEVEUI
        case "0504":
            // 配置LoRaWAN APPEUI
            operationID = .configAPPEUI
        case "0505":
            // 配置LoRaWAN APPKEY
            operationID = .configAPPKEY
        case "0506":
            // 配置LoRaWAN DEVADDR
            operationID = .configDEVADDR
        case "0507":
            // 配置LoRaWAN APPSKEY
            operationID = .configAPPSKEY
        case "0508":
            // 配置LoRaWAN nwkSkey
            operationID = .configNWKSKEY
        case "050a":
            // 配置ADR_ACK_LIMIT
            operationID = .configLorawanADRACKLimit
        case "050b":
            // 配置ADR_ACK_DELAY
            operationID = .configLorawanADRACKDelay
        case "0520":
            // 配置LoRaWAN CH
            operationID = .configCHValue
        case "0521":
            // 配置LoRaWAN DR
            operationID = .configDRValue
        case "0522":
            // 配置LoRaWAN 数据发送策略
            operationID = .configUplinkStrategy
        case "0523":
            // 配置LoRaWAN duty cycle
            operationID = .configDutyCycleStatus
        case "0540":
            // 配置LoRaWAN devtime指令同步间隔
            operationID = .configTimeSyncInterval
        case "0541":
            // 配置LoRaWAN LinkCheckReq指令间隔
            operationID = .configNetworkCheckInterval
        case "0550":
            // 配置设备信息包上行配置
            operationID = .configDeviceInfoPayload
        case "0551":
            // 配置心跳包上行配置
            operationID = .configHeartbeatPayload
        case "0552":
            // 配置低电包上行配置
            operationID = .configLowPowerPayload
        case "0554":
            // 配置事件信息包上行配置
            operationID = .configEventPayloadWithMessageType
        case "0555":
            // 配置定位包上行配置
            operationID = .configPositioningPayload
        case "0557":
            // 配置震动检测包上行配置
            operationID = .configShockPayload
        case "0558":
            // 配置闲置检测包上行配置
            operationID = .configManDownDetectionPayload
        case "055b":
            // 配置GPS极限定位包上行配置
            operationID = .configGPSLimitPayload
        case "0600":
            // 配置下行请求定位策略
            operationID = .configDownlinkPositioningStrategyy
        case "0610":
            // 配置震动检测使能
            operationID = .configShockDetectionStatus
        case "0611":
            // 配置震动检测阈值
            operationID = .configShockThresholds
        case "0612":
            // 配置震动上发间隔
            operationID = .configShockDetectionReportInterval
        case "0613":
            // 配置震动次数判断间隔
            operationID = .configShockTimeout
        case "0640":
            // 配置光照监测开关
            operationID = .configLightMonitorNotifyStatus
        case "0641":
            // 配置光照数据采样间隔
            operationID = .configLightDataSampleRateInterval
        case "0642":
            // 配置光照阈值
            operationID = .configLightThreshold
        case "0650":
            // 配置温度监测开关
            operationID = .configTemperatureMonitorNotifyStatus
        case "0651":
            // 配置温度数据采样间隔
            operationID = .configTemperatureDataSampleRateInterval
        case "0652":
            // 配置温度阈值
            operationID = .configTemperatureThreshold
        case "0660":
            // 配置报警类型选择
            operationID = .configAlarmType
        case "0661":
            // 配置退出报警按键
            operationID = .configExitAlarmTypeTime
        case "0662":
            // 配置Alert报警触发按键模式
            operationID = .configAlertAlarmTriggerMode
        case "0663":
            // 配置Alert报警定位策略
            operationID = .configAlertAlarmPositioningStrategy
        case "0664":
            // 配置Alert报警事件通知
            operationID = .configAlertAlarmNotifyEvent
        case "0665":
            // 配置SOS报警触发按键模式
            operationID = .configSosAlarmTriggerMode
        case "0666":
            // 配置SOS报警定位策略
            operationID = .configSosAlarmPositioningStrategy
        case "0667":
            // 配置SOS报警定位数据上报间隔
            operationID = .configSosAlarmReportInterval
        case "0668":
            // 配置SOS报警事件通知
            operationID = .configSosAlarmNotifyEvent
        case "0670":
            // 配置闲置功能使能
            operationID = .configManDownDetectionStatus
        case "0671":
            // 配置Man Down检测超时时间
            operationID = .configManDownDetectionTimeout
        case "0672":
            // 配置Man Down定位策略
            operationID = .configManDownPositioningStrategyy
        case "0673":
            // Man Down的定位数据上报间隔
            operationID = .configManDownDetectionReportInterval
        case "0801":
            // 配置GPS极限上传开关
            operationID = .configGpsLimitUploadStatus
        case "0808":
            // 配置室外蓝牙定位上报间隔
            operationID = .configOutdoorBLEReportInterval
        case "0809":
            // 配置室外GPS定位上报间隔
            operationID = .configOutdoorGPSReportInterval
        case "0820":
            // 配置蓝牙定位机制
            operationID = .configBluetoothFixMechanism
        case "0821":
            // 配置蓝牙定位超时时间
            operationID = .configBlePositioningTimeout
        case "0822":
            // 配置蓝牙定位mac数量
            operationID = .configBlePositioningNumberOfMac
        case "0823":
            // 配置蓝牙beacon电压上报开关
            operationID = .configBeaconVoltageReportInBleFixStatus
        case "0830":
            // 配置GPS定位超时时间
            operationID = .configGPSFixPositioningTimeout
        case "0831":
            // 配置GPS定位PDOP
            operationID = .configGPSFixPDOP
        default:
            break
        }
        return dataParserGetDataSuccess(["success": success], operationID)
    }

    // MARK: - Private method

    /// 有符号十六进制字符串转十进制字符串（对应 OC `signedHexTurnString:`）
    private static func signedHexTurnString(_ content: String) -> String {
        String(MKSwiftBleSDKAdopter.signedHexTurnToInt(content))
    }

    /// 取十六进制字符串指定位置的子串（对应 OC `substringWithRange:`），越界返回空字符串
    private static func hexSubstring(_ content: String, _ location: Int, _ length: Int) -> String {
        guard location >= 0, length >= 0, location + length <= content.count else {
            return ""
        }
        let start = content.index(content.startIndex, offsetBy: location)
        let end = content.index(start, offsetBy: length)
        return String(content[start..<end])
    }

    /// 整个十六进制字符串转十进制字符串（对应 OC `getDecimalStringWithHex:range:`）
    private static func decimalString(_ content: String) -> String {
        MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                     range: NSRange(location: 0, length: content.count))
    }

    /// 指定范围的十六进制字符串转十进制字符串
    private static func decimalString(_ content: String, _ location: Int, _ length: Int) -> String {
        MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                     range: NSRange(location: location, length: length))
    }

    /// Data 转 UTF8 字符串（对应 OC `initWithData:encoding:`）
    private static func utf8String(_ data: Data, offset: Int = 0) -> String {
        guard offset >= 0, offset <= data.count else {
            return ""
        }
        let subData = data.subdata(in: offset..<data.count)
        guard let string = String(data: subData, encoding: .utf8), !string.isEmpty else {
            return ""
        }
        return string
    }

    /// 组装最终返回结果（对应 OC `dataParserGetDataSuccess:operationID:`）
    private static func dataParserGetDataSuccess(_ returnData: [String: Any],
                                                 _ operationID: MKCTSwiftTaskOperationID) -> [String: Any] {
        if returnData.isEmpty {
            return [:]
        }
        return [
            "returnData": returnData,
            "operationID": operationID.rawValue,
        ]
    }
}
