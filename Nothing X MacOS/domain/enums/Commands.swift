//
//  Commands.swift
//  BluetoothTest
//
//  Created by Daniel on 2025/2/13.
//

enum Commands : UInt16 {

    // Activation handshake required by newer Nothing/CMF firmware
    // (Forretress / CMF Headphone Pro). Send this first after opening the
    // RFCOMM channel; the device responds with its protocol version and
    // unlocks subsequent queries.
    case GET_PROTOCOL_VERSION = 0x01C0   // = 0xC001 little-endian on the wire

    case GET_BATTERY = 0x07C0
    case GET_SERIAL_NUMBER = 0x06C0
    case GET_FIRMWARE = 0x42C0
    case GET_ANC = 0x1EC0
    case GET_EQ = 0x1FC0
    case GET_LISTENING_MODE = 0x50C0
    case GET_IN_EAR_STATUS = 0x0EC0
    case GET_LATENCY = 0x41C0
    case GET_GESTURES = 0x18C0
    
    case SET_ANC = 0x0FF0
    case SET_EQ = 0x10F0
    // CMF Headphone Pro (Forretress) uses the "Dirac/Opteo" EQ command
    // family instead of the generic SET_EQ_MODE. Sending SET_EQ to it is
    // ACKed but ignored.
    case SET_DIRAC_OPTEO_EQ = 0x1DF0   // wire 0xF01D
    case SET_LATENCY = 0x40F0
    case SET_IN_EAR_STATUS = 0x04F0
    case SET_RING_BUDS = 0x02F0
    case SET_GESTURE = 0x03F0
    // CMF Headphone Pro key-configuration reuses the SET_GESTURE (0xF003)
    // and GET_GESTURES (0xC018) wire commands but with a 4-byte-per-entry
    // (device, button, gesture, operation) payload. Parsing/encoding lives
    // in a dedicated headphone-aware path; the enum doesn't need new cases.
    
    case READ_BATTERY_ONE = 57345
    // 0xE002 is EVENT_DEVICE_STATUS_CHANGED (per the decompiled Nothing X
    // app), NOT a battery payload — the bytes look superficially similar
    // but the meaning is different and routing it through readBattery
    // overwrites real battery readings with junk.
    case EVENT_DEVICE_STATUS_CHANGED = 57346
    case READ_BATTERY_TWO = 16391
    case READ_SERIAL_NUMBER = 16390
    case READ_ANC_ONE = 57347
    case READ_ANC_TWO = 16414
    case READ_FIRMWARE = 16450
    case READ_GESTURES = 16408

    case READ_EQ_ONE = 16415
    case READ_EQ_TWO = 16464
    
    case READ_LATENCY = 16449
    case READ_IN_EAR_MODE = 16398
    
    case SUCCESS_COMMAND_1 = 28676
    
    case UNHANDLED_ONE = 28687
    case UNHANDLED = 28688
    
   
    var firstEightBits: UInt8 {
        return UInt8(self.rawValue >> 8) // Right shift 8 bits and convert to UInt8
    }
    
}
