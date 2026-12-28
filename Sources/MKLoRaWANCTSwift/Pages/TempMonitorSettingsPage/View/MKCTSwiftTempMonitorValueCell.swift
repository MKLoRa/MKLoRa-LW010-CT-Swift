//
//  MKCTSwiftTempMonitorValueCell.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Model
public class MKCTSwiftTempMonitorValueCellModel {

    public var temperature: String = ""

    public init() {}
}

// MARK: - Cell
public class MKCTSwiftTempMonitorValueCell: MKSwiftBaseCell {

    public var dataModel: MKCTSwiftTempMonitorValueCellModel? {
        didSet {
            guard let dataModel = dataModel else { return }
            // 顶部
            if !MKValid.isStringValid(dataModel.temperature) {
                temperatureLabel.text = ""
            } else {
                temperatureLabel.text = dataModel.temperature + "℃"
            }
        }
    }

    // MARK: - Class method

    public class func initCellWithTableView(_ tableView: UITableView) -> MKCTSwiftTempMonitorValueCell {
        let identifier = "MKCTSwiftTempMonitorValueCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKCTSwiftTempMonitorValueCell {
            return cell
        }
        return MKCTSwiftTempMonitorValueCell(style: .default, reuseIdentifier: identifier)
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(icon)
        contentView.addSubview(temperatureLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - super method

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(100)
            make.centerY.equalTo(contentView.snp.centerY)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        icon.snp.remakeConstraints { make in
            make.left.equalTo(msgLabel.snp.right).offset(15)
            make.width.equalTo(30)
            make.centerY.equalTo(contentView.snp.centerY)
            make.height.equalTo(30)
        }
        temperatureLabel.snp.remakeConstraints { make in
            make.left.equalTo(icon.snp.right).offset(15)
            make.right.equalTo(-15)
            make.centerY.equalTo(contentView.snp.centerY)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
    }

    // MARK: - getter

    private lazy var icon: UIImageView = {
        let icon = UIImageView()
        icon.image = MKCTSwiftResource.icon(name: "ct_temperatureIcon")
        return icon
    }()

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        label.text = "Temp: "
        return label
    }()

    private lazy var temperatureLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .left
        label.font = MKFont.font(13)
        label.textColor = MKColor.defaultText
        label.text = "0℃"
        return label
    }()
}
