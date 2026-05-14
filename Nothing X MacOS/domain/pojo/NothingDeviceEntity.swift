//
//  NothingDevice.swift
//  BluetoothTest
//
//  Created by Daniel on 2025/2/13.
//
import Foundation

class NothingDeviceEntity : Codable, ObservableObject {
    
    let name: String
    let serial: String
    let codename: Codenames
    let firmware: String
    let sku: SKU
    let bluetoothDetails: BluetoothDeviceEntity
    
    var leftBattery: Int
    var rightBattery: Int
    var caseBattery: Int
    var headphoneBattery: Int

    var isLeftCharging: Bool
    var isRightCharging: Bool
    var isCaseCharging: Bool
    var isHeadphoneCharging: Bool

    var isLeftConnected: Bool
    var isRightConnected: Bool
    var isCaseConnected: Bool
    var isHeadphoneConnected: Bool
    
    var anc: ANC
    var listeningMode: EQProfiles
    
    var isLowLatencyOn: Bool
    var isInEarDetectionOn: Bool
    
    var tripleTapGestureActionLeft: TripleTapGestureActions
    var tripleTapGestureActionRight: TripleTapGestureActions
    
    var tapAndHoldGestureActionLeft: TapAndHoldGestureActions
    var tapAndHoldGestureActionRight: TapAndHoldGestureActions

    /// CMF Headphone Pro / Forretress key-config entries. Empty for earbuds.
    var headphoneOperations: [ControlOperation] = []
    
    init(name: String, serial: String, codename: Codenames, firmware: String, sku: SKU, leftBattery: Int, rightBattery: Int, caseBattery: Int, headphoneBattery: Int = 0, isLeftCharging: Bool, isRightCharging: Bool, isCaseCharging: Bool, isHeadphoneCharging: Bool = false, isLeftConnected: Bool, isRightConnected: Bool, isCaseConnected: Bool, isHeadphoneConnected: Bool = false, anc: ANC, listeningMode: EQProfiles, isLowLatencyOn: Bool, isInEarDetectionOn: Bool, bluetoothDetails: BluetoothDeviceEntity, tripleTapGestureActionLeft: TripleTapGestureActions, tripleTapGestureActionRight: TripleTapGestureActions, tapAndHoldGestureActionLeft: TapAndHoldGestureActions, tapAndHoldGestureActionRight: TapAndHoldGestureActions) {
        self.name = name
        self.serial = serial
        self.codename = codename
        self.firmware = firmware
        self.sku = sku
        self.leftBattery = leftBattery
        self.rightBattery = rightBattery
        self.caseBattery = caseBattery
        self.headphoneBattery = headphoneBattery
        self.isLeftCharging = isLeftCharging
        self.isRightCharging = isRightCharging
        self.isCaseCharging = isCaseCharging
        self.isHeadphoneCharging = isHeadphoneCharging
        self.isLeftConnected = isLeftConnected
        self.isRightConnected = isRightConnected
        self.isCaseConnected = isCaseConnected
        self.isHeadphoneConnected = isHeadphoneConnected
        self.anc = anc
        self.listeningMode = listeningMode
        self.isLowLatencyOn = isLowLatencyOn
        self.isInEarDetectionOn = isInEarDetectionOn
        self.bluetoothDetails = bluetoothDetails
        self.tripleTapGestureActionLeft = tripleTapGestureActionLeft
        self.tripleTapGestureActionRight = tripleTapGestureActionRight
        self.tapAndHoldGestureActionLeft = tapAndHoldGestureActionLeft
        self.tapAndHoldGestureActionRight = tapAndHoldGestureActionRight
    }
    
    
    
}
