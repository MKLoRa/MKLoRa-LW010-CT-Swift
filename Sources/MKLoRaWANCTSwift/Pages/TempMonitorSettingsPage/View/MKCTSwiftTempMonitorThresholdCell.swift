//
//  MKCTSwiftTempMonitorThresholdCell.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Model
public class MKCTSwiftTempMonitorThresholdCellModel {

    public var index: Int = 0

    public var msg: String = ""

    public var value: String = ""

    public init() {}
}

// MARK: - Delegate
public protocol MKCTSwiftTempMonitorThresholdCellDelegate: AnyObject {
    func ct_tempMonitorThresholdCell_valueChanged(_ index: Int, value: String)
}

// MARK: - Cell
public class MKCTSwiftTempMonitorThresholdCell: MKSwiftBaseCell {

    public weak var delegate: MKCTSwiftTempMonitorThresholdCellDelegate?

    public var dataModel: MKCTSwiftTempMonitorThresholdCellModel? {
        didSet {
            guard let dataModel = dataModel else { return }
            msgLabel.text = MKValid.safeString(dataModel.msg)
            textField.text = MKValid.safeString(dataModel.value)
            lastValidText = textField.text ?? ""
        }
    }

    /// 上一次合法的输入内容，非法输入时回退到该值
    private var lastValidText: String = ""

    // MARK: - Class method

    public class func initCellWithTableView(_ tableView: UITableView) -> MKCTSwiftTempMonitorThresholdCell {
        let identifier = "MKCTSwiftTempMonitorThresholdCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKCTSwiftTempMonitorThresholdCell {
            return cell
        }
        return MKCTSwiftTempMonitorThresholdCell(style: .default, reuseIdentifier: identifier)
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(textField)
        contentView.addSubview(unitLabel)

        textField.delegate = self
        addNotification()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - super method

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(textField.snp.left).offset(-15)
            make.centerY.equalTo(contentView.snp.centerY)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        textField.snp.remakeConstraints { make in
            make.right.equalTo(unitLabel.snp.left).offset(-5)
            make.width.equalTo(60)
            make.centerY.equalTo(contentView.snp.centerY)
            make.height.equalTo(25)
        }
        unitLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(30)
            make.centerY.equalTo(contentView.snp.centerY)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
    }

    // MARK: - note

    private func addNotification() {
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(textFieldChanged(_:)),
                                               name: UITextField.textDidChangeNotification,
                                               object: textField)
    }

    @objc private func textFieldChanged(_ note: Notification) {
        var tempString = textField.text ?? ""
        tempString = tempString.replacingOccurrences(of: " ", with: "")
        // 只输入负号时保留，方便继续输入负数
        if tempString == "-" {
            textField.text = tempString
            notifyDelegate()
            return
        }
        if !validText(tempString) {
            textField.text = MKValid.safeString(lastValidText)
            notifyDelegate()
            return
        }
        lastValidText = tempString
        textField.text = tempString
        notifyDelegate()
    }

    /// 只允许整数，且取值范围 -20~60
    private func validText(_ text: String) -> Bool {
        if !MKValid.isStringValid(text) {
            return true
        }
        let negative = text.hasPrefix("-")
        let body = negative ? String(text.dropFirst()) : text
        if !MKValid.isStringValid(body) || body.count > 2 {
            return false
        }
        for character in body {
            if character < "0" || character > "9" {
                return false
            }
        }
        let value = (Int(body) ?? 0) * (negative ? -1 : 1)
        return value >= -20 && value <= 60
    }

    private func notifyDelegate() {
        delegate?.ct_tempMonitorThresholdCell_valueChanged(dataModel?.index ?? 0, value: textField.text ?? "")
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        return label
    }()

    private lazy var textField: UITextField = {
        let textField = UITextField()
        textField.textColor = MKColor.defaultText
        textField.font = MKFont.font(15)
        textField.textAlignment = .left
        textField.placeholder = "-20~60"
        textField.layer.masksToBounds = true
        textField.layer.borderWidth = 0.5
        textField.layer.borderColor = MKColor.rgb(162, 162, 162).cgColor
        textField.layer.cornerRadius = 6
        return textField
    }()

    private lazy var unitLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .right
        label.font = MKFont.font(13)
        label.textColor = MKColor.defaultText
        label.text = "℃"
        return label
    }()
}

// MARK: - UITextFieldDelegate
extension MKCTSwiftTempMonitorThresholdCell: UITextFieldDelegate {

    public func textFieldDidEndEditing(_ textField: UITextField) {
        if textField.text == "-" {
            textField.text = ""
            lastValidText = ""
            notifyDelegate()
        }
    }
}
