//
//  MKCTSwiftSDKDataAdopter.swift
//  MKLoRaWANCTSwiftSDK
//
//  Created by aa on 2026/12/23.
//

import Foundation

import MKSwiftBleModule

/// 数据转换工具（对应 OC `MKCTSDKDataAdopter`）
public enum MKCTSwiftSDKDataAdopter {

    // MARK: - 枚举转换

    /// LoRaWAN 频段对应的指令值
    public static func lorawanRegionString(_ region: MKCTSwiftLoRaWANRegion) -> String {
        switch region {
        case .as923:
            return "00"
        case .au915:
            return "01"
        case .eu868:
            return "05"
        case .kr920:
            return "06"
        case .in865:
            return "07"
        case .us915:
            return "08"
        case .ru864:
            return "09"
        case .as923_1:
            return "0a"
        case .as923_2:
            return "0b"
        case .as923_3:
            return "0c"
        case .as923_4:
            return "0d"
        }
    }

    /// 蓝牙发射功率对应的指令值
    public static func fetchTxPower(_ txPower: MKCTSwiftTxPower) -> String {
        switch txPower {
        case .four4dBm:
            return "04"
        case .three3dBm:
            return "03"
        case .zero0dBm:
            return "00"
        case .neg4dBm:
            return "fc"
        case .neg8dBm:
            return "f8"
        case .neg12dBm:
            return "f4"
        case .neg16dBm:
            return "f0"
        case .neg20dBm:
            return "ec"
        case .neg40dBm:
            return "d8"
        }
    }

    /// 蓝牙发射功率指令值对应的文案
    public static func fetchTxPowerValueString(_ content: String) -> String {
        switch content {
        case "04":
            return "4dBm"
        case "03":
            return "3dBm"
        case "00":
            return "0dBm"
        case "fc":
            return "-4dBm"
        case "f8":
            return "-8dBm"
        case "f4":
            return "-12dBm"
        case "f0":
            return "-16dBm"
        case "ec":
            return "-20dBm"
        case "d8":
            return "-40dBm"
        default:
            return "0dBm"
        }
    }

    /// 数据格式对应的指令值
    public static func fetchDataFormatString(_ dataType: MKCTSwiftDataFormat) -> String {
        switch dataType {
        case .das:
            return "00"
        case .customer:
            return "01"
        }
    }

    // MARK: - 数据解析

    /// 解析 MAC / TagID / MFG code 过滤列表
    public static func parseFilterMacList(_ content: String) -> [String] {
        if content.isEmpty || content.count < 4 {
            return []
        }
        var index = 0
        var dataList: [String] = []
        for _ in 0..<content.count {
            if index >= content.count {
                break
            }
            let subLen = MKSwiftBleSDKAdopter.getDecimalWithHex(content,
                                                                 range: NSRange(location: index, length: 2))
            index += 2
            if content.count < (index + subLen * 2) {
                break
            }
            let subContent = substring(content, index, subLen * 2)
            index += subLen * 2
            dataList.append(subContent)
        }
        return dataList
    }

    /// 解析 Adv Name 过滤列表
    public static func parseFilterAdvNameList(_ contentList: [Data]) -> [String] {
        if contentList.isEmpty {
            return []
        }
        var contentData = Data()
        for tempData in contentList {
            contentData.append(tempData)
        }
        if contentData.isEmpty {
            return []
        }
        var index = 0
        var advNameList: [String] = []
        for _ in 0..<contentData.count {
            if index >= contentData.count {
                break
            }
            let lenData = contentData.subdata(in: index..<(index + 1))
            let lenString = MKSwiftBleSDKAdopter.hexStringFromData(lenData)
            let subLen = MKSwiftBleSDKAdopter.getDecimalWithHex(lenString,
                                                                 range: NSRange(location: 0, length: lenString.count))
            if index + 1 + subLen > contentData.count {
                break
            }
            let subData = contentData.subdata(in: (index + 1)..<(index + 1 + subLen))
            let advName = String(data: subData, encoding: .utf8)
            if let advName = advName, !advName.isEmpty {
                advNameList.append(advName)
            }
            index += (subLen + 1)
        }
        return advNameList
    }

    /// 解析 URL 过滤内容
    public static func parseFilterUrlContent(_ contentList: [Data]) -> String {
        if contentList.isEmpty {
            return ""
        }
        var contentData = Data()
        for tempData in contentList {
            contentData.append(tempData)
        }
        if contentData.isEmpty {
            return ""
        }
        guard let url = String(data: contentData, encoding: .utf8), !url.isEmpty else {
            return ""
        }
        return url
    }

