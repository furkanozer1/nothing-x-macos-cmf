//
//  ProtocolDebugView.swift
//  Nothing X MacOS
//
//  Debug surface used to reverse-engineer the CMF Headphone Pro
//  Bluetooth protocol. It listens to every byte received on the open
//  RFCOMM channel and prints it to the in-app log. It can also fire a
//  battery of probe packets in known framings, so the user can press a
//  physical button on the headphone and immediately see whether the
//  device emits anything in response.
//

import Foundation
import SwiftUI

struct ProtocolDebugLogLine: Identifiable {
    let id = UUID()
    let timestamp: Date
    let direction: String   // "RX" or "TX"
    let bytes: [UInt8]
    let note: String?
}

final class ProtocolDebugViewModel: ObservableObject {
    static let shared = ProtocolDebugViewModel()

    @Published var lines: [ProtocolDebugLogLine] = []

    private init() {
        NotificationCenter.default.addObserver(
            forName: Notification.Name(DataNotifications.DATA_RECEIVED.rawValue),
            object: nil, queue: .main
        ) { [weak self] note in
            guard let self = self,
                  let data = note.userInfo?["data"] as? [UInt8] else { return }
            self.append(direction: "RX", bytes: data, note: nil)
        }
    }

    func append(direction: String, bytes: [UInt8], note: String?) {
        let line = ProtocolDebugLogLine(timestamp: Date(), direction: direction, bytes: bytes, note: note)
        // Keep the buffer bounded so the UI stays responsive even after
        // long probe sessions.
        if lines.count >= 200 {
            lines.removeFirst(lines.count - 199)
        }
        lines.append(line)
    }

    func clear() {
        lines.removeAll()
    }

    // MARK: - Probe packets

    /// Sends a single raw byte sequence and records it in the log.
    func sendRaw(_ bytes: [UInt8], label: String) {
        BluetoothManager.shared.sendRaw(bytes)
        append(direction: "TX", bytes: bytes, note: label)
    }

    /// Standard Nothing legacy frame: 0x55 0x60 0x01 cmdLE len 0x00 op + payload + CRC16.
    func sendLegacyNothing(command: UInt16, opID: UInt8 = 0x01, payload: [UInt8] = [], label: String) {
        var packet: [UInt8] = [0x55, 0x60, 0x01]
        let cmdLE = withUnsafeBytes(of: command.littleEndian) { Array($0) }
        packet.append(contentsOf: cmdLE)
        packet.append(UInt8(payload.count))
        packet.append(0x00)
        packet.append(opID)
        packet.append(contentsOf: payload)
        let crc = CRC16.crc16(buffer: packet)
        packet.append(UInt8(crc & 0xff))
        packet.append(UInt8((crc >> 8) & 0xff))
        sendRaw(packet, label: label)
    }

    /// Tries several distinct framings in sequence. Each probe is logged so
    /// the response (if any) is easy to attribute to the request that
    /// triggered it.
    func probeSweep() {
        let probes: [(String, [UInt8])] = [
            // Single-byte pings — many BES-based SoCs reply with an error
            // frame for an unrecognised single byte, which alone reveals
            // the magic bytes the device uses.
            ("ping 0x00", [0x00]),
            ("ping 0xFE", [0xFE]),
            ("ping 0x55", [0x55]),
            // Legacy Nothing framing without payload.
            ("legacy GET_BATTERY (0xC007)", legacyFrame(0xC007)),
            ("legacy GET_FIRMWARE (0xC042)", legacyFrame(0xC042)),
            ("legacy GET_ANC (0xC01E)", legacyFrame(0xC01E)),
            // Alternate magic-byte combinations seen in newer BES/Airoha
            // firmwares for headphone-class devices.
            ("alt 0xFE 0xFE 0xF1", [0xFE, 0xFE, 0xF1, 0x00, 0x00]),
            ("alt 0xAA 0x55 frame", [0xAA, 0x55, 0x00, 0x04, 0x00, 0x00, 0x00, 0x00]),
            ("alt 0x55 0xAA frame", [0x55, 0xAA, 0x01, 0x07, 0xC0, 0x00, 0x00, 0x01]),
            // Mi/Xiaomi-style framing.
            ("alt 0xFD framing", [0xFD, 0x00, 0x04, 0x00, 0x06, 0xC0]),
        ]
        for (idx, probe) in probes.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(idx) * 0.4) {
                self.sendRaw(probe.1, label: probe.0)
            }
        }
    }

    private func legacyFrame(_ command: UInt16) -> [UInt8] {
        var packet: [UInt8] = [0x55, 0x60, 0x01]
        let cmdLE = withUnsafeBytes(of: command.littleEndian) { Array($0) }
        packet.append(contentsOf: cmdLE)
        packet.append(0x00)
        packet.append(0x00)
        packet.append(0x01)
        let crc = CRC16.crc16(buffer: packet)
        packet.append(UInt8(crc & 0xff))
        packet.append(UInt8((crc >> 8) & 0xff))
        return packet
    }
}

