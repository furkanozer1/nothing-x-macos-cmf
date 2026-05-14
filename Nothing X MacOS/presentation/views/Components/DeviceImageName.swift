//
//  DeviceImageName.swift
//  Nothing X MacOS
//
//  Maps a device codename to the asset-catalog image name used for the
//  large "device hero" image in Connect / Discover / Home views.
//

import Foundation

/// Returns the asset catalog image name to use for a given codename.
/// Falls back to `ear_1` (the legacy default) for unknown earbud-class
/// devices, so existing screens keep working for all Nothing Ear models.
func deviceImageName(for codename: Codenames) -> String {
    switch codename {
    case .CMF_HEADPHONE_PRO:
        return "cmf_headphone_pro"
    default:
        return "ear_1"
    }
}
