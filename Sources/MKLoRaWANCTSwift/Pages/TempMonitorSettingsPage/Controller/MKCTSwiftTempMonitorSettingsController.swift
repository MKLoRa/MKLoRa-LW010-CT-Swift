//
//  MKCTSwiftTempMonitorSettingsController.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// Temperature Monitor Settings 页（对应 OC `MKCTTempMonitorSettingsController`）
public class MKCTSwiftTempMonitorSettingsController: MKSwiftBaseViewController {

    private lazy var dataModel: MKCTSwiftTempMonitorSettingsModel = MKCTSwiftTempMonitorSettingsModel()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextSwitchCellModel] = []

    private var section1List: [MKSwiftTextFieldCellModel] = []

    private var section2List: [MKCTSwiftTempMonitorValueCellModel] = []

    private var section3List: [MKSwiftTextSwitchCellModel] = []

    private var section4List: [MKCTSwiftTempMonitorThresholdCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        loadSubViews()
        loadSectionDatas()
        readDatasFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    // MARK: - interface

    private func readDatasFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.updateCellValues()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func saveDataToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        dataModel.configData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.readDatasFromDevice()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func updateCellValues() {
        let switchCellModel = section0List[0]
        switchCellModel.isOn = dataModel.isOn

        let sampleCellModel = section1List[0]
        sampleCellModel.textFieldValue = dataModel.sampleRate

        let tempMonitorValueCellModel = section2List[0]
        if dataModel.isOn {
            tempMonitorValueCellModel.temperature = dataModel.temperature
        } else {
            tempMonitorValueCellModel.temperature = ""
        }

        let tempThresholdSwitchCellModel = section3List[0]
        tempThresholdSwitchCellModel.isOn = dataModel.alarmSwitch

        let maxCellModel = section4List[0]
        maxCellModel.value = dataModel.maxThreshold

        let minCellModel = section4List[1]
        minCellModel.value = dataModel.minThreshold

        tableView.reloadData()
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()
        loadSection4Datas()

        for _ in 0 ..< 5 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Function Switch"
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 0
        cellModel.msg = "Sample Rate"
        cellModel.textPlaceholder = "1~3600"
        cellModel.textFieldType = .realNumberOnly
        cellModel.maxLength = 4
        cellModel.unit = "S"
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKCTSwiftTempMonitorValueCellModel()
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 1
        cellModel.msg = "Temp Threshold Alarm Swicth"
        cellModel.isOn = dataModel.alarmSwitch
        section3List.append(cellModel)
    }

    private func loadSection4Datas() {
        let cellModel1 = MKCTSwiftTempMonitorThresholdCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Max."
        section4List.append(cellModel1)

        let cellModel2 = MKCTSwiftTempMonitorThresholdCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Min."
        section4List.append(cellModel2)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Temperature Monitor Settings"
        setNavTitleFont(MKFont.font(13))
        rightButton.setImage(MKCTSwiftResource.icon(name: "ct_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKCTSwiftTempMonitorSettingsController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 3 {
            let cellModel = section3List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(MKScreen.width)
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 || section == 2 || section == 3 {
            return 10
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }
}

// MARK: - UITableViewDataSource
extension MKCTSwiftTempMonitorSettingsController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        if section == 1 {
            return section1List.count
        }
        if section == 2 {
            return section2List.count
        }
        if section == 3 {
            return section3List.count
        }
        if section == 4 {
            return section4List.count
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKCTSwiftTempMonitorValueCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            return cell
        }
        if indexPath.section == 3 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKCTSwiftTempMonitorThresholdCell.initCellWithTableView(tableView)
        cell.dataModel = section4List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
extension MKCTSwiftTempMonitorSettingsController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Function Switch
            dataModel.isOn = isOn
            let cellModel = section0List[0]
            cellModel.isOn = isOn
            return
        }
        if index == 1 {
            // Temp Threshold Alarm Swicth
            dataModel.alarmSwitch = isOn
            let cellModel = section3List[0]
            cellModel.isOn = isOn
            return
        }
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
/// textField内容发送改变时的回调事件
extension MKCTSwiftTempMonitorSettingsController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            // Sample Rate
            dataModel.sampleRate = textValue
            let cellModel = section1List[0]
            cellModel.textFieldValue = textValue
            return
        }
    }
}

// MARK: - MKCTSwiftTempMonitorThresholdCellDelegate
extension MKCTSwiftTempMonitorSettingsController: MKCTSwiftTempMonitorThresholdCellDelegate {

    public func ct_tempMonitorThresholdCell_valueChanged(_ index: Int, value: String) {
        if index == 0 {
            // Max.
            dataModel.maxThreshold = value
            let cellModel = section4List[0]
            cellModel.value = value
            return
        }
        if index == 1 {
            // Min.
            dataModel.minThreshold = value
            let cellModel = section4List[1]
            cellModel.value = value
            return
        }
    }
}