struct ProtocolDebugView: View {
    @StateObject private var vm = ProtocolDebugViewModel.shared
    @State private var rawInput: String = ""

    private static let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss.SSS"
        return f
    }()

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                BackButtonView()
                Spacer()
                Text("Protocol Debug")
                    .font(.custom("5by7", size: 14))
                    .foregroundColor(Color(.sRGB, white: 1, opacity: 0.85))
                    .textCase(.uppercase)
                Spacer()
            }
            .padding(.horizontal, 8)

            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 1) {
                        ForEach(vm.lines) { line in
                            HStack(alignment: .top, spacing: 4) {
                                Text(Self.timeFormatter.string(from: line.timestamp))
                                    .font(.system(size: 8, design: .monospaced))
                                    .foregroundColor(.gray)
                                Text(line.direction)
                                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                                    .foregroundColor(line.direction == "RX" ? .green : .yellow)
                                VStack(alignment: .leading, spacing: 0) {
                                    Text(hexString(line.bytes))
                                        .font(.system(size: 8, design: .monospaced))
                                        .foregroundColor(.white)
                                        .lineLimit(nil)
                                        .fixedSize(horizontal: false, vertical: true)
                                    if let note = line.note {
                                        Text(note)
                                            .font(.system(size: 7))
                                            .foregroundColor(.gray)
                                    }
                                }
                            }
                            .id(line.id)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 8)
                }
                .frame(maxHeight: 110)
                .onChange(of: vm.lines.count) { _ in
                    if let last = vm.lines.last { proxy.scrollTo(last.id, anchor: .bottom) }
                }
            }
            .background(Color(.sRGB, white: 0.07, opacity: 1))

            HStack(spacing: 4) {
                Button("Sweep") { vm.probeSweep() }
                    .buttonStyle(GreyButton())
                    .focusable(false)
                Button("Clear") { vm.clear() }
                    .buttonStyle(GreyButton())
                    .focusable(false)
            }
            .padding(.vertical, 4)

            HStack(spacing: 4) {
                TextField("hex bytes e.g. 55 60 01 07 c0", text: $rawInput)
                    .textFieldStyle(.plain)
                    .font(.system(size: 9, design: .monospaced))
                    .padding(4)
                    .background(Color(.sRGB, white: 0.13, opacity: 1))
                    .cornerRadius(4)
                Button("TX") {
                    let bytes = parseHex(rawInput)
                    if !bytes.isEmpty {
                        vm.sendRaw(bytes, label: "manual")
                    }
                }
                .buttonStyle(GreyButton())
                .focusable(false)
            }
            .padding(.horizontal, 8)

            Text("Press a physical button on the headphone (power, ANC mode) — any unsolicited reply is logged as RX.")
                .font(.system(size: 8))
                .foregroundColor(.gray)
                .padding(.horizontal, 8)
                .padding(.top, 2)

            Spacer(minLength: 0)
        }
        .background(.black)
        .frame(width: 250, height: 230)
        .navigationBarBackButtonHidden(true)
    }

    private func hexString(_ bytes: [UInt8]) -> String {
        bytes.map { String(format: "%02x", $0) }.joined(separator: " ")
    }

    private func parseHex(_ input: String) -> [UInt8] {
        let cleaned = input.replacingOccurrences(of: "0x", with: "")
            .replacingOccurrences(of: ",", with: " ")
        let tokens = cleaned.split(whereSeparator: { !$0.isHexDigit })
        var out: [UInt8] = []
        for tok in tokens {
            let s = String(tok)
            if s.count == 1 {
                if let v = UInt8(s, radix: 16) { out.append(v) }
            } else {
                // Each pair of hex chars is one byte.
                var i = s.startIndex
                while i < s.endIndex {
                    let next = s.index(i, offsetBy: min(2, s.distance(from: i, to: s.endIndex)))
                    if let v = UInt8(s[i..<next], radix: 16) { out.append(v) }
                    i = next
                }
            }
        }
        return out
    }
}
