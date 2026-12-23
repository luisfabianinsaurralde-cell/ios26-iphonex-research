import SwiftUI
import UIKit

struct ContentView: View {
    private var hostVersion: String { UIDevice.current.systemVersion }
    private var deviceFamily: String {
        UIDevice.current.userInterfaceIdiom == .phone ? "iPhone" : "Otro dispositivo Apple"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("A11 LAB")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .tracking(2.2)
                            .foregroundStyle(.cyan)
                        Text("iOS Compatibility Research")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                        Text("Entorno anfitrión de investigación para iPhone X")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.bottom, 4)

                    statusCard(
                        title: "Aplicación anfitriona",
                        value: "Funcionando",
                        detail: "Esta app SwiftUI se ejecuta sobre el iOS instalado en el dispositivo.",
                        symbol: "checkmark.circle.fill",
                        tint: .green
                    )

                    statusCard(
                        title: "Sistema invitado iOS 26",
                        value: "No implementado",
                        detail: "Todavía no existe un motor que arranque iOS 26 dentro de esta aplicación.",
                        symbol: "hourglass.circle.fill",
                        tint: .orange
                    )

                    VStack(alignment: .leading, spacing: 12) {
                        Text("DIAGNÓSTICO DEL ANFITRIÓN")
                            .font(.caption.weight(.bold))
                            .tracking(1.2)
                            .foregroundStyle(.secondary)
                        infoRow("Familia detectada", deviceFamily)
                        Divider().overlay(Color.white.opacity(0.08))
                        infoRow("Versión iOS anfitrión", hostVersion)
                        Divider().overlay(Color.white.opacity(0.08))
                        infoRow("Deployment target", "iOS 16.0")
                        Divider().overlay(Color.white.opacity(0.08))
                        infoRow("Arquitectura de ejecución", "ARM64 en iPhone")
                    }
                    .padding(16)
                    .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 18))

                    VStack(alignment: .leading, spacing: 12) {
                        Text("DISPOSITIVO OBJETIVO")
                            .font(.caption.weight(.bold))
                            .tracking(1.2)
                            .foregroundStyle(.secondary)
                        infoRow("Modelo", "iPhone X (A1901)")
                        Divider().overlay(Color.white.opacity(0.08))
                        infoRow("Identificador", "iPhone10,6")
                        Divider().overlay(Color.white.opacity(0.08))
                        infoRow("SoC", "Apple A11 Bionic")
                        Divider().overlay(Color.white.opacity(0.08))
                        infoRow("Plataforma", "t8015 · ARM64")
                        Text("Estos datos describen el dispositivo objetivo del proyecto; no se obtienen por detección automática en esta pantalla.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(16)
                    .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 18))

                    GuestCallLabView()
                    ABICompatibilityLabView()

                    Text("Esta aplicación y sus laboratorios son herramientas de investigación. No representan ni sustituyen el SpringBoard, el kernel o los servicios de iOS 26.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 2)
                }
                .padding(20)
            }
            .background(Color(red: 0.035, green: 0.045, blue: 0.07).ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
        }
        .preferredColorScheme(.dark)
    }

    private func statusCard(title: String, value: String, detail: String, symbol: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(title).font(.headline)
                Spacer(minLength: 8)
                Image(systemName: symbol).foregroundStyle(tint)
            }
            Text(value)
                .font(.title3.weight(.semibold))
                .foregroundStyle(tint)
            Text(detail)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 18))
    }

    private func infoRow(_ label: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label).foregroundStyle(.secondary)
            Spacer(minLength: 12)
            Text(value).multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
    }
}
