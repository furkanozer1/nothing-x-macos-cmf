//
//  HeadphoneControl.swift
//  Nothing X MacOS
//
//  Model for the CMF Headphone Pro (Forretress) gesture/key configuration.
//  Mirrors com.nothing.earbase.control.entity.ControlConfigurationEntity
//  from the decompiled Nothing X Android app, restricted to the slots
//  actually exposed by the Forretress firmware.
//

import Foundation

/// One gesture-binding entry on the device. The wire layout used by
/// SET_KEY_CONFIGURATION / GET_KEY_CONFIGURATION is:
///
///   [count, device, button, gesture, operation, device, button, …]
///
/// where each field is a single byte.
struct ControlOperation: Equatable, Hashable, Codable {
    let device: UInt8   // For Forretress always 6 (single-unit headphone)
    let button: UInt8   // Logical control surface (function button vs side slider)
    let gesture: UInt8  // Which gesture on that surface
    var operation: UInt8 // Which action to perform
}

/// Gesture id values from ControlConfigurationEntity.GESTURE_*.
enum HeadphoneGesture: UInt8, CaseIterable {
    case singlePress = 1
    case doublePress = 2
    case triplePress = 3
    case pressHold   = 7
    case rotate      = 10   // slide / scroll on the side wheel
    case roll        = 17   // energy slider drag
    case paddleClick = 18   // physical button single press
    case paddleHold  = 19   // physical button long press

    var displayName: String {
        switch self {
        case .singlePress:  return "Single press"
        case .doublePress:  return "Double press"
        case .triplePress:  return "Triple press"
        case .pressHold:    return "Press & hold"
        case .rotate:       return "Slide"
        case .roll:         return "Slider"
        case .paddleClick:  return "Single press"
        case .paddleHold:   return "Press & hold"
        }
    }
}

/// Operation id values from ControlConfigurationEntity.OPERATION_*.
/// Only the actions the official Nothing X app exposes for Forretress.
enum HeadphoneAction: UInt8, CaseIterable, Identifiable {
    case close           = 1    // "No action" / disabled
    case playPause       = 2    // hard-coded for side-slider single press
    case answerEndCall   = 26
    case previous        = 8    // skip back
    case next            = 9    // skip forward
    case ancCycle        = 10   // noise-control cycle
    case voiceAssistant  = 11
    case spatialAudio    = 27
    case mic             = 29
    case newsWidget      = 31   // Nothing AI News (NothingOS-only)
    case eqPreset        = 34
    case volumeUpOrDown  = 255  // hard-coded for side-slider slide

    var id: UInt8 { rawValue }

    var displayName: String {
        switch self {
        case .close:           return "No action"
        case .playPause:       return "Play / Pause"
        case .answerEndCall:   return "Answer / End call"
        case .previous:        return "Skip back"
        case .next:            return "Skip forward"
        case .ancCycle:        return "Noise control"
        case .voiceAssistant:  return "Voice assistant"
        case .spatialAudio:    return "Spatial audio"
        case .mic:             return "Microphone"
        case .newsWidget:      return "Nothing AI News"
        case .eqPreset:        return "EQ preset"
        case .volumeUpOrDown:  return "Volume"
        }
    }
}

/// Slots the UI exposes, mapping each Android screen row to its
/// (button, gesture) wire identity. The (button, gesture) tuples below
/// are confirmed from a live GET_KEY_CONFIGURATION response on a CMF
/// Headphone Pro (firmware 1.0.1.45):
///
///   button = 10  →  physical Button (power/function key)
///   button =  5  →  Energy slider (numeric bass-tuning value)
///   button =  1  →  Side slider (the main control wheel)
enum HeadphoneControlSlot: CaseIterable, Identifiable, Hashable {
    case buttonSingle
    case buttonHold
    case sliderHold
    case sliderSingle
    case sliderDouble
    case sliderTriple
    case sliderSlide

    var id: String { String(describing: self) }

    var sectionTitle: String {
        switch self {
        case .buttonSingle, .buttonHold:   return "Button"
        case .sliderHold, .sliderSingle,
             .sliderDouble, .sliderTriple,
             .sliderSlide:                 return "Side slider"
        }
    }

    var rowTitle: String {
        switch self {
        case .buttonSingle:  return "Single press"
        case .buttonHold:    return "Press & hold"
        case .sliderHold:    return "Press & hold"
        case .sliderSingle:  return "Single press"
        case .sliderDouble:  return "Double press"
        case .sliderTriple:  return "Triple press"
        case .sliderSlide:   return "Slide"
        }
    }

    var glyph: String {
        switch self {
        case .buttonSingle, .sliderSingle:  return "•"
        case .buttonHold, .sliderHold:      return "•—"
        case .sliderDouble:                 return "••"
        case .sliderTriple:                 return "•••"
        case .sliderSlide:                  return "⌒"
        }
    }

    var key: (button: UInt8, gesture: HeadphoneGesture) {
        switch self {
        case .buttonSingle:  return (10, .singlePress)
        case .buttonHold:    return (10, .pressHold)
        case .sliderHold:    return (1,  .pressHold)
        case .sliderSingle:  return (1,  .singlePress)
        case .sliderDouble:  return (1,  .doublePress)
        case .sliderTriple:  return (1,  .triplePress)
        case .sliderSlide:   return (1,  .rotate)
        }
    }

    /// True if the firmware lets the user pick an action for this slot.
    /// Side-slider single press and slide are hard-wired to play/pause +
    /// answer/end-call and to volume respectively, per the decompiled
    /// ControlItemViewModel dispatcher in the Android app.
    var isConfigurable: Bool {
        switch self {
        case .sliderSingle, .sliderSlide: return false
        default: return true
        }
    }

    /// Action options offered for each slot. Lifted **verbatim** from
    /// com.nothing.elekid.control.ControlItemViewModel:
    ///   SUPPORT_MAGIC_GESTURES   = {11, 31, 10, 27, 34, 29}   (button)
    ///   SUPPORT_DOUBLE_OPERATIONS= {8, 9, 11}                 (double)
    ///   SUPPORT_OPERATIONS       = {8, 9, 11}                 (triple)
    ///   SUPPORT_OPERATIONS_MORE  = {10}                       (slider hold)
    var availableActions: [HeadphoneAction] {
        switch self {
        case .buttonSingle, .buttonHold:
            return [.voiceAssistant, .newsWidget, .ancCycle, .spatialAudio, .eqPreset, .mic]
        case .sliderHold:
            return [.ancCycle]
        case .sliderDouble:
            return [.previous, .next, .voiceAssistant]
        case .sliderTriple:
            return [.previous, .next, .voiceAssistant]
        case .sliderSingle, .sliderSlide:
            return []
        }
    }

    /// Read-only label for the slots the firmware doesn't expose.
    var fixedDisplayValue: String? {
        switch self {
        case .sliderSingle: return "Play / Pause · Answer / End call"
        case .sliderSlide:  return "Volume"
        default:            return nil
        }
    }
}
