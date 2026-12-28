//
//  MKCTSwiftBatteryInfoCell.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Model
public class MKCTSwiftBatteryInfoCellModel {

    public var msg: String = ""

    public var workTimes: String = ""

    public var advCount: String = ""

    public var axisWakeupTimes: String = ""

    public var blePostionTimes: String = ""

    public var gpsPostionTimes: String = ""

    public var loraSendCount: String = ""

    public var loraPowerConsumption: String = ""

    public var batteryPower: String = ""

    public var staticPositionCount: String = ""

    public var movePositionCount: String = ""

    public init() {}
}

// MARK: - Cell
public class MKCTSwiftBatteryInfoCell: MKSwiftBaseCell {

    public var dataModel: MKCTSwiftBatteryInfoCellModel? {
        didSet {
            updateContent()
        }
    }

    // MARK: - Class method

    public class func initCellWithTableView(_ tableView: UITableView) -> MKCTSwiftBatteryInfoCell {
        let identifier = "MKCTSwiftBatteryInfoCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKCTSwiftBatteryInfoCell {
            return cell
        }
        return MKCTSwiftBatteryInfoCell(style: .default, reuseIdentifier: identifier)
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(workTimeLabel)
        contentView.addSubview(advCountLabel)
        contentView.addSubview(axisPostionLabel)
        contentView.addSubview(blePostionLabel)
        contentView.addSubview(gpsPostionLabel)
        contentView.addSubview(loraPowerLabel)
        contentView.addSubview(loraSendCountLabel)
        contentView.addSubview(batteryPowerLabel)
        contentView.addSubview(staticCountLabel)
        contentView.addSubview(moveCountLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - super method

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(10)
            make.height.equalTo(msgLabel.font.lineHeight)
        }
        workTimeLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(msgLabel.snp.bottom).offset(10)
            make.height.equalTo(workTimeLabel.font.lineHeight)
        }
        advCountLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(workTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(advCountLabel.font.lineHeight)
        }
        axisPostionLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(advCountLabel.snp.bottom).offset(10)
            make.height.equalTo(axisPostionLabel.font.lineHeight)
        }
        blePostionLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(axisPostionLabel.snp.bottom).offset(10)
            make.height.equalTo(blePostionLabel.font.lineHeight)
        }
        gpsPostionLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(blePostionLabel.snp.bottom).offset(10)
            make.height.equalTo(gpsPostionLabel.font.lineHeight)
        }
        loraSendCountLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(gpsPostionLabel.snp.bottom).offset(10)
            make.height.equalTo(loraSendCountLabel.font.lineHeight)
        }
        loraPowerLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(loraSendCountLabel.snp.bottom).offset(10)
            make.height.equalTo(loraPowerLabel.font.lineHeight)
        }
        batteryPowerLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(loraPowerLabel.snp.bottom).offset(10)
            make.height.equalTo(batteryPowerLabel.font.lineHeight)
        }
        staticCountLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(batteryPowerLabel.snp.bottom).offset(10)
            make.height.equalTo(staticCountLabel.font.lineHeight)
        }
        moveCountLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(staticCountLabel.snp.bottom).offset(10)
            make.height.equalTo(moveCountLabel.font.lineHeight)
        }
    }

    // MARK: - Private method

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        msgLabel.text = MKValid.safeString(dataModel.msg)
        workTimeLabel.text = MKValid.safeString(dataModel.workTimes) + " s"
        advCountLabel.text = MKValid.safeString(dataModel.advCount) + " times"
        axisPostionLabel.text = MKValid.safeString(dataModel.axisWakeupTimes) + "s"
        blePostionLabel.text = MKValid.safeString(dataModel.blePostionTimes) + "s"
        gpsPostionLabel.text = MKValid.safeString(dataModel.gpsPostionTimes) + "s"
        loraPowerLabel.text = MKValid.safeString(dataModel.loraPowerConsumption) + " mAS"
        loraSendCountLabel.text = MKValid.safeString(dataModel.loraSendCount) + " times"
        batteryPowerLabel.text = String(format: "%.3f %@",
                                        Double(MKCTSwiftValue.int(dataModel.batteryPower)) * 0.001,
                                        "mAH")
        staticCountLabel.text = MKValid.safeString(dataModel.staticPositionCount) + " peices of payload 1"
        moveCountLabel.text = MKValid.safeString(dataModel.movePositionCount) + " peices of payload 2"
        setNeedsLayout()
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        return label
    }()

    private lazy var workTimeLabel = fetchValueLabel()

    private lazy var advCountLabel = fetchValueLabel()

    private lazy var axisPostionLabel = fetchValueLabel()

    private lazy var blePostionLabel = fetchValueLabel()

    private lazy var gpsPostionLabel = fetchValueLabel()

    private lazy var loraSendCountLabel = fetchValueLabel()

    private lazy var loraPowerLabel = fetchValueLabel()

    private lazy var batteryPowerLabel = fetchValueLabel()

    private lazy var staticCountLabel = fetchValueLabel()

    private lazy var moveCountLabel = fetchValueLabel()

    private func fetchValueLabel() -> UILabel {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(13)
        return label
    }
}
