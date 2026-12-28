//
//  MKCTSwiftCentralManager+BLE.swift
//  MKLoRaWANCTSwiftSDK
//
//  Created by aa on 2026/12/23.
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

// MARK: - MKSwiftBleScanProtocol
extension MKCTSwiftCentralManager {

    public func centralManagerDiscoverPeripheral(_ peripheral: CBPeripheral,
                                                 advertisementData: MKBleAdvInfo) {
        let dataModel = parseModel(with: advertisementData, peripheral: peripheral)
        guard !dataModel.isEmpty else {
            return
        }
        if Thread.isMainThread {
            delegate?.mk_ct_receiveDevice(dataModel)
        } else {
            DispatchQueue.main.async { [weak self] in
                self?.delegate?.mk_ct_receiveDevice(dataModel)
            }
        }
    }

    public func centralManagerStartScan() {
        logToLocal("开始扫描")
        delegate?.mk_ct_startScan()
    }

    public func centralManagerStopScan() {
        logToLocal("停止扫描")
        delegate?.mk_ct_stopScan()
    }

    private func parseModel(with advertisementData: MKBleAdvInfo,
                            peripheral: CBPeripheral) -> [String: Any] {
        guard advertisementData.rssi.intValue != 127 else {
            return [:]
        }
        let serviceDataDic = advertisementData.serviceData
        let manuData1 = serviceDataDic?[CBUUID(string: "AA15")]
        let manuData2 = serviceDataDic?[CBUUID(string: "BB10")]
        if manuData1?.count != 12 && manuData2?.count != 12 {
            return [:]
        }
        guard let manufacturerData = manuData1 ?? manuData2 else {
            return [:]
        }
        let content = MKSwiftBleSDKAdopter.hexStringFromData(manufacturerData)
        let hex = content as NSString
        guard hex.length >= 24 else {
            return [:]
        }
        var index = 0

        let deviceType = hex.substring(with: NSRange(location: index, length: 2))
        index += 2

        let tempMac = hex.substring(with: NSRange(location: index, length: 12)).uppercased() as NSString
        let macAddress = String(format: "%@:%@:%@:%@:%@:%@",
                                tempMac.substring(with: NSRange(location: 0, length: 2)),
                                tempMac.substring(with: NSRange(location: 2, length: 2)),
                                tempMac.substring(with: NSRange(location: 4, length: 2)),
                                tempMac.substring(with: NSRange(location: 6, length: 2)),
                                tempMac.substring(with: NSRange(location: 8, length: 2)),
                                tempMac.substring(with: NSRange(location: 10, length: 2)))
        index += 12

        let batteryPercent = MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                                          range: NSRange(location: index, length: 2))
        index += 2

