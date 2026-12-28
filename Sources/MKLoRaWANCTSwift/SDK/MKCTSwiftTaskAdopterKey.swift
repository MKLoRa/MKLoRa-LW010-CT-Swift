//
//  MKCTSwiftTaskAdopterKey.swift
//  MKLoRaWANCTSwiftSDK
//
//  Created by aa on 2026/12/23.
//

import Foundation

/// 任务解析字典的 key（对应 OC `mk_ct_totalNumKey` / `mk_ct_totalIndexKey` / `mk_ct_contentKey`）
public enum MKCTSwiftTaskAdopterKey {
    /// 分帧数据总条数
    public static let totalNum = "mk_ct_totalNumKey"
    /// 分帧数据当前序号
    public static let totalIndex = "mk_ct_totalIndexKey"
    /// 分帧数据内容
    public static let content = "mk_ct_contentKey"
}
