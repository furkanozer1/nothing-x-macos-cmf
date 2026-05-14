//
//  NothingDeviceMapper.swift
//  BluetoothTest
//
//  Created by Daniel on 2025/2/18.
//

import Foundation


extension NothingDeviceFDTO {
    // Static method to convert NothingDeviceFramework to NothingDevice
    static func toEntity(_ framework: NothingDeviceFDTO) -> NothingDeviceEntity {
        let entity = NothingDeviceEntity(
            name: framework.name,
            serial: framework.serial,
            codename: framework.codename,
            firmware: framework.firmware,
            sku: framework.sku,
            leftBattery: framework.leftBattery,
            rightBattery: framework.rightBattery,
            caseBattery: framework.caseBattery,
            headphoneBattery: framework.headphoneBattery,
            isLeftCharging: framework.isLeftCharging,
            isRightCharging: framework.isRightCharging,
            isCaseCharging: framework.isCaseCharging,
            isHeadphoneCharging: framework.isHeadphoneCharging,
            isLeftConnected: framework.isLeftConnected,
            isRightConnected: framework.isRightConnected,
            isCaseConnected: framework.isCaseConnected,
            isHeadphoneConnected: framework.isHeadphoneConnected,
            anc: framework.anc,
            listeningMode: framework.listeningMode,
            isLowLatencyOn: framework.isLowLatencyOn,
            isInEarDetectionOn: framework.isInEarDetectionOn,
            bluetoothDetails: framework.bluetoothDetails,
            tripleTapGestureActionLeft: framework.tripleTapGestureActionLeft,
            tripleTapGestureActionRight: framework.tripleTapGestureActionRight,
            tapAndHoldGestureActionLeft: framework.tapAndHoldGestureActionLeft,
            tapAndHoldGestureActionRight: framework.tapAndHoldGestureActionRight
        )
        entity.headphoneOperations = framework.headphoneOperations
        return entity
    }
}

extension NothingDeviceEntity {
    // Static method to convert NothingDevice to NothingDeviceFramework
    static func toFDTO(_ device: NothingDeviceEntity) -> NothingDeviceFDTO {
        let framework = NothingDeviceFDTO(bluetoothDetails: device.bluetoothDetails)
        framework.name = device.name
        framework.serial = device.serial
        framework.codename = device.codename
        framework.firmware = device.firmware
        framework.sku = device.sku
        framework.leftBattery = device.leftBattery
        framework.rightBattery = device.rightBattery
        framework.caseBattery = device.caseBattery
        framework.headphoneBattery = device.headphoneBattery
        framework.isLeftCharging = device.isLeftCharging
        framework.isRightCharging = device.isRightCharging
        framework.isCaseCharging = device.isCaseCharging
        framework.isHeadphoneCharging = device.isHeadphoneCharging
        framework.isLeftConnected = device.isLeftConnected
        framework.isRightConnected = device.isRightConnected
        framework.isCaseConnected = device.isCaseConnected
        framework.isHeadphoneConnected = device.isHeadphoneConnected
        framework.anc = device.anc
        framework.listeningMode = device.listeningMode
        framework.isLowLatencyOn = device.isLowLatencyOn
        framework.isInEarDetectionOn = device.isInEarDetectionOn
        framework.headphoneOperations = device.headphoneOperations
        return framework
    }
}
