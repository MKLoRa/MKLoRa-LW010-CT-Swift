//
//  MKCTSwiftDeviceSettingController.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// Device Settings 页（对应 OC `MKCTDeviceSettingController`）
public class MKCTSwiftDeviceSettingController: MKSwiftBaseViewController {

    private lazy var dataModel: MKCTSwiftDeviceSettingModel = MKCTSwiftDeviceSettingModel()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextButtonCellModel] = []

    private var section1List: [MKSwiftNormalTextCellModel] = []

    private var section2List: [MKSwiftTextButtonCellModel] = []

    private var section3List: [MKSwiftTextSwitchCellModel] = []

    private var section4List: [MKSwiftTextButtonCellModel] = []

    private var section5List: [MKSwiftTextFieldCellModel] = []

    private var section6List: [MKSwiftNormalTextCellModel] = []

    private var section7List: [MKSwiftNormalTextCellModel] = []

    private var section8List: [MKSwiftNormalTextCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    private var timeZoneList: [String] {
        ["UTC-12:00", "UTC-11:30", "UTC-11:00", "UTC-10:30", "UTC-10:00", "UTC-09:30",
         "UTC-09:00", "UTC-08:30", "UTC-08:00", "UTC-07:30", "UTC-07:00", "UTC-06:30",
         "UTC-06:00", "UTC-05:30", "UTC-05:00", "UTC-04:30", "UTC-04:00", "UTC-03:30",
         "UTC-03:00", "UTC-02:30", "UTC-02:00", "UTC-01:30", "UTC-01:00", "UTC-00:30",
         "UTC+00:00", "UTC+00:30", "UTC+01:00", "UTC+01:30", "UTC+02:00", "UTC+02:30",
         "UTC+03:00", "UTC+03:30", "UTC+04:00", "UTC+04:30", "UTC+05:00", "UTC+05:30",
         "UTC+06:00", "UTC+06:30", "UTC+07:00", "UTC+07:30", "UTC+08:00", "UTC+08:30",
         "UTC+09:00", "UTC+09:30", "UTC+10:00", "UTC+10:30", "UTC+11:00", "UTC+11:30",
         "UTC+12:00", "UTC+12:30", "UTC+13:00", "UTC+13:30", "UTC+14:00"]
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        loadSubViews()
        loadSectionDatas()
        readDataFromDevice()
    }

    // MARK: - super method

    public override func leftButtonMethod() {
        NotificationCenter.default.post(name: .mk_ct_popToRootViewControllerNotification, object: nil)
    }

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.updateCellStates()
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
            self.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func updateCellStates() {
        let buzzerModel = section0List[0]
        buzzerModel.dataListIndex = dataModel.buzzer

        let timeZoneModel = section2List[0]
        timeZoneModel.dataListIndex = dataModel.timeZone

        let lowPowerPayloadModel = section3List[0]
        lowPowerPayloadModel.isOn = dataModel.lowPowerPayload

        let promptModel = section4List[0]
        promptModel.dataListIndex = dataModel.prompt

        let intervalModel = section5List[0]
        intervalModel.textFieldValue = dataModel.interval

        tableView.reloadData()
        // 让 MKPickView 消失
        NotificationCenter.default.post(name: Notification.Name("mk_swift_dismissPickView"), object: nil, userInfo: nil)
    }

    // MARK: - 恢复出厂设置

    private func factoryReset() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: {})

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            guard let self = self else { return }
            self.commandFactoryReset()
        })

        let msg = "Are you sure you want to restore the factory settings?"
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.showAlert(title: "Factory Reset",
                            message: msg,
                            notificationName: "mk_ct_needDismissAlert")
    }

    private func commandFactoryReset() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKCTSwiftInterface.ct_factoryReset(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.tableView.reloadData()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()
        loadSection4Datas()
        loadSection5Datas()
        loadSection6Datas()
        loadSection7Datas()
        loadSection8Datas()

        for _ in 0 ..< 9 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "Buzzer"
        cellModel.dataList = ["No", "Alarm", "Normal"]
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Indicator Settings"
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 1
        cellModel.msg = "Current Time Zone"
        cellModel.dataList = timeZoneList
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Low-power Payload"
        section3List.append(cellModel)
    }

    private func loadSection4Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 2
        cellModel.msg = "Low-power Prompt"
        cellModel.dataList = ["10%", "20%", "30%", "40%", "50%", "60%"]
        section4List.append(cellModel)
    }

    private func loadSection5Datas() {
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 0
        cellModel.msg = "Low-power Report Interval"
        cellModel.textPlaceholder = "1~255"
        cellModel.textFieldType = .realNumberOnly
        cellModel.maxLength = 3
        cellModel.unit = "x30mins"
        section5List.append(cellModel)
    }

    private func loadSection6Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "ON/OFF Settings"
        section6List.append(cellModel)
    }

    private func loadSection7Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Device Information"
        section7List.append(cellModel)
    }

    private func loadSection8Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Factory Reset"
        section8List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Device Settings"
        rightButton.setImage(MKCTSwiftResource.icon(name: "ct_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 49))
        }
    }
}

// MARK: - UITableViewDelegate
extension MKCTSwiftDeviceSettingController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 4 || section == 5 {
            return 0
        }
        return 10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 1 && indexPath.row == 0 {
            // Indicator Settings
            let vc = MKCTSwiftIndicatorSettingsController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 6 && indexPath.row == 0 {
            // ON/OFF Settings
            let vc = MKCTSwiftOnOffSettingsController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 7 && indexPath.row == 0 {
            // Device Info
            let vc = MKLoRaSwiftDeviceInfoController()
            vc.pageProtocol = MKCTSwiftDeviceInfoModel()
            // CT 设备没有 Battery Consumption Information 入口
            vc.hideBatteryConsumption = true
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 8 && indexPath.row == 0 {
            // 恢复出厂设置
            factoryReset()
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKCTSwiftDeviceSettingController: UITableViewDataSource {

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
        if section == 5 {
            return section5List.count
        }
        if section == 6 {
            return section6List.count
        }
        if section == 7 {
            return section7List.count
        }
        if section == 8 {
            return section8List.count
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 3 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 4 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section4List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 5 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section5List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 6 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section6List[indexPath.row]
            return cell
        }
        if indexPath.section == 7 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section7List[indexPath.row]
            return cell
        }
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        cell.dataModel = section8List[indexPath.row]
        return cell
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
/// 右侧按钮点击触发的回调事件
extension MKCTSwiftDeviceSettingController: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // Buzzer
            let cellModel = section0List[0]
            cellModel.dataListIndex = dataListIndex
            dataModel.buzzer = dataListIndex
            return
        }
        if index == 1 {
            // Current Time Zone
            let cellModel = section2List[0]
            cellModel.dataListIndex = dataListIndex
            dataModel.timeZone = dataListIndex
            return
        }
        if index == 2 {
            // Low-power Prompt
            let cellModel = section4List[0]
            cellModel.dataListIndex = dataListIndex
            dataModel.prompt = dataListIndex
            return
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
extension MKCTSwiftDeviceSettingController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Low-power Payload
            let cellModel = section3List[0]
            cellModel.isOn = isOn
            dataModel.lowPowerPayload = isOn
            return
        }
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
/// textField内容发送改变时的回调事件
extension MKCTSwiftDeviceSettingController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            // Low-power Report Interval
            dataModel.interval = textValue
            let cellModel = section5List[0]
            cellModel.textFieldValue = textValue
            return
        }
    }
}
