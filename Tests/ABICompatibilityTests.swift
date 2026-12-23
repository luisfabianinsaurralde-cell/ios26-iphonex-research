import XCTest
import Darwin
@testable import iOS26Research

final class ABICompatibilityTests: XCTestCase {
    func testMachTimebaseInfoNativeLayout() {
        XCTAssertEqual(MemoryLayout<mach_timebase_info_data_t>.size, 8)
        XCTAssertEqual(MemoryLayout<mach_timebase_info_data_t>.alignment, 4)
        XCTAssertEqual(MemoryLayout<mach_timebase_info_data_t>.offset(of: \.numer), 0)
        XCTAssertEqual(MemoryLayout<mach_timebase_info_data_t>.offset(of: \.denom), 4)
        XCTAssertEqual(ABIRecordKind.machTimebaseInfoData.size,
                       MemoryLayout<mach_timebase_info_data_t>.size)
        XCTAssertEqual(ABIRecordKind.machTimebaseInfoData.alignment,
                       MemoryLayout<mach_timebase_info_data_t>.alignment)
    }

    func testDarwinPIDAndUIDWidths() {
        XCTAssertEqual(MemoryLayout<pid_t>.size, 4)
        XCTAssertEqual(MemoryLayout<pid_t>.alignment, 4)
        XCTAssertEqual(MemoryLayout<uid_t>.size, 4)
        XCTAssertEqual(MemoryLayout<uid_t>.alignment, 4)
        XCTAssertEqual(ABIRecordKind.pidT.size, MemoryLayout<pid_t>.size)
        XCTAssertEqual(ABIRecordKind.uidT.size, MemoryLayout<uid_t>.size)
    }

    func testLP64IntegerAndPointerWidths() {
        XCTAssertEqual(MemoryLayout<UInt64>.size, 8)
        XCTAssertEqual(MemoryLayout<UInt64>.alignment, 8)
        XCTAssertEqual(MemoryLayout<UnsafeRawPointer>.size, 8)
        XCTAssertEqual(MemoryLayout<UnsafeRawPointer>.alignment, 8)
        XCTAssertEqual(MemoryLayout<CLong>.size, 8)
        XCTAssertEqual(ABIRecordKind.uint64T.size, MemoryLayout<UInt64>.size)
        XCTAssertEqual(ABIRecordKind.pointer.size, MemoryLayout<UnsafeRawPointer>.size)
    }

    func testUInt32LittleEndianEncoding() {
        XCTAssertEqual(ABIByteEncoder.uint32(0x01020304), [0x04, 0x03, 0x02, 0x01])
    }

    func testInt32LittleEndianEncodingPreservesTwoComplementBits() {
        XCTAssertEqual(ABIByteEncoder.int32(-2), [0xFE, 0xFF, 0xFF, 0xFF])
    }

    func testUInt64LittleEndianEncoding() {
        XCTAssertEqual(
            ABIByteEncoder.uint64(0x0102030405060708),
            [0x08, 0x07, 0x06, 0x05, 0x04, 0x03, 0x02, 0x01]
        )
    }

    func testEverySampleHasItsDeclaredByteLength() {
        for record in ABIRecordKind.allCases {
            XCTAssertEqual(record.sampleBytes.count, record.size,
                           "Longitud incorrecta para \(record.rawValue)")
        }
    }

    func testMachTimebaseSampleSerialization() {
        XCTAssertEqual(
            ABIRecordKind.machTimebaseInfoData.sampleBytes,
            [0x7D, 0x00, 0x00, 0x00, 0x03, 0x00, 0x00, 0x00]
        )
    }

    func testReturnRegisterViewMatchesDeclaredWidth() {
        XCTAssertEqual(ABIReferenceCall.machAbsoluteTime.returnBitWidth, 64)
        XCTAssertEqual(ABIReferenceCall.machAbsoluteTime.returnRegisterView, .x0)
        XCTAssertEqual(ABIReferenceCall.machTimebaseInfo.returnBitWidth, 32)
        XCTAssertEqual(ABIReferenceCall.machTimebaseInfo.returnRegisterView, .w0)
        XCTAssertEqual(ABIReferenceCall.getpid.returnBitWidth, 32)
        XCTAssertEqual(ABIReferenceCall.getpid.returnRegisterView, .w0)
        XCTAssertEqual(ABIReferenceCall.getuid.returnBitWidth, 32)
        XCTAssertEqual(ABIReferenceCall.getuid.returnRegisterView, .w0)
    }
}
