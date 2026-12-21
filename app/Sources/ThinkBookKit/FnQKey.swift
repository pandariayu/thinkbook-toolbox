import Foundation

/// Recognises Fn+Q in the VPC events the kext forwards (KextEventListener .vpc).
///
/// - G4 IRH: the firmware stores 0xF4 in EC0.WEID (EC query _Q44), and the event code is 0xF4.
/// - G6 ADR: _Q44 only sets WEID when \_SB.WM00 exists, which it doesn't there, so WEID stays 0.
///   Kext 1.5.0+ then reads the EC's VPC event registers and sends them in the upper 16 bits
///   (VPC2 << 8 | VPC1). Fn+Q is bit 0 (brightness keys are bit 4), measured with `tbctl keys`
///   by Yangcheng811 (pandariayu/thinkbook-toolbox#1).
/// - Other models: `tbctl keys` shows the bits, and `tbctl fnq-bit N` stores the bit to use. A
///   stored bit also overrides the built-in one.
public enum FnQKey {
    /// EC0.WEID for Fn+Q on firmware that sets it.
    public static let weid: UInt32 = 0xF4

    static let domain = "local.thinkbook.Toolbox"
    static let bitKey = "fnQVPCBit"

    /// The app's own defaults; tbctl (no bundle) writes the app's domain.
    static var store: UserDefaults {
        Bundle.main.bundleIdentifier == domain ? .standard : (UserDefaults(suiteName: domain) ?? .standard)
    }

    /// Fn+Q's VPC event bit for models where it's been measured.
    public static func builtInBit(for model: ThinkBookModel) -> Int? {
        switch model {
        case .g6ADR: return 0
        case .g4IRH, .other: return nil   // G4 uses WEID 0xF4
        }
    }

    /// The bit in use: the one stored with `tbctl fnq-bit`, else the model's built-in one.
    public static func effectiveBit(for model: ThinkBookModel = .current) -> Int? {
        vpcBit ?? builtInBit(for: model)
    }

    /// The VPC event bit (0–15) stored with `tbctl fnq-bit`, if any.
    public static var vpcBit: Int? {
        get {
            guard let n = store.object(forKey: bitKey) as? Int, (0...15).contains(n) else { return nil }
            return n
        }
        set {
            if let n = newValue, (0...15).contains(n) { store.set(n, forKey: bitKey) } else { store.removeObject(forKey: bitKey) }
        }
    }

    /// VPC event bits carried by an event code (0 when the code is a WEID).
    public static func bits(_ code: UInt32) -> UInt32 { code & 0xFFFF == 0 ? code >> 16 : 0 }

    public static func isFnQ(_ code: UInt32, model: ThinkBookModel = .current) -> Bool {
        if code == weid { return true }
        guard let bit = effectiveBit(for: model) else { return false }
        return bits(code) & (1 << UInt32(bit)) != 0
    }

    /// For `tbctl keys`: "WEID 0xF4" or "bits 0x2000 (13)".
    public static func describe(_ code: UInt32) -> String {
        let b = bits(code)
        guard b != 0 || code == 0 else { return String(format: "WEID 0x%02X", code) }
        let set = (0..<16).filter { b & (1 << UInt32($0)) != 0 }.map(String.init).joined(separator: ", ")
        return String(format: "VPC bits 0x%04X", b) + (set.isEmpty ? " (none)" : " (bit \(set))")
    }
}
