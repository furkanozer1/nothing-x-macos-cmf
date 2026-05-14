//
//  BluetoothManager.swift
//  BluetoothTest
//
//  Created by Daniel on 2025/2/13.
//

import Foundation
import IOBluetooth
import CoreBluetooth


class BluetoothManager: NSObject, IOBluetoothDeviceInquiryDelegate, IOBluetoothRFCOMMChannelDelegate, CBCentralManagerDelegate {

    static let shared = BluetoothManager()

    private var device: IOBluetoothDevice?
    private var channel: IOBluetoothRFCOMMChannel?
    private var deviceInquiry: IOBluetoothDeviceInquiry?
    private var connectedDevice: IOBluetoothDevice?
    private var rfcommChannel: IOBluetoothRFCOMMChannel?
    private var centralManager: CBCentralManager!
    private var deviceClasses: Set<UInt32> = []
    private var bluetoothState: BluetoothStates = .OFF
    

    
    override init() {
        super.init()
        centralManager = CBCentralManager(delegate: self, queue: nil)
    }
    
    
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn:
            bluetoothState = .ON
            print("Bluetooth is ON")
            NotificationCenter.default.post(name: Notification.Name(BluetoothNotifications.BLUETOOTH_ON.rawValue), object: nil)
            
        case .poweredOff:
            bluetoothState = .OFF
            print("Bluetooth is OFF")
            NotificationCenter.default.post(name: Notification.Name(BluetoothNotifications.BLUETOOTH_OFF.rawValue), object: nil)
        case .resetting:
            print("Bluetooth is resetting")
        case .unauthorized:
            print("Bluetooth is unauthorized")
        case .unsupported:
            print("Bluetooth is unsupported")
        case .unknown:
            print("Bluetooth state is unknown")
        @unknown default:
            print("A previously unknown state occurred")
        }
    }
    
    func isBluetoothEnabled() -> Bool {
        return centralManager.state == .poweredOn
    }
    
    func isDeviceConnected() -> Bool {
        
        return device?.isConnected() ?? false
    }

    func getPaired(withClass: Int) -> [BluetoothDeviceEntity] {
        return getPaired(withClasses: [UInt32(withClass)])
    }

    func getPaired(withClasses classes: Set<UInt32>) -> [BluetoothDeviceEntity] {
        return IOBluetoothDevice.pairedDevices()
            .compactMap { $0 as? IOBluetoothDevice }
            .filter { device in
                let cod = UInt32(truncatingIfNeeded: device.classOfDevice)
                if classes.contains(cod) { return true }
                // Fallback: match any Audio/Video major-class device whose
                // name looks like a Nothing/CMF product. Different firmware
                // revisions report subtly different CoD values.
                if isAudioVideoMajor(cod) {
                    return looksLikeNothingDevice(name: device.name)
                }
                return false
            }
            .map { device in
                BluetoothDeviceEntity(
                    name: device.name ?? "Unknown",
                    mac: device.addressString,
                    channelId: 15,
                    isPaired: true,
                    isConnected: device.isConnected()
                )
            }
    }


    func startDeviceInquiry(withClass: UInt32) {
        startDeviceInquiry(withClasses: [withClass])
    }

    func startDeviceInquiry(withClasses classes: Set<UInt32>) {
        if deviceInquiry == nil {

            deviceInquiry = IOBluetoothDeviceInquiry(delegate: self)
            deviceInquiry?.start()
            deviceClasses = classes
            print("Looking for devices in classes \(classes)")
            NotificationCenter.default.post(name: Notification.Name(BluetoothNotifications.SEARCHING.rawValue), object: nil)
        }
    }


    func deviceInquiryComplete(_ sender: IOBluetoothDeviceInquiry!, error: IOReturn, aborted: Bool) {
        deviceInquiry = nil
        print("Device inquiry complete.")
        deviceClasses = []
        NotificationCenter.default.post(name: Notification.Name(BluetoothNotifications.SEARCHING_COMPLETE.rawValue), object: nil)
    }

    func deviceInquiryDeviceFound(_ sender: IOBluetoothDeviceInquiry!, device: IOBluetoothDevice!) {

        print("inquiry called: \(device.name ?? "?") classOfDevice=\(device.classOfDevice)")

        let cod = UInt32(truncatingIfNeeded: device.classOfDevice)
        let matchesClass = deviceClasses.contains(cod)
        let matchesByName = isAudioVideoMajor(cod) && looksLikeNothingDevice(name: device.name)

        if matchesClass || matchesByName {

            let bluetoothDevice = BluetoothDeviceEntity(name: device.name, mac: device.addressString, channelId: 15, isPaired: false, isConnected: false)

            NotificationCenter.default.post(name: Notification.Name(BluetoothNotifications.FOUND.rawValue), object: bluetoothDevice)
        }

    }

    /// Major Device Class field (bits 8–12) equals Audio/Video (0x04).
    private func isAudioVideoMajor(_ classOfDevice: UInt32) -> Bool {
        return ((classOfDevice >> 8) & 0x1F) == 0x04
    }

    private func looksLikeNothingDevice(name: String?) -> Bool {
        guard let lower = name?.lowercased() else { return false }
        return lower.contains("nothing") || lower.contains("cmf") || lower.contains("ear (")
    }
    
    
    
    func connectToDevice(address: String, channelID: UInt8) {


        stopDeviceInquiry()

        DispatchQueue.global(qos: .userInitiated).async {
                // Check if the device is already connected
                print("Connecting to device \(address)")
                if !(self.device?.isConnected() ?? false) {
                    self.device = IOBluetoothDevice(addressString: address)

                    // Open a connection to the device
                    let resultConnection = self.device?.openConnection()
                    if resultConnection == kIOReturnSuccess {
                        print("Connected to device")
                        // Resolve the actual RFCOMM channel for this device.
                        // Legacy Nothing earbuds expose channel 15, but newer
                        // products (CMF Headphone Pro) advertise the proto-
                        // col on a different RFCOMM channel discoverable via
                        // SDP. Fall back to the caller-supplied channel only
                        // when SDP resolution yields nothing.
                        let resolvedChannel = self.resolveNothingChannel(on: self.device!) ?? channelID
                        print("Using RFCOMM channel \(resolvedChannel) (requested \(channelID))")
                        let bluetoothDevice = BluetoothDeviceEntity(name: self.device!.name, mac: address, channelId: resolvedChannel, isPaired: true, isConnected: true)

                        // Notify on the main thread
                        DispatchQueue.main.async {
                            NotificationCenter.default.post(name: Notification.Name(BluetoothNotifications.CONNECTED.rawValue), object: bluetoothDevice)

                        }

                        let resultRFCOMM = self.device?.openRFCOMMChannelAsync(&self.channel, withChannelID: resolvedChannel, delegate: self)

                        if resultRFCOMM == kIOReturnSuccess {
                            print("Opened RFCOMM channel")
                            DispatchQueue.main.async {
                                NotificationCenter.default.post(name: Notification.Name(BluetoothNotifications.OPENED_RFCOMM_CHANNEL.rawValue), object: nil)
                            }
                        } else {
                            print("Failed to open RFCOMM channel on \(resolvedChannel)")
                            self.device = nil
                            DispatchQueue.main.async {
                                NotificationCenter.default.post(name: Notification.Name(BluetoothNotifications.FAILED_RFCOMM_CHANNEL.rawValue), object: nil)
                            }
                        }
                    } else {
                        print("Failed to connect to device")
                        DispatchQueue.main.async {
                            self.device = nil
                            NotificationCenter.default.post(name: Notification.Name(BluetoothNotifications.FAILED_TO_CONNECT.rawValue), object: nil)

                        }
                        return
                    }
                } else {
                    DispatchQueue.main.async {
                        NotificationCenter.default.post(name: Notification.Name(BluetoothNotifications.OPENED_RFCOMM_CHANNEL.rawValue), object: nil)

                    }
                }
            }

    }

    /// Look up the RFCOMM channel that exposes Nothing's "Smart Control"
    /// protocol service. The same custom UUID is used across Nothing-family
    /// devices but the channel number it lives on varies — 15 on the older
    /// earbuds, 17 on CMF Headphone Pro, etc.
    ///
    /// Strategy:
    ///   1) Log every service record on the device for debugging.
    ///   2) Try a list of known Nothing custom UUIDs and return the channel
    ///      of the first match.
    ///   3) If the device name suggests a headphone, fall back to channel
    ///      17 directly (the known CMF Headphone Pro channel).
    ///   4) Otherwise iterate all 16-byte (proprietary) RFCOMM service
    ///      records and pick the highest-numbered channel — Nothing's
    ///      Smart Control channel is consistently the highest custom one.
    private func resolveNothingChannel(on device: IOBluetoothDevice) -> UInt8? {
        // Refresh SDP records best-effort; pairing usually populates them
        // already so we don't block on the result.
        device.performSDPQuery(nil)

        // Diagnostic dump of every service record.
        if let records = device.services as? [IOBluetoothSDPServiceRecord] {
            print("SDP: device exposes \(records.count) service record(s):")
            for (idx, record) in records.enumerated() {
                var channelID: BluetoothRFCOMMChannelID = 0
                let hasChannel = record.getRFCOMMChannelID(&channelID) == kIOReturnSuccess
                let uuidString = record.getServiceName() ?? "<no name>"
                print("  [\(idx)] name=\(uuidString) rfcomm=\(hasChannel ? String(channelID) : "n/a")")
            }
        } else {
            print("SDP: device.services returned nil or unexpected type")
        }

        // 1) Try the Nothing protocol UUID, hard-confirmed from the decom-
        //    piled Nothing X Android app (ProtocolModel.SPP_UUID =
        //    AEAC4A03-DFF5-498F-843A-34487CF133EB). On CMF Headphone Pro
        //    this lives on RFCOMM channel 28; on other Nothing devices the
        //    channel number differs but the UUID is the same.
        let candidateUUIDs: [[UInt8]] = [
            // AEAC4A03-DFF5-498F-843A-34487CF133EB — official Nothing SPP UUID
            [0xae, 0xac, 0x4a, 0x03, 0xdf, 0xf5, 0x49, 0x8f,
             0x84, 0x3a, 0x34, 0x48, 0x7c, 0xf1, 0x33, 0xeb],
            // 034aacae-dff5-498f-843a-34487cf133eb — same UUID, byte-swapped
            // representation iOS/macOS sometimes uses for SDP records.
            [0x03, 0x4a, 0xac, 0xae, 0xdf, 0xf5, 0x49, 0x8f,
             0x84, 0x3a, 0x34, 0x48, 0x7c, 0xf1, 0x33, 0xeb],
        ]
        for bytes in candidateUUIDs {
            let data = Data(bytes)
            let uuid = IOBluetoothSDPUUID(data: data)
            if let record = device.getServiceRecord(for: uuid) {
                var channelID: BluetoothRFCOMMChannelID = 0
                if record.getRFCOMMChannelID(&channelID) == kIOReturnSuccess, channelID != 0 {
                    print("SDP: matched Nothing SPP UUID on channel \(channelID)")
                    return UInt8(channelID)
                }
            }
        }

        // 2) Find the SDP record by raw 16-byte UUID payload, matching
        //    against either of the two byte orderings the API may return.
        // 2) macOS' UUID matcher misses some custom UUIDs, so also walk all
        //    services and compare raw bytes ourselves.
        let targetUUIDBytesNormal: [UInt8] = [0xae, 0xac, 0x4a, 0x03, 0xdf, 0xf5, 0x49, 0x8f,
                                              0x84, 0x3a, 0x34, 0x48, 0x7c, 0xf1, 0x33, 0xeb]
        let targetUUIDBytesSwapped: [UInt8] = [0x03, 0x4a, 0xac, 0xae, 0xdf, 0xf5, 0x49, 0x8f,
                                               0x84, 0x3a, 0x34, 0x48, 0x7c, 0xf1, 0x33, 0xeb]
        if let records = device.services as? [IOBluetoothSDPServiceRecord] {
            for record in records {
                var channelID: BluetoothRFCOMMChannelID = 0
                guard record.getRFCOMMChannelID(&channelID) == kIOReturnSuccess, channelID != 0 else { continue }
                if let attrs = record.attributes as? [AnyHashable: Any] {
                    let matches = attrs.values.contains { value in
                        guard let element = value as? IOBluetoothSDPDataElement else { return false }
                        return uuidMatches(element, target: targetUUIDBytesNormal) ||
                               uuidMatches(element, target: targetUUIDBytesSwapped)
                    }
                    if matches {
                        print("SDP: walked services and matched Nothing UUID on channel \(channelID)")
                        return UInt8(channelID)
                    }
                }
            }
        }

        // 3) Name-based hard fallback for CMF Headphone Pro. From the
        //    decompiled Android app it's known to be channel 28.
        if let nameLower = device.name?.lowercased(),
           nameLower.contains("headphone") || nameLower.contains("cmf") {
            print("SDP: name suggests CMF/headphone — using channel 28")
            return 28
        }

        print("SDP: no Nothing custom UUID matched; falling back to caller-supplied channel")
        return nil
    }

    /// Recursively walks an SDP data element comparing any embedded UUID
    /// against the target byte sequence.
    private func uuidMatches(_ element: IOBluetoothSDPDataElement, target: [UInt8]) -> Bool {
        if let uuid = element.getUUIDValue(), uuid.length == target.count {
            let bytes = uuid.bytes.assumingMemoryBound(to: UInt8.self)
            for i in 0..<target.count where bytes[i] != target[i] { return false }
            return true
        }
        if let array = element.getArrayValue() as? [IOBluetoothSDPDataElement] {
            for child in array where uuidMatches(child, target: target) {
                return true
            }
        }
        return false
    }
    
    func send(data: UnsafeMutableRawPointer!, length: UInt16) {
        guard let channel = channel else {
            print("BT-SEND: dropped \(length)B — channel is nil")
            return
        }
        let bytes = Array(UnsafeBufferPointer(start: data.assumingMemoryBound(to: UInt8.self), count: Int(length)))
        let hex = bytes.map { String(format: "%02x", $0) }.joined()
        let result = channel.writeSync(data, length: length)
        print("BT-SEND (\(length)B, ret=\(result)): \(hex)")
    }

    /// Send a raw hex byte sequence over the open RFCOMM channel. Used by
    /// the protocol-probing UI to test alternate framings without going
    /// through the Nothing-protocol encoder.
    func sendRaw(_ bytes: [UInt8]) {
        var mutable = bytes
        send(data: &mutable, length: UInt16(bytes.count))
    }

    func rfcommChannelData(_ rfcommChannel: IOBluetoothRFCOMMChannel!, data dataPointer: UnsafeMutableRawPointer!, length dataLength: Int) {

        let data = Data(bytes: dataPointer, count: dataLength)
        let rawData = [UInt8](data)

        // Always log every received byte in hex up-front, even if no
        // observer downstream knows how to parse it. Useful when reverse-
        // engineering an unknown device protocol (e.g. CMF Headphone Pro).
        let hex = rawData.map { String(format: "%02x", $0) }.joined(separator: " ")
        let ascii = rawData.map { (b: UInt8) -> String in
            (b >= 0x20 && b < 0x7f) ? String(UnicodeScalar(b)) : "."
        }.joined()
        print("BT-RECV (\(dataLength)B): \(hex)  |  \(ascii)")

        NotificationCenter.default.post(name: Notification.Name(DataNotifications.DATA_RECEIVED.rawValue), object: nil, userInfo: ["data": rawData])

    }
    
    
    func rfcommChannelClosed(_ channel: IOBluetoothRFCOMMChannel) {
        print("RFCOMM channel closed.")
        self.device = nil
        self.channel = nil
        NotificationCenter.default.post(name: Notification.Name(BluetoothNotifications.CLOSED_RFCOMM_CHANNEL.rawValue), object: nil)
    }

    func disconnectDevice() {
        if let channel = self.channel {
            channel.close() // This should trigger rfcommChannelClosed delegate method
            self.channel = nil // Ensure it's set to nil immediately
        }
        
        // 2. Close the Connection to the Device
        if let device = self.device, device.isConnected() {
            device.closeConnection()
        }
        self.device = nil // Ensure it's set to nil immediately
        
        // 3. Stop Device Inquiry (if running) - important to prevent further connections
        if let inquiry = self.deviceInquiry {
            inquiry.stop()
            self.deviceInquiry = nil
        }
        
        // 4. Clear any stored device information
        connectedDevice = nil
        rfcommChannel = nil
        
        // 5. Post a Notification (optional, but good practice)
        NotificationCenter.default.post(name: Notification.Name(BluetoothNotifications.DISCONNECTED.rawValue), object: nil)
        
        print("Disconnected from device.")
    }
    
    func stopDeviceInquiry() {
        deviceInquiry?.stop()
    }

   
}
