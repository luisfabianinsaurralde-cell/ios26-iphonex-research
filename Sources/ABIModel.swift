import Foundation

/// Metadatos de layout ABI de referencia. Son descripciones, no memoria invitada.
struct ABIFieldLayout: Identifiable, Equatable {
    let name: String
    let type: String
    let offset: Int
    let size: Int

    var id: String { name }
}

enum ABIByteEncoder {
    static func uint32(_ value: UInt32) -> [UInt8] {
        (0..<4).map { index in
            UInt8(truncatingIfNeeded: value >> (index * 8))
        }
    }

    static func int32(_ value: Int32) -> [UInt8] {
        uint32(UInt32(bitPattern: value))
    }

    static func uint64(_ value: UInt64) -> [UInt8] {
        (0..<8).map { index in
            UInt8(truncatingIfNeeded: value >> (index * 8))
        }
    }
}

enum ABIRecordKind: String, CaseIterable, Identifiable {
    case machTimebaseInfoData = "mach_timebase_info_data_t"
    case pidT = "pid_t"
    case uidT = "uid_t"
    case uint64T = "uint64_t"
    case pointer = "void * / uintptr_t"

    var id: String { rawValue }

    /// Tamaño de referencia del perfil Apple ARM64 LP64.
    var size: Int {
        switch self {
        case .machTimebaseInfoData: return 8
        case .pidT, .uidT: return 4
        case .uint64T, .pointer: return 8
        }
    }

    /// Alineación de referencia del perfil Apple ARM64 LP64.
    var alignment: Int {
        switch self {
        case .machTimebaseInfoData, .pidT, .uidT: return 4
        case .uint64T, .pointer: return 8
        }
    }

    var fields: [ABIFieldLayout] {
        switch self {
        case .machTimebaseInfoData:
            return [
                ABIFieldLayout(name: "numer", type: "uint32_t", offset: 0, size: 4),
                ABIFieldLayout(name: "denom", type: "uint32_t", offset: 4, size: 4)
            ]
        case .pidT:
            return [ABIFieldLayout(name: "value", type: "int32_t", offset: 0, size: 4)]
        case .uidT:
            return [ABIFieldLayout(name: "value", type: "uint32_t", offset: 0, size: 4)]
        case .uint64T:
            return [ABIFieldLayout(name: "value", type: "uint64_t", offset: 0, size: 8)]
        case .pointer:
            return [ABIFieldLayout(name: "reference", type: "uintptr_t (sample only)", offset: 0, size: 8)]
        }
    }

    var sampleDescription: String {
        switch self {
        case .machTimebaseInfoData:
            return "numer = 125, denom = 3 (valores ilustrativos)"
        case .pidT:
            return "pid_t = 1234 (valor ilustrativo; no es el PID del iPhone)"
        case .uidT:
            return "uid_t = 42 (valor ilustrativo; no es el UID del iPhone)"
        case .uint64T:
            return "value = 0x0102030405060708 (valor ilustrativo)"
        case .pointer:
            return "0x0000000100001000 (referencia ilustrativa; no apunta a memoria real)"
        }
    }

    var sampleBytes: [UInt8] {
        switch self {
        case .machTimebaseInfoData:
            return ABIByteEncoder.uint32(125) + ABIByteEncoder.uint32(3)
        case .pidT:
            return ABIByteEncoder.int32(1234)
        case .uidT:
            return ABIByteEncoder.uint32(42)
        case .uint64T:
            return ABIByteEncoder.uint64(0x0102030405060708)
        case .pointer:
            return ABIByteEncoder.uint64(0x0000000100001000)
        }
    }

    var sampleHex: String {
        sampleBytes.map { String(format: "%02X", $0) }.joined(separator: " ")
    }
}

enum ABIReturnRegisterView: String {
    case w0 = "w0 (32 bits inferiores de x0)"
    case x0 = "x0 (64 bits)"
}

enum ABIReferenceCall: String, CaseIterable, Identifiable {
    case machAbsoluteTime = "mach_absolute_time"
    case machTimebaseInfo = "mach_timebase_info"
    case getpid = "getpid"
    case getuid = "getuid"

    var id: String { rawValue }

    var signature: String {
        switch self {
        case .machAbsoluteTime:
            return "uint64_t mach_absolute_time(void)"
        case .machTimebaseInfo:
            return "kern_return_t mach_timebase_info(mach_timebase_info_t info)"
        case .getpid:
            return "pid_t getpid(void)"
        case .getuid:
            return "uid_t getuid(void)"
        }
    }

    var returnBitWidth: Int {
        switch self {
        case .machAbsoluteTime: return 64
        case .machTimebaseInfo, .getpid, .getuid: return 32
        }
    }

    /// x0 es el registro de resultado; w0 es su vista inferior de 32 bits.
    var returnRegisterView: ABIReturnRegisterView {
        return returnBitWidth == 32 ? .w0 : .x0
    }

    var argumentModel: String {
        switch self {
        case .machTimebaseInfo:
            return "x0: puntero ABI de 64 bits a mach_timebase_info_data_t. Es una referencia conceptual, no una dirección real."
        case .machAbsoluteTime, .getpid, .getuid:
            return "Sin argumentos."
        }
    }

    var returnModel: String {
        let typeDescription: String
        switch self {
        case .machAbsoluteTime:
            typeDescription = "uint64_t · 8 bytes · entero sin signo"
        case .machTimebaseInfo:
            typeDescription = "kern_return_t (int32_t) · 4 bytes · entero con signo"
        case .getpid:
            typeDescription = "pid_t (int32_t) · 4 bytes · entero con signo"
        case .getuid:
            typeDescription = "uid_t (uint32_t) · 4 bytes · entero sin signo"
        }
        return "\(typeDescription) · \(returnRegisterView.rawValue)"
    }
}
