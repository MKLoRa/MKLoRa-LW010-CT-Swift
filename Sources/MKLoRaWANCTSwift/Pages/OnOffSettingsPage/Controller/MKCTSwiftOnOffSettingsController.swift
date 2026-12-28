//
//  MKCTSwiftOnOffSettingsController.swift
//  MKLoRaWANCTSwift
//
//  Created by aa on 2026/12/23.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// ON/OFF Settings 页（对应 OC `MKCTOnOffSettingsController`）
public class MKCTSwiftOnOffSettingsController: MKSwiftBaseViewController {

    private lazy var dataModel: MKCTSwiftOnOffSettingsModel = MKCTSwiftOnOffSettingsModel()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var dataList: [MKSwiftTextSwitchCellModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.loadSectionDatas()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func configShutDownPayload(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKCTSwiftInterface.ct_configShutdownPayloadStatus(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.dataList[0]
            cellModel.isOn = isOn
            self.dataModel.shutDownPayload = isOn
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.reloadRows(at: [IndexPath(row: 0, section: 0)], with: .none)
        })
    }

    private func configOffByButton(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKCTSwiftInterface.ct_configHallPowerOffStatus(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.dataList[1]
            cellModel.isOn = isOn
            self.dataModel.offByButton = isOn
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.reloadRows(at: [IndexPath(row: 1, section: 0)], with: .none)
        })
    }

    private func configAutoPowerOn(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKCTSwiftInterface.ct_configAutoPowerOnAfterCharging(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.dataList[3]
            cellModel.isOn = isOn
            self.dataModel.offByButton = isOn
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.reloadRows(at: [IndexPath(row: 3, section: 0)], with: .none)
        })
    }

    // MARK: - 开关机

    private func powerOff() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: { [weak self] in
            guard let self = self else { return }
            self.tableView.reloadRows(at: [IndexPath(row: 2, section: 0)], with: .none)
        })

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            guard let self = self else { return }
            self.commandPowerOff()
        })

        let msg = "Are you sure to turn off the device? Please make sure the device has a button to turn on!"
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.showAlert(title: "Warning!",
                            message: msg,
                            notificationName: "mk_bv_needDismissAlert")
    }

    private func commandPowerOff() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKCTSwiftInterface.ct_powerOff(sucBlock: {
            MKSwiftHudManager.shared.hide()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.reloadRows(at: [IndexPath(row: 2, section: 0)], with: .none)
        })
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        dataList.removeAll()

        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Shut-Down Payload"
        cellModel1.isOn = dataModel.shutDownPayload
        dataList.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 1
        cellModel2.msg = "OFF by Magnetic"
        cellModel2.isOn = dataModel.offByButton
        dataList.append(cellModel2)

        let cellModel3 = MKSwiftTextSwitchCellModel()
        cellModel3.index = 2
        cellModel3.msg = "Power Off"
        dataList.append(cellModel3)

        let cellModel4 = MKSwiftTextSwitchCellModel()
        cellModel4.index = 3
        cellModel4.msg = "Auto Power On"
        cellModel4.noteMsg = "*When the battery run out, the device will be turned on when the device is in charged."
        cellModel4.isOn = dataModel.autoPowerOn
        dataList.append(cellModel4)

        tableView.reloadData()
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "ON/OFF Settings"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKCTSwiftOnOffSettingsController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let cellModel = dataList[indexPath.row]
        return cellModel.cellHeightWithContentWidth(MKScreen.width)
    }
}

// MARK: - UITableViewDataSource
extension MKCTSwiftOnOffSettingsController: UITableViewDataSource {

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        dataList.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        cell.dataModel = dataList[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前 cell 所在的 index
extension MKCTSwiftOnOffSettingsController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Shut-Down Payload
            configShutDownPayload(isOn)
            return
        }
        if index == 1 {
            // OFF by Button
            configOffByButton(isOn)
            return
        }
        if index == 2 {
            // Power Off
            powerOff()
            return
        }
        if index == 3 {
            // Auto Power On
            configAutoPowerOn(isOn)
            return
        }
    }
}
