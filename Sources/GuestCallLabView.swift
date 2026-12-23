import SwiftUI

/// Synthetic dispatcher for testing call routing only.
/// It does not invoke Mach traps or BSD syscalls, load guest binaries, or access Apple firmware.
private enum LabOperation: String, CaseIterable, Identifiable {
    case machAbsoluteTime
    case machTimebaseInfo
    case bsdGetpid
    case bsdGetuid

    var id: String { rawValue }

    var title: String {
        switch self {
        case .machAbsoluteTime: return "Reloj Mach"
        case .machTimebaseInfo: return "Base de tiempo Mach"
        case .bsdGetpid: return "Identificador de proceso BSD"
        case .bsdGetuid: return "Identificador de usuario BSD"
        }
    }

    var apiReference: String {
        switch self {
        case .machAbsoluteTime: return "mach_absolute_time"
        case .machTimebaseInfo: return "mach_timebase_info"
        case .bsdGetpid: return "getpid"
        case .bsdGetuid: return "getuid"
        }
    }

    var explanation: String {
        switch self {
        case .machAbsoluteTime:
            return "Ejemplo de una consulta de tiempo. El laboratorio devuelve un valor fijo de demostración."
        case .machTimebaseInfo:
            return "Ejemplo de una estructura de conversión de tiempo, representada con datos sintéticos."
        case .bsdGetpid:
            return "Ejemplo de identificador de proceso invitado. No consulta el PID real del proceso anfitrión."
        case .bsdGetuid:
            return "Ejemplo de identificador de usuario invitado. No consulta la cuenta real del dispositivo."
        }
    }

    var simulatedOutput: String {
        switch self {
        case .machAbsoluteTime:
            return "ticks = 123456789\nsource = synthetic_demo_value"
        case .machTimebaseInfo:
            return "numer = 1\ndenom = 1\nsource = synthetic_demo_value"
        case .bsdGetpid:
            return "guest_pid = 1001\nsource = virtual_demo_value"
        case .bsdGetuid:
            return "guest_uid = 501\nsource = virtual_demo_value"
        }
    }
}

struct GuestCallLabView: View {
    @State private var selectedOperation: LabOperation = .machAbsoluteTime
    @State private var output: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("LAB DE DESPACHO SIMULADO")
                .font(.caption.weight(.bold))
                .tracking(1.2)
                .foregroundStyle(.secondary)

            Text("Modelo inicial de llamadas invitadas")
                .font(.headline)

            Text("Elegí una operación de referencia y ejecutá su respuesta sintética. Esta prueba valida únicamente el flujo de selección y despacho dentro de la app.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Picker("Operación", selection: $selectedOperation) {
                ForEach(LabOperation.allCases) { operation in
                    Text(operation.title).tag(operation)
                }
            }
            .pickerStyle(.menu)
            .tint(.cyan)

            HStack(alignment: .firstTextBaseline) {
                Text("API de referencia").foregroundStyle(.secondary)
                Spacer(minLength: 8)
                Text(selectedOperation.apiReference)
                    .font(.system(.subheadline, design: .monospaced))
                    .multilineTextAlignment(.trailing)
            }
            .font(.subheadline)

            Text(selectedOperation.explanation)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                output = selectedOperation.simulatedOutput
            } label: {
                Label("Ejecutar operación simulada", systemImage: "play.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.cyan)

            if let output = output {
                VStack(alignment: .leading, spacing: 8) {
                    Text("RESULTADO SINTÉTICO")
                        .font(.caption.weight(.bold))
                        .tracking(1)
                        .foregroundStyle(.secondary)
                    Text(output)
                        .font(.system(.footnote, design: .monospaced))
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(12)
                .background(Color.black.opacity(0.22), in: RoundedRectangle(cornerRadius: 12))
            }

            Text("Límite: no ejecuta código invitado ni llama al kernel XNU. Los valores no proceden de iOS 26.")
                .font(.caption2)
                .foregroundStyle(.orange)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 18))
    }
}
