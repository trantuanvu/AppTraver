



import Foundation

final class DeviceUUIDManager {

    static let shared = DeviceUUIDManager()
    private init() {}

    private let key = "APP_DEVICE_UUID"

    /// UUID sống theo vòng đời cài app
    var uuid: String {
        if let existing = UserDefaults.standard.string(forKey: key) {
            return existing
        }

        let newUUID = UUID().uuidString
        UserDefaults.standard.set(newUUID, forKey: key)
        print("🆕 CREATE APP DEVICE UUID:", newUUID)
        return newUUID
    }

    // ❗ DEBUG ONLY
    func resetForDebug() {
        UserDefaults.standard.removeObject(forKey: key)
        print("♻️ RESET APP DEVICE UUID")
    }
}
