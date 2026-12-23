# A11Lab — Investigación de compatibilidad iOS 26 / iPhone X

Proyecto experimental para estudiar, con pruebas reproducibles, qué interfaces y modelos de compatibilidad pueden investigarse en un iPhone X (A1901, `iPhone10,6`, A11, `t8015`).

> **Estado real:** el repositorio contiene una app anfitriona SwiftUI, diagnóstico de APIs públicas del iOS anfitrión, un laboratorio de despacho simulado y un modelo educativo ABI ARM64. No ejecuta, virtualiza ni emula iOS 26. No modifica el firmware ni el arranque del iPhone.

## Fases completadas y estado

- **Fase 0 — app anfitriona:** verifica el flujo Windows → GitHub Actions → macOS/Xcode y una aplicación nativa con deployment target iOS 16.0.
- **Fase 1 — despacho simulado:** cuatro operaciones de referencia devuelven respuestas sintéticas; no llaman al kernel.
- **Fase 2 — diagnóstico del anfitrión:** la app consulta `mach_absolute_time`, `mach_timebase_info`, `getpid` y `getuid` en el proceso anfitrión. Los resultados se identifican como `source = ios_host`.
- **Fase 3 — modelo ABI ARM64:** representa tipos, tamaños, alineaciones, offsets y bytes little-endian. No crea memoria invitada ni ejecuta instrucciones ARM64.
- **Fase 4 — compatibilidad iOS 26 / iPhone X:** incorpora matriz de compatibilidad, arquitectura por capas, auditoría, incertidumbres y decisión Go/No-Go en `docs/COMPATIBILIDAD_IOS26_IPHONEX.md`.

## Conclusión actual

La guía oficial de Apple para iOS 26.5 no incluye al iPhone X entre los modelos compatibles. Bajo las condiciones actuales del proyecto —mantener iOS 16.7.16 intacto y no modificar firmware/arranque ni evadir firma o sandbox— la ejecución de iOS 26 como sistema real en el iPhone X se considera **NO-GO**. Continúa siendo viable investigar APIs públicas, ABI, pruebas unitarias y compatibilidad de aplicaciones en espacio de usuario.

## Laboratorios y límites

- Diagnóstico del anfitrión: consulta únicamente APIs del iOS que ejecuta A11Lab.
- Laboratorio simulado: cuatro operaciones con resultados fijos de demostración.
- Laboratorio ABI: modelos estáticos de referencia; los bytes son muestras ilustrativas.

La nota ABI pendiente es revisar la representación conceptual de retornos de 32 bits en `w0` y de 64 bits en `x0`, además de validar los layouts con `MemoryLayout` y pruebas XCTest.

## Compilación automática

Cada push a `main` ejecuta XcodeGen y compila la aplicación para simulador y para el destino genérico iOS. El workflow fija Xcode 16.4, que usa el SDK iOS 18.5; el deployment target de la app es iOS 16.0. El IPA de dispositivo se empaqueta sin firma y necesita firma legítima antes de instalarse.

## Seguridad y alcance

No guardar en este repositorio firmware IPSW, imágenes de sistema, claves, certificados, datos personales del dispositivo ni archivos extraídos del firmware. No se incluye ningún mecanismo para evadir la firma de código, el sandbox o las protecciones de iOS. Las pruebas se mantienen en espacio de usuario y usan APIs públicas y artefactos propios.

## Referencias principales

- [Apple — modelos compatibles con iOS 26](https://support.apple.com/guide/iphone/iphone-models-compatible-with-ios-26-iphe3fa5df43/26)
- [Apple Platform Security — proceso de arranque de iPhone](https://support.apple.com/guide/security/boot-process-for-ipad-and-iphone-devices-secb3000f149/web)
- [Apple — firma de código en iOS](https://support.apple.com/guide/security/app-code-signing-process-in-ios-ipad-os-and-vision-os-sec7c917bf14/web)
- [Apple — Virtualization framework](https://developer.apple.com/documentation/virtualization)
- [Apple — código ARM64 para plataformas Apple](https://developer.apple.com/documentation/xcode/writing-arm64-code-for-apple-platforms)
- [Apple — requisitos de Xcode y SDK](https://developer.apple.com/xcode/system-requirements)
- [Apple Open Source — XNU](https://github.com/apple-oss-distributions/xnu)