    /// Other 过滤条件的逻辑关系转换
    public static func parseOtherRelationship(_ other: String) -> String {
        if other.isEmpty {
            return "0"
        }
        if other == "00" {
            // A
            return "0"
        }
        if other == "01" {
            // A&B
            return "1"
        }
        if other == "02" {
            // A|B
            return "2"
        }
        if other == "03" {
            // A & B & C
            return "3"
        }
        if other == "04" {
            // (A & B) | C
            return "4"
        }
        if other == "05" {
            // A | B | C
            return "5"
        }
        return "0"
    }

    /// 解析 Other 过滤条件列表
    public static func parseOtherFilterConditionList(_ content: String) -> [[String: Any]] {
        if content.isEmpty || content.count < 4 {
            return []
        }
        var index = 0
        var dataList: [[String: Any]] = []
        for _ in 0..<content.count {
            if index >= content.count {
                break
            }
            let subLen = MKSwiftBleSDKAdopter.getDecimalWithHex(content,
                                                                 range: NSRange(location: index, length: 2))
            index += 2
            if content.count < (index + subLen * 2) {
                break
            }
            let subContent = substring(content, index, subLen * 2)
            if subContent.count < 6 {
                break
            }
            let type = substring(subContent, 0, 2)
            let start = MKSwiftBleSDKAdopter.getDecimalStringWithHex(subContent,
                                                                     range: NSRange(location: 2, length: 2))
            let end = MKSwiftBleSDKAdopter.getDecimalStringWithHex(subContent,
                                                                   range: NSRange(location: 4, length: 2))
            let data = String(subContent.dropFirst(6))

            let dataDic: [String: Any] = [
                "type": type,
                "start": start,
                "end": end,
                "data": data,
            ]

            index += subLen * 2
            dataList.append(dataDic)
        }
        return dataList
    }

    /// Other 过滤条件的逻辑关系对应的指令值
    public static func parseOtherRelationshipToCmd(_ relationship: MKCTSwiftFilterByOther) -> String {
        switch relationship {
        case .a:
            return "00"
        case .ab:
            return "01"
        case .aOrB:
            return "02"
        case .abc:
            return "03"
        case .abOrC:
            return "04"
        case .aOrBOrC:
            return "05"
        }
    }

    /// 校验 Other 过滤条件
    public static func isConfirmRawFilterProtocol(_ filterProtocol: MKCTSwiftBLEFilterRawDataProtocol) -> Bool {
        if filterProtocol.dataType.isEmpty {
            // 新需求，DataType 为空等同于 00
            filterProtocol.dataType = "00"
        }
        if filterProtocol.dataType == "00" {
            filterProtocol.minIndex = 0
            filterProtocol.maxIndex = 0
        }
        if filterProtocol.dataType.isEmpty || filterProtocol.dataType.count != 2
            || !MKSwiftBleSDKAdopter.checkHexCharacter(filterProtocol.dataType) {
            return false
        }
        if filterProtocol.minIndex == 0 && filterProtocol.maxIndex == 0 {
            if filterProtocol.rawData.isEmpty || filterProtocol.rawData.count > 58
                || !MKSwiftBleSDKAdopter.checkHexCharacter(filterProtocol.rawData)
                || (filterProtocol.rawData.count % 2 != 0) {
                return false
            }
            return true
        }
        if filterProtocol.minIndex < 0 || filterProtocol.minIndex > 29
            || filterProtocol.maxIndex < 0 || filterProtocol.maxIndex > 29 {
            return false
        }
        if filterProtocol.minIndex == 0 && filterProtocol.maxIndex != 0 {
            return false
        }
        if filterProtocol.maxIndex < filterProtocol.minIndex {
            return false
        }
        if filterProtocol.rawData.isEmpty || filterProtocol.rawData.count > 58
            || !MKSwiftBleSDKAdopter.checkHexCharacter(filterProtocol.rawData) {
            return false
        }
        let totalLen = (filterProtocol.maxIndex - filterProtocol.minIndex + 1) * 2
        if filterProtocol.rawData.count != totalLen {
            return false
        }
        return true
    }

    /// 工作模式对应的指令值
    public static func fetchDeviceModeValue(_ deviceMode: MKCTSwiftDeviceMode) -> String {
        switch deviceMode {
        case .standbyMode:
            return "00"
        case .periodicMode:
            return "01"
        case .timingMode:
            return "02"
        case .motionMode:
            return "03"
        case .timeSegmentedMode:
            return "04"
        }
    }

    /// 定位策略对应的指令值
    public static func fetchPositioningStrategyCommand(_ strategy: MKCTSwiftPositioningStrategy) -> String {
        switch strategy {
        case .ble:
            return "00"
        case .gps:
            return "01"
        case .bleAndGps_1:
            return "02"
        case .bleAndGps_2:
            return "03"
        case .bleAndGps_3:
            return "04"
        }
    }

