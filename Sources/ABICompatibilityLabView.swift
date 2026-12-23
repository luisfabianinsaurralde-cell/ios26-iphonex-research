import SwiftUI
import Foundation

/// Describes byte layouts for reference types only.
/// It does not allocate guest memory, call the kernel, or execute guest code.
private struct ABIFieldLayout: Identifiable {
    let name: String
    let type: String
    let offset: Int
    let size: Int

    var id: String { name }
}

private enum ABIByteEncoder {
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

private enum ABIRecordKind: String, CaseIterable, Identifiable {
    case machTimebaseInfoData = "mach_timebase_info_data_t"
    case pidT = "pid_t"
    case uidT = "uid_t"
    case uint64T = "uint64_t"
    case pointer = "void * / uintptr_t"

    var id: String { rawValue }

    var size: Int {
        switch self {
        case .machTimebaseInfoData: return 8
        case .pidT, .uidT: return 4
        case .uint64T, .pointer: return 8
        }
    }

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

private enum ABIReferenceCall: String, CaseIterable, Identifiable {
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

    var argumentModel: String {
        switch self {
        case .machTimebaseInfo:
            return "x0: puntero ABI de 64 bits a mach_timebase_info_data_t. Es una referencia conceptual, no una dirección real."
        case .machAbsoluteTime, .getpid, .getuid:
            return "Sin argumentos."
        }
    }

    var returnModel: String {
        switch self {
        case .machAbsoluteTime:
            return "uint64_t · 8 bytes · entero sin signo · resultado conceptual en x0"
        case .machTimebaseInfo:
            return "kern_return_t (int32_t) · 4 bytes · entero con signo · resultado conceptual en x0"
        case .getpid:
            return "pid_t (int32_t) · 4 bytes · entero con signo · resultado conceptual en x0"
        case .getuid:
            return "uid_t (uint32_t) · 4 bytes · entero sin signo · resultado conceptual en x0"
        }
    }
}

struct ABICompatibilityLabView: View {
    @State private var selectedRecord: ABIRecordKind = .machTimebaseInfoData
    @State private var selectedCall: ABIReferenceCall = .machTimebaseInfo

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("LABORATORIO ABI ARM64")
                .font(.caption.weight(.bold))
                .tracking(1.2)
                .foregroundStyle(.secondary)

            Text("Modelo de tipos, estructuras y llamadas")
                .font(.headline)

            Text("Este laboratorio representa layouts de datos del ABI ARM64 de Apple y serializa ejemplos en bytes. No ejecuta llamadas invitadas ni utiliza memoria del sistema invitado.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 8) {
                Text("PERFIL DE REFERENCIA")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                profileRow("Arquitectura", "ARM64 / AArch64")
                profileRow("Modelo de datos", "LP64")
                profileRow("Orden de bytes", "Little-endian")
                profileRow("Puntero", "8 bytes · alineación 8")
                profileRow("Entero long", "8 bytes · alineación 8")
            }
            .padding(12)
            .background(Color.black.opacity(0.18), in: RoundedRectangle(cornerRadius: 12))

            Divider().overlay(Color.white.opacity(0.08))

            Text("LAYOUT DE TIPOS")
                .font(.caption.weight(.bold))
                .tracking(1)
                .foregroundStyle(.secondary)

            Picker("Tipo ABI", selection: $selectedRecord) {
                ForEach(ABIRecordKind.allCases) { record in
                    Text(record.rawValue).tag(record)
                }
            }
            .pickerStyle(.menu)
            .tint(.cyan)

            HStack(spacing: 10) {
                metricTile(title: "Tamaño", value: "\(selectedRecord.size) bytes")
                metricTile(title: "Alineación", value: "\(selectedRecord.alignment) bytes")
            }

            VStack(alignment: .leading, spacing: 9) {
                Text("CAMPOS Y OFFSETS")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                ForEach(selectedRecord.fields) { field in
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(field.name).font(.system(.subheadline, design: .monospaced))
                            Text(field.type).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 4)
                        Text("offset \(field.offset) · \(field.size) B")
                            .font(.system(.caption, design: .monospaced))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(12)
            .background(Color.black.opacity(0.18), in: RoundedRectangle(cornerRadius: 12))

            Text("EJEMPLO SERIALIZADO")
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)
            Text(selectedRecord.sampleDescription)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(selectedRecord.sampleHex)
                .font(.system(.footnote, design: .monospaced))
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(Color.black.opacity(0.24), in: RoundedRectangle(cornerRadius: 10))

            HStack(spacing: 8) {
                Image(systemName: selectedRecord.sampleBytes.count == selectedRecord.size ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundStyle(selectedRecord.sampleBytes.count == selectedRecord.size ? .green : .red)
                Text("Longitud del ejemplo: \(selectedRecord.sampleBytes.count) / \(selectedRecord.size) bytes")
                    .font(.caption.weight(.medium))
            }

            Divider().overlay(Color.white.opacity(0.08))

            Text("FIRMAS DE LLAMADAS DE REFERENCIA")
                .font(.caption.weight(.bold))
                .tracking(1)
                .foregroundStyle(.secondary)

            Picker("Llamada", selection: $selectedCall) {
                ForEach(ABIReferenceCall.allCases) { call in
                    Text(call.rawValue).tag(call)
                }
            }
            .pickerStyle(.menu)
            .tint(.cyan)

            Text(selectedCall.signature)
                .font(.system(.footnote, design: .monospaced))
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)

            VStack(alignment: .leading, spacing: 6) {
                Text("ARGUMENTOS MODELADOS")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                Text(selectedCall.argumentModel)
                    .font(.footnote)
                    .fixedSize(horizontal: false, vertical: true)
                Text("TIPO DE RETORNO")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
                Text(selectedCall.returnModel)
                    .font(.footnote)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(12)
            .background(Color.black.opacity(0.18), in: RoundedRectangle(cornerRadius: 12))

            Text("LÍMITE: este modelo no valida un binario iOS 26, no crea punteros reales, no accede a memoria invitada y no invoca Mach, BSD ni el kernel XNU. Los bytes mostrados son ejemplos construidos localmente.")
                .font(.caption2)
                .foregroundStyle(.orange)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 18))
    }

    private func profileRow(_ title: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).foregroundStyle(.secondary)
            Spacer(minLength: 8)
            Text(value).multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
    }

    private func metricTile(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.headline.monospacedDigit())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.black.opacity(0.18), in: RoundedRectangle(cornerRadius: 10))
    }
}
