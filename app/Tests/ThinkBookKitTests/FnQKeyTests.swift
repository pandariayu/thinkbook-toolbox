import XCTest
@testable import ThinkBookKit

final class FnQKeyTests: XCTestCase {
    override func setUp() { FnQKey.vpcBit = nil }
    override func tearDown() { FnQKey.vpcBit = nil }

    func testG4WEID() {
        XCTAssertTrue(FnQKey.isFnQ(0xF4, model: .g4IRH))
        XCTAssertFalse(FnQKey.isFnQ(0xF5, model: .g4IRH))          // brightness
        XCTAssertEqual(FnQKey.bits(0xF4), 0)
        // The G4 has no built-in bit: a bit-0 event isn't Fn+Q there.
        XCTAssertFalse(FnQKey.isFnQ(0x0001 << 16, model: .g4IRH))
    }

    func testG6BuiltInBit0() {
        // Measured on the G6 ADR (#1): Fn+Q = bit 0, brightness = bit 4.
        XCTAssertEqual(FnQKey.builtInBit(for: .g6ADR), 0)
        XCTAssertTrue(FnQKey.isFnQ(0x0001 << 16, model: .g6ADR))
        XCTAssertFalse(FnQKey.isFnQ(0x0010 << 16, model: .g6ADR))   // brightness
        XCTAssertFalse(FnQKey.isFnQ(0x1000 << 16, model: .g6ADR))   // bit 12 seen at boot
        XCTAssertTrue(FnQKey.isFnQ(0xF4, model: .g6ADR))            // WEID path still works
    }

    func testOtherModelsNeedTheStoredBit() {
        let code: UInt32 = 0x2000 << 16                              // bit 13, WEID 0
        XCTAssertFalse(FnQKey.isFnQ(code, model: .other))
        FnQKey.vpcBit = 13
        XCTAssertTrue(FnQKey.isFnQ(code, model: .other))
        XCTAssertFalse(FnQKey.isFnQ(0x0002 << 16, model: .other))
    }

    func testStoredBitOverridesBuiltIn() {
        FnQKey.vpcBit = 4
        XCTAssertEqual(FnQKey.effectiveBit(for: .g6ADR), 4)
        XCTAssertTrue(FnQKey.isFnQ(0x0010 << 16, model: .g6ADR))
        XCTAssertFalse(FnQKey.isFnQ(0x0001 << 16, model: .g6ADR))
    }

    func testOutOfRangeBitIsIgnored() {
        FnQKey.vpcBit = 16
        XCTAssertNil(FnQKey.vpcBit)
    }

    func testDescribe() {
        XCTAssertEqual(FnQKey.describe(0xF4), "WEID 0xF4")
        XCTAssertEqual(FnQKey.describe(0x2001 << 16), "VPC bits 0x2001 (bit 0, 13)")
        XCTAssertEqual(FnQKey.describe(0), "VPC bits 0x0000 (none)")
    }
}
