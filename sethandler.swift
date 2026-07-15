import Foundation
import CoreServices
import UniformTypeIdentifiers

// Usage:
// sethandler com.your.bundle.id .js .ts .json
// sethandler com.your.bundle.id public.source-code

guard CommandLine.arguments.count >= 3 else {
    print("Usage: sethandler <bundle_id> <ext_or_uti> [more...]")
    exit(1)
}

let bundleId = CommandLine.arguments[1]
let targets = CommandLine.arguments.dropFirst(2)

func setHandler(forUTI uti: String, bundleId: String) {
    
    let result = LSSetDefaultRoleHandlerForContentType(
        uti as CFString,
        LSRolesMask.all,
        bundleId as CFString
    )

    if result == noErr {
        print("✅ Set handler for UTI: \(uti)")
    } else {
        print("❌ Failed for UTI: \(uti) (\(result))")
    }
}

func extensionToUTI(_ ext: String) -> String? {
    let cleaned = ext.hasPrefix(".") ? String(ext.dropFirst()) : ext
    
    if let type = UTType(filenameExtension: cleaned) {
        return type.identifier
    }
    
    return nil
}

for target in targets {
    if target.hasPrefix(".") {
        // extension
        if let uti = extensionToUTI(target) {
            setHandler(forUTI: uti, bundleId: bundleId)
        } else {
            print("❌ Could not resolve UTI for extension: \(target)")
        }
    } else {
        // assume already UTI
        setHandler(forUTI: target, bundleId: bundleId)
    }
}
