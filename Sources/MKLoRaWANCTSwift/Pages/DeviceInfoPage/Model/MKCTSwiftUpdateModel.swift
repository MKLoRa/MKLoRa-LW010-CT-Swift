//
//  MKCTSwiftUpdateModel.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/18.
//

import Foundation
import CoreBluetooth

import MKLoRaSwiftCommonModule

public class MKCTSwiftUpdateModel: NSObject, MKLoRaSwiftUpdatePageProtocol {

    // MARK: - MKLoRaSwiftUpdatePageProtocol

    public func mk_lora_update_useDFUWapper() -> Bool {
        true
    }

    public func mk_lora_update_peripheral() -> CBPeripheral? {
        MKCTSwiftCentralManager.shared.peripheral()
    }

    public func mk_lora_update_disconnect() {
        MKCTSwiftCentralManager.shared.disconnect()
    }

    public func mk_lora_update_startDfuNotificationName() -> String? {
        "mk_ct_startDfuProcessNotification"
    }

    public func mk_lora_update_dfuStateChangedNotificationName() -> String? {
        "mk_ct_dfuStateChangedNotification"
    }

    public func mk_lora_update_cleanUpAfterUpdate() {
        MKCTSwiftCentralManager.sharedDealloc()
        NotificationCenter.default.post(name: .mk_ct_centralDeallocNotification, object: nil)
    }
}