    /// 定时模式上报时间点指令内容
    public static func fetchTimingModeReportingTimePoint(_ dataList: [MKCTSwiftTimingModeReportingTimePointProtocol]) -> String {
        if dataList.count > 10 {
            return ""
        }
        if dataList.isEmpty {
            return "00"
        }
        let len = MKSwiftBleSDKAdopter.fetchHexValue(UInt(2 * dataList.count), byteLen: 1)
        var resultString = len
        for data in dataList {
            if data.hour < 0 || data.hour > 23 || data.minuteGear < 0 || data.minuteGear > 3 {
                return ""
            }
            let timeValue: Int
            if data.hour == 0 && data.minuteGear == 0 {
                timeValue = 1440
            } else {
                timeValue = 60 * data.hour + 15 * data.minuteGear
            }
            let timeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeValue), byteLen: 2)
            resultString += timeString
        }
        return resultString
    }

    /// 时间段模式的时间段设置指令内容
    public static func fetchimeSegmentedModeTimePeriodSetting(_ dataList: [MKCTSwiftTimeSegmentedModeTimePeriodSettingProtocol]) -> String {
        if dataList.count > 3 {
            return ""
        }
        if dataList.isEmpty {
            return "00"
        }
        let len = MKSwiftBleSDKAdopter.fetchHexValue(UInt(8 * dataList.count), byteLen: 1)
        var resultString = len

        for (i, data) in dataList.enumerated() {
            if data.startHour < 0 || data.startHour > 24 || data.startMinuteGear < 0 || data.startMinuteGear > 59 {
                return ""
            }
            if data.endHour < 0 || data.endHour > 24 || data.endMinuteGear < 0 || data.endMinuteGear > 59 {
                return ""
            }
            if data.interval < 30 || data.interval > 86400 {
                return ""
            }
            let startTimeValue: Int
            if data.startHour == 0 && data.startMinuteGear == 0 {
                startTimeValue = 0
            } else if data.startHour == 24 && data.startMinuteGear == 0 {
                startTimeValue = 1440
            } else {
                startTimeValue = 60 * data.startHour + data.startMinuteGear
            }
            let endTimeValue: Int
            if data.endHour == 0 && data.endMinuteGear == 0 {
                endTimeValue = 0
            } else if data.endHour == 24 && data.endMinuteGear == 0 {
                endTimeValue = 1440
            } else {
                endTimeValue = 60 * data.endHour + data.endMinuteGear
            }
            if startTimeValue > endTimeValue {
                return ""
            }

            if i > 0 {
                let previousData = dataList[i - 1]
                let preEndTimeValue: Int
                if previousData.endHour == 0 && previousData.endMinuteGear == 0 {
                    preEndTimeValue = 0
                } else if previousData.endHour == 24 && previousData.endMinuteGear == 0 {
                    preEndTimeValue = 1440
                } else {
                    preEndTimeValue = 60 * previousData.endHour + previousData.endMinuteGear
                }

                if startTimeValue < preEndTimeValue {
                    return ""
                }
            }

            let startTimeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(startTimeValue), byteLen: 2)
            let endTimeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(endTimeValue), byteLen: 2)
            let intervalString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(data.interval), byteLen: 4)
            let timeString = startTimeString + endTimeString + intervalString
            resultString += timeString
        }
        return resultString
    }

    /// 解析定时模式上报时间点
    public static func parseTimingModeReportingTimePoint(_ content: String) -> [[String: Any]] {
        if content.isEmpty || content.count < 4 {
            return []
        }
        if content == "00" {
            return []
        }
        let totalByte = content.count / 4
        var tempList: [[String: Any]] = []

        for i in 0..<totalByte {
            let tempString = substring(content, i * 4, 4)
            let tempValue = MKSwiftBleSDKAdopter.getDecimalWithHex(tempString,
                                                                  range: NSRange(location: 0, length: tempString.count))
            var hour = 0
            var minuteGear = 0
            if tempValue < 1440 {
                // minuteGear:0(00分) 1(15分) 2(30分) 3(45分)
                hour = tempValue / 60
                minuteGear = (tempValue % 60) / 15
            }
            tempList.append([
                "hour": hour,
                "minuteGear": minuteGear,
            ])
        }

        return tempList
    }

    /// 解析时间段模式的时间段设置
    public static func parseTimeSegmentedModeTimePeriodSetting(_ content: String) -> [[String: Any]] {
        if content.isEmpty || content.count < 16 {
            return []
        }
        if content == "00" {
            return []
        }
        let totalByte = content.count / 16
        var tempList: [[String: Any]] = []

        for i in 0..<totalByte {
            let tempString = substring(content, i * 16, 16)

            let startTempValue = MKSwiftBleSDKAdopter.getDecimalWithHex(tempString,
                                                                       range: NSRange(location: 0, length: 4))
            var startHour = 0
            var startMinuteGear = 0
            if startTempValue < 1440 {
                startHour = startTempValue / 60
                startMinuteGear = startTempValue % 60
            } else if startTempValue == 1440 {
                startHour = 24
                startMinuteGear = 0
            }

            let endTempValue = MKSwiftBleSDKAdopter.getDecimalWithHex(tempString,
                                                                     range: NSRange(location: 4, length: 4))
            var endHour = 0
            var endMinuteGear = 0
            if endTempValue < 1440 {
                endHour = endTempValue / 60
                endMinuteGear = endTempValue % 60
            } else if endTempValue == 1440 {
                endHour = 24
                endMinuteGear = 0
            }

            let interval = MKSwiftBleSDKAdopter.getDecimalStringWithHex(tempString,
                                                                       range: NSRange(location: 8, length: 8))

            tempList.append([
                "startHour": startHour,
                "startMinuteGear": startMinuteGear,
                "endHour": endHour,
                "endMinuteGear": endMinuteGear,
                "reportInterval": interval,
            ])
        }

        return tempList
    }

    /// 解析指示灯开关状态
    public static func fetchIndicatorSettings(_ content: String) -> [String: Any] {
        guard content.count >= 4 else {
            return [:]
        }
        let highBinary = MKSwiftBleSDKAdopter.binaryByhex(substring(content, 0, 2))
        guard highBinary.count == 8 else {
            return [:]
        }
        let broadcast = substring(highBinary, 6, 1) == "1"
        let lowPower = substring(highBinary, 7, 1) == "1"

        let lowBinary = MKSwiftBleSDKAdopter.binaryByhex(substring(content, 2, 2))
        guard lowBinary.count == 8 else {
            return [:]
        }
        let charging = substring(lowBinary, 0, 1) == "1"
        let fullCharge = substring(lowBinary, 1, 1) == "1"
        let networkCheck = substring(lowBinary, 2, 1) == "1"
        let failToFix = substring(lowBinary, 3, 1) == "1"
        let fixSuccessful = substring(lowBinary, 4, 1) == "1"
        let inFix = substring(lowBinary, 5, 1) == "1"
        let deviceState = substring(lowBinary, 7, 1) == "1"

        return [
            "charging": charging,
            "fullCharge": fullCharge,
            "lowPower": lowPower,
            "networkCheck": networkCheck,
            "inFix": inFix,
            "fixSuccessful": fixSuccessful,
            "failToFix": failToFix,
            "broadcast": broadcast,
            "deviceState": deviceState,
        ]
    }

    /// 指示灯开关状态指令内容
    public static func parseIndicatorSettingsCommand(_ settingsProtocol: MKCTSwiftIndicatorSettingsProtocol) -> String {
        let deviceState = (settingsProtocol.deviceState ? "1" : "0")
        let lowPower = (settingsProtocol.lowPower ? "1" : "0")
        let charging = (settingsProtocol.charging ? "1" : "0")
        let fullCharge = (settingsProtocol.fullCharge ? "1" : "0")
        let broadcast = (settingsProtocol.broadcast ? "1" : "0")
        let networkCheck = (settingsProtocol.networkCheck ? "1" : "0")
        let inFix = (settingsProtocol.inFix ? "1" : "0")
        let fixSuccessful = (settingsProtocol.fixSuccessful ? "1" : "0")
        let failToFix = (settingsProtocol.failToFix ? "1" : "0")

        let lowBinary = charging + fullCharge + networkCheck + failToFix + fixSuccessful + inFix + "1" + deviceState
        let lowByte = MKSwiftBleSDKAdopter.getHexByBinary(lowBinary)

        let hightBinary = "000000" + broadcast + lowPower
        let highByte = MKSwiftBleSDKAdopter.getHexByBinary(hightBinary)

        return highByte + lowByte
    }

    /// LoRa 定位系统对应的指令值
    public static func fetchLRPositioningSystemString(_ system: MKCTSwiftPositioningSystem) -> String {
        switch system {
        case .gps:
            return "00"
        case .beidou:
            return "01"
        case .gpsAndBeidou:
            return "02"
        }
    }

    /// 蓝牙定位机制对应的指令值
    public static func fetchBluetoothFixMechanismString(_ priority: MKCTSwiftBluetoothFixMechanism) -> String {
        switch priority {
        case .timePriority:
            return "00"
        case .rssiPriority:
            return "01"
        }
    }

    // MARK: - Private method

    /// 取指定位置的子串，越界返回空字符串
    private static func substring(_ content: String, _ location: Int, _ length: Int) -> String {
        guard location >= 0, length >= 0, location + length <= content.count else {
            return ""
        }
        let start = content.index(content.startIndex, offsetBy: location)
        let end = content.index(start, offsetBy: length)
        return String(content[start..<end])
    }
}