        let voltage = MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                                   range: NSRange(location: index, length: 4))
        index += 4

        let binary = MKSwiftBleSDKAdopter.binaryByhex(hex.substring(with: NSRange(location: index, length: 2))) as NSString
        guard binary.length == 8 else {
            return [:]
        }
        let needPassword = binary.substring(with: NSRange(location: 0, length: 1)) == "1"
        let tempWorkBynary = "0" + binary.substring(from: 1)
        let tempWork = MKSwiftBleSDKAdopter.getHexByBinary(tempWorkBynary)
        let workMode = MKSwiftBleSDKAdopter.getDecimalStringWithHex(tempWork,
                                                                    range: NSRange(location: 0, length: tempWork.count))
        index += 2

        let assistanceBinary = MKSwiftBleSDKAdopter.binaryByhex(hex.substring(with: NSRange(location: index, length: 2))) as NSString
        guard assistanceBinary.length == 8 else {
            return [:]
        }

        let lightOverThreshold = assistanceBinary.substring(with: NSRange(location: 1, length: 1)) == "1"
        let highTemperatureOverThreshold = assistanceBinary.substring(with: NSRange(location: 2, length: 1)) == "1"
        let lowTemperatureBelowThreshold = assistanceBinary.substring(with: NSRange(location: 3, length: 1)) == "1"
        let alarm = assistanceBinary.substring(with: NSRange(location: 4, length: 1)) == "1"
        let manDown = assistanceBinary.substring(with: NSRange(location: 5, length: 1)) == "1"
        let vibrate = assistanceBinary.substring(with: NSRange(location: 6, length: 1)) == "1"
        let downLink = assistanceBinary.substring(with: NSRange(location: 7, length: 1)) == "1"

        logToLocal("扫描到设备:" + content)

        var model: [String: Any] = [
            "rssi": advertisementData.rssi,
            "peripheral": peripheral,
            "deviceName": advertisementData.localName ?? "",
            "txPower": advertisementData.txPowerLevel ?? "",
            "deviceType": deviceType,
            "batteryPercent": batteryPercent,
            "voltage": voltage,
            "macAddress": macAddress,
            "needPassword": needPassword,
            "workMode": workMode,
            "lightOverThreshold": lightOverThreshold,
            "highTemperatureOverThreshold": highTemperatureOverThreshold,
            "lowTemperatureBelowThreshold": lowTemperatureBelowThreshold,
            "alarm": alarm,
            "manDown": manDown,
            "vibrate": vibrate,
            "downLink": downLink,
        ]
        if let connectable = advertisementData.isConnectable {
            model["connectable"] = connectable
        }
        return model
    }
}

// MARK: - MKSwiftBleCentralManagerStateProtocol
extension MKCTSwiftCentralManager {

    public func centralManagerStateChanged(_ state: MKSwiftCentralManagerState) {
        logToLocal("蓝牙中心改变:\(state == .enable ? 1 : 0)")
        NotificationCenter.default.post(name: .mk_ct_centralManagerStateChangedNotification, object: nil)
    }

    public func peripheralConnectStateChanged(_ state: MKSwiftPeripheralConnectState) {
        // 连接成功的判断必须是发送密码成功之后
        switch state {
        case .unknown:
            connectStatus = .unknow
        case .connecting:
            connectStatus = .connecting
        case .connectedFailed:
            connectStatus = .connectedFailed
        case .disconnect:
            connectStatus = .disconnect
        case .connected:
            break
        }
        logToLocal("连接状态发生改变:\(connectStatus.rawValue)")
        NotificationCenter.default.post(name: .mk_ct_peripheralConnectStateChangedNotification, object: nil)
    }
}

// MARK: - 数据收发回调
extension MKCTSwiftCentralManager {

    public func peripheral(_ peripheral: CBPeripheral,
                           didUpdateValueFor characteristic: CBCharacteristic,
                           error: Error?) {
        if error != nil {
            logToLocal("+++++++++++++++++接收数据出错")
            return
        }
        guard let value = characteristic.value else { return }
        if characteristic.uuid != CBUUID(string: "AA05") {
            // 非日志
            saveToLogData(MKSwiftBleSDKAdopter.hexStringFromData(value), appToDevice: false)
        }
        if characteristic.uuid == CBUUID(string: "AA01") {
            // 引起设备断开连接的类型
            let content = MKSwiftBleSDKAdopter.hexStringFromData(value) as NSString
            guard content.length >= 12 else { return }
            NotificationCenter.default.post(name: .mk_ct_deviceDisconnectTypeNotification,
                                            object: nil,
                                            userInfo: ["type": content.substring(with: NSRange(location: 10, length: 2))])
            return
        }
        if characteristic.uuid == CBUUID(string: "AA04") {
            // 日志
            guard let content = String(data: value, encoding: .utf8), !content.isEmpty else { return }
            saveToLogData(content, appToDevice: false)
            logDelegate?.mk_ct_receiveLog(content)
            return
        }
    }

    public func peripheral(_ peripheral: CBPeripheral,
                           didWriteValueFor characteristic: CBCharacteristic,
                           error: Error?) {
        if error != nil {
            logToLocal("发送数据出错")
        }
    }
}
