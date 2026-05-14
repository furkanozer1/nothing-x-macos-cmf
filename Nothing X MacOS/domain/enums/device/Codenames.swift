//
//  Base.swift
//  BluetoothTest
//
//  Created by Daniel on 2025/2/13.
//

enum Codenames : String, Codable {
    // Tolerate unknown raw values in persisted JSON (e.g. when the app is
    // upgraded and the saved codename for a device has been renamed).
    // Without this initializer Codable throws DecodingError.dataCorrupted
    // and the whole saved-devices list fails to load.
    init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        self = Codenames(rawValue: raw) ?? .UNKNOWN
    }

    case UNKNOWN = "0000"
    case ONE = "B181"
    case STICKS = "B157"
    case TWO = "B155"
    case CORSOLA = "B163"
    case TWOS = "B171"
    case ESPEON = "B172"
    case DONPHAN = "B168"
    case FLAFFY = "B174"
    case CLEFFA = "B162"
    // CMF Headphone Pro (over-ear). Codename "B175" matches the model
    // number printed on the device's official user manual.
    case CMF_HEADPHONE_PRO = "B175"

    /// True for over-ear / single-unit devices (no left/right/case batteries).
    var isHeadphone: Bool {
        switch self {
        case .CMF_HEADPHONE_PRO: return true
        default: return false
        }
    }
}
