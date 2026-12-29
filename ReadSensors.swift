import Foundation
@main
struct ReadSensors {
    static func main() {
        guard let client = SMCClient() else { print("SMC unavailable"); exit(1) }
        let sensors = client.keys { $0.hasPrefix("TC") || $0.hasPrefix("TG") || $0.hasPrefix("TB") || ["F0Ac","F1Ac"].contains($0) }
        for sensor in sensors {
            if let v=client.readValue(sensor) {
                print(sensor.name, sensor.dataType, v)
            }
        }
    }
}
