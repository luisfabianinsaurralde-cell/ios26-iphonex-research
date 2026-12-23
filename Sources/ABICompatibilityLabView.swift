import SwiftUI
import Foundation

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
