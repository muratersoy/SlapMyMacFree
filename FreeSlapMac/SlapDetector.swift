import Foundation

/// Detects slap events from acceleration data using peak detection + cooldown.
class SlapDetector {

    enum Sensitivity: CaseIterable {
        case low, medium, high, ultra

        var threshold: Double {
            switch self {
            case .low:    return 2.5
            case .medium: return 1.5
            case .high:   return 0.8
            case .ultra:  return 0.4
            }
        }

        var label: String {
            switch self {
            case .low:    return "Low    (2.5g)"
            case .medium: return "Medium (1.5g)"
            case .high:   return "High   (0.8g)"
            case .ultra:  return "Ultra  (0.4g)"
            }
        }
    }

    var sensitivity: Sensitivity = .ultra
    var onSlap: (() -> Void)?

    private let cooldownInterval: TimeInterval = 0.5
    private var lastSlapTime: Date = .distantPast

    // Rolling baseline to subtract gravity
    private var baselineX: Double = 0
    private var baselineY: Double = 0
    private var baselineZ: Double = 0
    private var sampleCount: Int = 0
    private let baselineWindow = 25   // samples for initial calibration (~200ms)

    func process(x: Double, y: Double, z: Double) {
        // Build a slow rolling baseline (gravity direction)
        if sampleCount < baselineWindow {
            baselineX = (baselineX * Double(sampleCount) + x) / Double(sampleCount + 1)
            baselineY = (baselineY * Double(sampleCount) + y) / Double(sampleCount + 1)
            baselineZ = (baselineZ * Double(sampleCount) + z) / Double(sampleCount + 1)
            sampleCount += 1
            return
        }

        // Slowly adapt baseline to orientation changes (EMA, α=0.002)
        let α = 0.002
        baselineX = baselineX * (1 - α) + x * α
        baselineY = baselineY * (1 - α) + y * α
        baselineZ = baselineZ * (1 - α) + z * α

        // Dynamic acceleration (subtract gravity baseline)
        let dx = x - baselineX
        let dy = y - baselineY
        let dz = z - baselineZ

        let magnitude = sqrt(dx*dx + dy*dy + dz*dz)

        if magnitude > 0.8 {
            print(String(format: "[Accel] mag=%.3f  threshold=%.1f", magnitude, sensitivity.threshold))
        }

        guard magnitude >= sensitivity.threshold else { return }

        let now = Date()
        guard now.timeIntervalSince(lastSlapTime) >= cooldownInterval else { return }
        lastSlapTime = now

        print(String(format: "[FreeSlapMac] 👋 SLAP detected! magnitude=%.2fg", magnitude))
        onSlap?()
    }
}
