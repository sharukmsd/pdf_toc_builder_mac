import Foundation
import Darwin

/// Represents different Mac architectures
public enum MacArchitecture: String {
    case intel = "x86_64"
    case appleSilicon = "arm64"
    case unknown

    /// Returns the current Mac architecture
    public static func current() -> MacArchitecture {
        var systemInfo = utsname()
        uname(&systemInfo)

        let machineMirror = Mirror(reflecting: systemInfo.machine)
        let identifier = machineMirror.children.reduce("") { identifier, element in
            guard let value = element.value as? Int8, value != 0 else { return identifier }
            return identifier + String(UnicodeScalar(UInt8(value)))
        }

        if identifier.contains("x86_64") {
            return .intel
        } else if identifier.contains("arm64") {
            return .appleSilicon
        } else {
            return .unknown
        }
    }
}
