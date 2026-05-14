//
//  DeviceType.swift
//  Nothing X MacOS
//
//  Created by Daniel on 2025/3/7.
//

import Foundation

enum DeviceType : UInt8 {
    case LEFT = 2
    case RIGHT = 3
    // Used by single-unit devices (over-ear headphones). Many Nothing
    // firmwares report a single battery entry with id 0x05.
    case HEADPHONE = 5
}
