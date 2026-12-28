//
//  MKCTSwiftSelftestModel.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit

import MKBaseSwiftModule

/// Selftest Interface 页数据模型（对应 OC `MKCTSelftestModel`）
public class MKCTSwiftSelftestModel: NSObject {

    /// 0:PCBA ok  1:PCBA error  2:PCBA not exist
    public var pcbaStatus: String = ""

    /// 0:success  1:error
    public var gps: String = ""

    /// 0:success  1:error
    public var acceData: String = ""

    /// All Cycles Battery Information 原始数据
    public var allInfo: [String: Any] = [:]

    private let readQueue = DispatchQueue(label: "selftestQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readPCBAStatus() {
                self.operationFailedBlock(with: "Read PCBA Status Error", block: failedBlock)
                return
            }
            if !self.readSelftestStatus() {
                self.operationFailedBlock(with: "Read Self Test Status Error", block: failedBlock)
                return
            }
            if !self.readAll() {
                self.operationFailedBlock(with: "Read All Cycle Battery Information Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readPCBAStatus() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readPCBAStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.pcbaStatus = MKCTSwiftValue.string(result?["status"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readSelftestStatus() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readSelftestStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let binary = self.binary(byHex: MKCTSwiftValue.string(result?["status"]))
            if binary.count >= 8 {
                let start = binary.index(binary.startIndex, offsetBy: 7)
                self.gps = String(binary[start])
                let accIndex = binary.index(binary.startIndex, offsetBy: 6)
                self.acceData = String(binary[accIndex])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAll() -> Bool {
        var success = false
        MKCTSwiftInterface.ct_readAllCycleBatteryInformation(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.allInfo = result ?? [:]
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func binary(byHex hex: String) -> String {
        let hexDic: [Character: String] = [
            "0": "0000", "1": "0001", "2": "0010",
            "3": "0011", "4": "0100", "5": "0101",
            "6": "0110", "7": "0111", "8": "1000",
            "9": "1001", "A": "1010", "a": "1010",
            "B": "1011", "b": "1011", "C": "1100",
            "c": "1100", "D": "1101", "d": "1101",
            "E": "1110", "e": "1110", "F": "1111",
            "f": "1111",
        ]
        var binaryString = ""
        for char in hex {
            binaryString += hexDic[char] ?? ""
        }
        return binaryString
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "selftest",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
