//
//  CBPeripheral+MKCTSwiftAdd.swift
//  MKLoRaWANCTSwiftSDK
//
//  Created by aa on 2026/12/23.
//

import Foundation
@preconcurrency import CoreBluetooth

// MARK: - 关联对象 key

private var mk_ct_manufacturerKey: UInt8 = 0
private var mk_ct_seriesNumberKey: UInt8 = 0
private var mk_ct_deviceModelKey: UInt8 = 0
private var mk_ct_hardwareKey: UInt8 = 0
private var mk_ct_softwareKey: UInt8 = 0
private var mk_ct_firmwareKey: UInt8 = 0

private var mk_ct_passwordKey: UInt8 = 0
private var mk_ct_disconnectTypeKey: UInt8 = 0
private var mk_ct_customKey: UInt8 = 0
private var mk_ct_logKey: UInt8 = 0

private var mk_ct_passwordNotifySuccessKey: UInt8 = 0
private var mk_ct_disconnectTypeNotifySuccessKey: UInt8 = 0
private var mk_ct_customNotifySuccessKey: UInt8 = 0

// MARK: - CBPeripheral + CT 特征管理

public extension CBPeripheral {

    // MARK: - 系统信息特征（R）

    /// 厂商信息
    var mk_ct_manufacturer: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ct_manufacturerKey) as? CBCharacteristic
    }

    /// 产品型号
    var mk_ct_deviceModel: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ct_deviceModelKey) as? CBCharacteristic
    }

    /// 序列号
    var mk_ct_seriesNumber: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ct_seriesNumberKey) as? CBCharacteristic
    }

    /// 硬件版本
    var mk_ct_hardware: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ct_hardwareKey) as? CBCharacteristic
    }

    /// 软件版本
    var mk_ct_software: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ct_softwareKey) as? CBCharacteristic
    }

    /// 固件版本
    var mk_ct_firmware: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ct_firmwareKey) as? CBCharacteristic
    }

    // MARK: - 自定义特征

    /// 密码特征（W/N）
    var mk_ct_password: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ct_passwordKey) as? CBCharacteristic
    }

    /// 设备断开连接类型（N）
    var mk_ct_disconnectType: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ct_disconnectTypeKey) as? CBCharacteristic
    }

    /// 自定义数据（W/N）
    var mk_ct_custom: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ct_customKey) as? CBCharacteristic
    }

    /// 日志特征（N）
    var mk_ct_log: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ct_logKey) as? CBCharacteristic
    }

    // MARK: - 特征更新

    /// 发现服务后，更新对应服务下的特征
    func mk_ct_updateCharacter(with service: CBService) {
        guard let characteristicList = service.characteristics else { return }
        if service.uuid == CBUUID(string: "180A") {
            // 设备信息
            for characteristic in characteristicList {
                switch characteristic.uuid {
                case CBUUID(string: "2A24"):
                    objc_setAssociatedObject(self, &mk_ct_deviceModelKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A25"):
                    objc_setAssociatedObject(self, &mk_ct_seriesNumberKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A26"):
                    objc_setAssociatedObject(self, &mk_ct_firmwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A27"):
                    objc_setAssociatedObject(self, &mk_ct_hardwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A28"):
                    objc_setAssociatedObject(self, &mk_ct_softwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A29"):
                    objc_setAssociatedObject(self, &mk_ct_manufacturerKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                default:
                    break
                }
            }
            return
        }
        if service.uuid == CBUUID(string: "AA00") {
            // 自定义
            for characteristic in characteristicList {
                switch characteristic.uuid {
                case CBUUID(string: "AA00"):
                    objc_setAssociatedObject(self, &mk_ct_passwordKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA01"):
                    objc_setAssociatedObject(self, &mk_ct_disconnectTypeKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA02"):
                    objc_setAssociatedObject(self, &mk_ct_customKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA04"):
                    objc_setAssociatedObject(self, &mk_ct_logKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                default:
                    break
                }
            }
            return
        }
    }

    /// 监听通知成功的回调
    func mk_ct_updateCurrentNotifySuccess(_ characteristic: CBCharacteristic) {
        switch characteristic.uuid {
        case CBUUID(string: "AA00"):
            objc_setAssociatedObject(self, &mk_ct_passwordNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case CBUUID(string: "AA01"):
            objc_setAssociatedObject(self, &mk_ct_disconnectTypeNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case CBUUID(string: "AA02"):
            objc_setAssociatedObject(self, &mk_ct_customNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        default:
            break
        }
    }

    /// 是否已经可以正常通信
    func mk_ct_connectSuccess() -> Bool {
        let passwordSuccess = (objc_getAssociatedObject(self, &mk_ct_passwordNotifySuccessKey) as? Bool) ?? false
        let disconnectTypeSuccess = (objc_getAssociatedObject(self, &mk_ct_disconnectTypeNotifySuccessKey) as? Bool) ?? false
        let customSuccess = (objc_getAssociatedObject(self, &mk_ct_customNotifySuccessKey) as? Bool) ?? false
        guard customSuccess, passwordSuccess, disconnectTypeSuccess else {
            return false
        }
        guard mk_ct_manufacturer != nil,
              mk_ct_deviceModel != nil,
              mk_ct_hardware != nil,
              mk_ct_software != nil,
              mk_ct_firmware != nil else {
            return false
        }
        guard mk_ct_password != nil,
              mk_ct_disconnectType != nil,
              mk_ct_custom != nil,
              mk_ct_log != nil else {
            return false
        }
        return true
    }

    /// 断开连接后清空缓存的特征
    func mk_ct_setNil() {
        objc_setAssociatedObject(self, &mk_ct_manufacturerKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ct_seriesNumberKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ct_deviceModelKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ct_hardwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ct_softwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ct_firmwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        objc_setAssociatedObject(self, &mk_ct_passwordKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ct_disconnectTypeKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ct_customKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ct_logKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        objc_setAssociatedObject(self, &mk_ct_passwordNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ct_disconnectTypeNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ct_customNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
}
