//
//  SKUUtil.swift
//  BluetoothTest
//
//  Created by Daniel on 2025/2/18.
//

import Foundation


func codenameFromSKU(sku: SKU) -> Codenames {
    switch sku {
    case .EAR_1_WHITE:
        return .ONE
    case .EAR_1_BLACK:
        return .ONE
    case .EAR_1_WHITE_DUPLICATE:
        return .ONE
    case .EAR_1_BLACK_DUPLICATE:
        return .ONE
    case .EAR_1_BLACK_ALTERNATE:
        return .ONE
    case .EAR_1_WHITE_ALTERNATE:
        return .ONE
    case .EAR_1_BLACK_ANOTHER:
        return .ONE
    case .EAR_1_BLACK_FINAL:
        return .ONE
    case .EAR_STICK_1:
        return .STICKS
    case .EAR_STICK_2:
        return .STICKS
    case .EAR_STICK_3:
        return .STICKS
    case .EAR_2_WHITE_1:
        return .TWO
    case .EAR_2_WHITE_2:
        return .TWO
    case .EAR_2_WHITE_3:
        return .TWO
    case .EAR_2_BLACK_1:
        return .TWO
    case .EAR_2_BLACK_2:
        return .TWO
    case .EAR_2_BLACK_3:
        return .TWO
    case .CORSOLA_BLACK_1:
        return .CORSOLA
    case .CORSOLA_BLACK_2:
        return .CORSOLA
    case .CORSOLA_WHITE_1:
        return .CORSOLA
    case .CORSOLA_WHITE_2:
        return .CORSOLA
    case .CORSOLA_ORANGE_1:
        return .CORSOLA
    case .CORSOLA_ORANGE_2:
        return .CORSOLA
    case .DONPHAN_BLACK_1:
        return .DONPHAN
    case .DONPHAN_BLACK_2:
        return .DONPHAN
    case .DONPHAN_WHITE_1:
        return .DONPHAN
    case .DONPHAN_WHITE_2:
        return .DONPHAN
    case .DONPHAN_ORANGE_1:
        return .DONPHAN
    case .DONPHAN_ORANGE_2:
        return .DONPHAN
    case .ESPEON_BLACK_1:
        return .ESPEON
    case .ESPEON_WHITE_1:
        return .ESPEON
    case .ESPEON_ORANGE_1:
        return .ESPEON
    case .ESPEON_BLUE_1:
        return .ESPEON
    case .ESPEON_BLUE_2:
        return .ESPEON
    case .ESPEON_ORANGE_2:
        return .ESPEON
    case .ESPEON_WHITE_2:
        return .ESPEON
    case .ESPEON_BLACK_3:
        return .ESPEON
    case .FLAFFY_WHITE:
        return .FLAFFY
    case .CMF_HEADPHONE_PRO_DARK,
         .CMF_HEADPHONE_PRO_LIGHT,
         .CMF_HEADPHONE_PRO_ORANGE:
        return .CMF_HEADPHONE_PRO
    default:
        return .UNKNOWN
    }
}

/// CMF Headphone Pro advertises with names like "CMF Headphone Pro" or
/// "CMF by Nothing Headphone Pro". Detect it from the BT name so we can
/// pick the right codename/SKU even when serial decoding is unavailable.
/// The discovery view strips the leading word from the BT name, so the
/// check has to also accept just "headphone …" without a "cmf" prefix.
func codenameFromBluetoothName(_ name: String?) -> Codenames {
    guard let name = name?.lowercased(), !name.isEmpty else { return .UNKNOWN }
    if name.contains("headphone") {
        return .CMF_HEADPHONE_PRO
    }
    return .UNKNOWN
}

func skuFromBluetoothName(_ name: String?) -> SKU {
    let lower = name?.lowercased() ?? ""
    if lower.contains("headphone") && (lower.contains("cmf") || lower.contains("nothing")) {
        if lower.contains("orange") { return .CMF_HEADPHONE_PRO_ORANGE }
        if lower.contains("light") || lower.contains("white") { return .CMF_HEADPHONE_PRO_LIGHT }
        return .CMF_HEADPHONE_PRO_DARK
    }
    return .UNKNOWN
}


func skuFromFirmware(firmware: String) -> SKU {
    
    if (firmware.split(separator: ".")[1] == "6700") {
        return SKU.EAR_1_WHITE
    }

    return SKU.UNKNOWN
}

func skuFromSerial(serial: String) -> SKU {

    if (serial.isEmpty) {
        return SKU.UNKNOWN
    }

    let headSerial = String(serial.prefix(2)) // Get the first two characters


    if serial == "12345678901234567" {
        return SKU.EAR_1_WHITE
    }

    if headSerial == "MA" {
        let year = String(serial.prefix(8).suffix(2))
        if year == "22" || year == "23" {
            // Ear (stick)
            return SKU.EAR_STICK_1
        } else if year == "24" {
            // Ear (open) TODO: Find a better way to identify both
            return SKU.FLAFFY_WHITE
        }
    } else if headSerial == "SH" || headSerial == "13" {
        return SKU(rawValue: String(serial.prefix(6).suffix(2)))! // Get characters at index 4 and 5
    } else if headSerial == "CI" {
        // CMF Headphone Pro serial prefix. Default to the dark variant —
        // actual colour can't yet be derived from the serial alone.
        return SKU.CMF_HEADPHONE_PRO_DARK
    }

    return SKU.UNKNOWN
}


