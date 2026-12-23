# A11Lab — Investigación de compatibilidad iOS 26 / iPhone X

Proyecto experimental para estudiar, con pruebas reproducibles, qué interfaces y modelos de compatibilidad pueden investigarse en un iPhone X (A1901, `iPhone10,6`, A11, `t8015`).

> **Estado real:** el repositorio contiene una app anfitriona SwiftUI, diagnóstico de APIs públicas del iOS anfitrión, un laboratorio de despacho simulado y un modelo educativo ABI ARM64. No ejecuta, virtualiza ni emula iOS 26. No modifica el firmware ni el arranque del iPhone.

## Fases y estado

- **Fase 0 — app anfitriona:** verifica el flujo Windows → GitHub Actions → macOS/Xcode y una aplicación nativa con deployment target iOS 16.0.
- **Fase 1 — despacho simulado:** cuatro operaciones de referencia devuelven respuestas sintéticas; no llaman al kernel.
- **Fase 2 — diagnóstico del anfitrión:** la app consulta APIs públicas del iOS anfitrión. Los resultados se identifican como `source = ios_host`.
- **Fase 3 — modelo ABI ARM64:** representa tipos, tamaños, alineaciones, offsets y bytes little-endian. No crea memoria invitada ni ejecuta instrucciones ARM64.
- **Fase 4 — compatibilidad iOS 26 / iPhone X:** incorpora matriz de compatibilidad, arquitectura por capas, auditoría, incertidumbres y decisión Go/No-Go en `docs/COMPATIBILIDAD_IOS26_IPHONEX.md`.
- **Fase 5 — XCTest ABI:** separa el modelo en `Sources/ABIModel.swift` y añade pruebas automatizadas en `Tests/ABICompatibilityTests.swift` para layouts nativos, tipos Darwin, little-endian, longitudes y vistas de registros AArch64.

## Conclusión actual

La guía oficial de Apple para iOS 26.5 no incluye al iPhone X entre los modelos compatibles. Bajo las condiciones actuales del proyecto —mantener iOS 16.7.16 intacto y no modificar firmware/arranque ni evadir firma o sandbox— la ejecución de iOS 26 como sistema real en el iPhone X se considera **NO-GO**. Continúa siendo viable investigar APIs públicas, ABI, pruebas unitarias y compatibilidad de aplicaciones en espacio de usuario.

## Laboratorios y límites

- Diagnóstico del anfitrión: consulta únicamente APIs del iOS que ejecuta A11Lab.
- Laboratorio simulado: cuatro operaciones con resultados fijos de demostración.
- Laboratorio ABI: modelos de referencia; los bytes son muestras ilustrativas.
- Pruebas XCTest: comparan tipos/layouts del SDK anfitrión y resultados del codificador. No prueban compatibilidad de un sistema invitado iOS 26.

## Compilación y pruebas automáticas

Cada push a `main` ejecuta XcodeGen en GitHub Actions sobre `macos-15` con Xcode 16.4. Primero ejecuta XCTest en un simulador iPhone 16 con iOS 18.5; después compila el destino genérico de simulador y el destino genérico iOS. Finalmente empaqueta una IPA de dispositivo sin firma, que necesita firma legítima antes de instalarse.

## Seguridad y alcance

No guardar en este repositorio firmware IPSW, imágenes de sistema, claves, certificados, datos personales del dispositivo ni archivos extraídos del firmware. No se incluye ningún mecanismo para evadir la firma de código, el sandbox o las protecciones de iOS. Las pruebas se mantienen en espacio de usuario y usan APIs públicas y artefactos propios.

## Referencias principales

- [Apple — modelos compatibles con iOS 26](https://support.apple.com/guide/iphone/iphone-models-compatible-with-ios-26-iphe3fa5df43/26)
- [Apple Platform Security — proceso de arranque de iPhone](https://support.apple.com/guide/security/boot-process-for-ipad-and-iphone-devices-secb3000f149/web)
- [Apple — firma de código en iOS](https://support.apple.com/guide/security/app-code-signing-process-in-ios-ipad-os-and-vision-os-sec7c917bf14/web)
- [Apple — Virtualization framework](https://developer.apple.com/documentation/virtualization)
- [Apple — código ARM64 para plataformas Apple](https://developer.apple.com/documentation/xcode/writing-arm64-code-for-apple-platforms)
- [Arm — AArch64 Procedure Call Standard](https://github.com/ARM-software/abi-aa/blob/main/aapcs64/aapcs64.rst)
- [Apple Open Source — XNU](https://github.com/apple-oss-distributions/xnu)
- [XcodeGen — Project Specification](https://yonaskolb.github.io/XcodeGen/Docs/ProjectSpec.html)
