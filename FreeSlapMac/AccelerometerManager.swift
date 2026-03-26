import Foundation
import IOKit
import IOKit.hid

/// Reads the built-in Apple Silicon accelerometer via IOHIDManager.
/// Uses the async device-matching callback (correct way for internal SPU devices).
class AccelerometerManager {

    var onData: ((Double, Double, Double) -> Void)?
    var onStatus: ((String) -> Void)?

    private var hidManager: IOHIDManager?
    private var pollingTimer: Timer?
    private var smsConnection: io_connect_t = 0
    private var deviceConnected = false

    // MARK: - Start

    func start() {
        if startAppleSiliconAsync() { return }
        if startLegacySMS() {
            report("✅ Accelerometer bağlı (Legacy SMS)")
            return
        }
        report("⚠️ Accelerometer bulunamadı")
    }

    func stop() {
        pollingTimer?.invalidate(); pollingTimer = nil
        if let mgr = hidManager {
            IOHIDManagerClose(mgr, IOOptionBits(kIOHIDOptionsTypeNone))
            hidManager = nil
        }
        if smsConnection != 0 { IOServiceClose(smsConnection); smsConnection = 0 }
    }

    private func report(_ msg: String) {
        print("[FreeSlapMac] \(msg)")
        DispatchQueue.main.async { self.onStatus?(msg) }
    }

    // MARK: - Apple Silicon (async matching callback)

    private func startAppleSiliconAsync() -> Bool {
        let mgr = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))

        // Explicit NSNumber avoids Swift Int→CFNumber bridging issues
        let matching: [String: Any] = [
            kIOHIDVendorIDKey as String:         NSNumber(value: 1452),   // Apple
            kIOHIDPrimaryUsagePageKey as String: NSNumber(value: 65280),  // 0xFF00
            kIOHIDPrimaryUsageKey as String:     NSNumber(value: 3),      // accelerometer
        ]
        IOHIDManagerSetDeviceMatching(mgr, matching as CFDictionary)
        IOHIDManagerScheduleWithRunLoop(mgr, CFRunLoopGetMain(), CFRunLoopMode.defaultMode.rawValue)

        // Register async device-match callback
        let selfPtr = Unmanaged.passRetained(self).toOpaque()
        IOHIDManagerRegisterDeviceMatchingCallback(mgr, { context, result, sender, device in
            guard let ctx = context else { return }
            let me = Unmanaged<AccelerometerManager>.fromOpaque(ctx).takeUnretainedValue()
            me.onDeviceMatched(device)
        }, selfPtr)

        let openResult = IOHIDManagerOpen(mgr, IOOptionBits(kIOHIDOptionsTypeNone))
        guard openResult == kIOReturnSuccess else {
            print("[FreeSlapMac] IOHIDManagerOpen failed: \(openResult)")
            return false
        }

        self.hidManager = mgr

        // Give the RunLoop a short tick to catch already-connected devices
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.2))

        // If not connected yet, wait a bit longer then report status
        if !deviceConnected {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                guard let self = self else { return }
                if !self.deviceConnected {
                    self.report("⚠️ Accelerometer bulunamadı — System Settings › Privacy › Input Monitoring izni gerekebilir")
                }
            }
        }

        return true  // manager is open; callback will fire when device appears
    }

    private func onDeviceMatched(_ device: IOHIDDevice) {
        deviceConnected = true
        let maxRep = (IOHIDDeviceGetProperty(device, kIOHIDMaxInputReportSizeKey as CFString) as? Int) ?? 64
        let name   = (IOHIDDeviceGetProperty(device, kIOHIDProductKey as CFString) as? String) ?? "AppleSPU"
        print("[FreeSlapMac] ✅ Device matched: \(name), maxReport=\(maxRep)")
        report("✅ Accelerometer bağlı (\(name))")

        let bufSize = max(maxRep, 64)
        let buf = UnsafeMutablePointer<UInt8>.allocate(capacity: bufSize)
        buf.initialize(repeating: 0, count: bufSize)

        let selfPtr = Unmanaged.passRetained(self).toOpaque()
        IOHIDDeviceRegisterInputReportCallback(
            device, buf, bufSize,
            { context, result, sender, type, reportID, report, reportLength in
                guard let ctx = context else { return }
                let me = Unmanaged<AccelerometerManager>.fromOpaque(ctx).takeUnretainedValue()
                me.parseReport(report, length: reportLength)
            }, selfPtr)
    }

    // MARK: - Parse report
    // AppleSPU accelerometer layout (22-byte report):
    //   bytes 6-9:   X  (Int32 LE, divide by 65536 → g)
    //   bytes 10-13: Y
    //   bytes 14-17: Z

    private func parseReport(_ report: UnsafePointer<UInt8>, length: CFIndex) {
        guard length >= 18 else {
            print("[FreeSlapMac] Short report: \(length) bytes")
            return
        }

        func i32(_ o: Int) -> Int32 {
            Int32(bitPattern:
                UInt32(report[o]) |
                (UInt32(report[o+1]) << 8)  |
                (UInt32(report[o+2]) << 16) |
                (UInt32(report[o+3]) << 24))
        }

        let x = Double(i32(6))  / 65536.0
        let y = Double(i32(10)) / 65536.0
        let z = Double(i32(14)) / 65536.0

        onData?(x, y, z)
    }

    // MARK: - Legacy SMS (Intel MacBooks)

    private func startLegacySMS() -> Bool {
        for serviceName in ["SMCMotionSensor", "AppleSMCMotionSensor"] {
            let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching(serviceName))
            guard service != IO_OBJECT_NULL else { continue }
            var connection: io_connect_t = 0
            let kr = IOServiceOpen(service, mach_task_self_, 0, &connection)
            IOObjectRelease(service)
            guard kr == KERN_SUCCESS else { continue }
            smsConnection = connection
            pollingTimer = Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { [weak self] _ in
                self?.pollSMS()
            }
            return true
        }
        return false
    }

    private func pollSMS() {
        let inputData  = [Int32](repeating: 0, count: 10)
        var outputData = [Int32](repeating: 0, count: 10)
        var outputSize = MemoryLayout<Int32>.stride * 10
        let kr = inputData.withUnsafeBytes { inPtr in
            outputData.withUnsafeMutableBytes { outPtr in
                IOConnectCallStructMethod(smsConnection, 5,
                    inPtr.baseAddress, MemoryLayout<Int32>.stride * 10,
                    outPtr.baseAddress, &outputSize)
            }
        }
        guard kr == KERN_SUCCESS else { return }
        let rawX = Int16(truncatingIfNeeded: outputData[0] & 0xFFFF)
        let rawY = Int16(truncatingIfNeeded: (outputData[0] >> 16) & 0xFFFF)
        let rawZ = Int16(truncatingIfNeeded: outputData[1] & 0xFFFF)
        onData?(Double(rawX) / 256.0, Double(rawY) / 256.0, Double(rawZ) / 256.0)
    }
}
