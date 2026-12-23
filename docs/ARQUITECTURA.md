# Arquitectura y límites actuales

## Fase 0: app anfitriona

La primera compilación contiene una aplicación SwiftUI normal. Su función es verificar el flujo Windows → GitHub → macOS/Xcode y establecer un destino mínimo de iOS 16.0.

## Hito 1: laboratorio de despacho simulado

La app contiene un selector de cuatro operaciones de referencia relacionadas con APIs Mach/BSD y devuelve respuestas sintéticas deterministas. Esto permite comprobar la separación entre selección, despacho y resultado sin invocar el kernel anfitrión.

El laboratorio simulado NO ejecuta llamadas Mach o BSD, crea procesos invitados, ejecuta binarios Mach-O, carga firmware ni implementa XNU, SpringBoard o servicios de iOS 26.

## Hito 2: diagnóstico real del anfitrión

La app consulta APIs públicas del proceso iOS que la está ejecutando: `mach_absolute_time`, `mach_timebase_info`, `getpid` y `getuid`. Los resultados se identifican con `source = ios_host` y se muestran localmente. No representan llamadas de un sistema invitado ni proceden de iOS 26.

## Hito 3: modelo estático ABI ARM64

La app agrega un modelo educativo de tipos y layouts de referencia:
- `mach_timebase_info_data_t`: dos campos `uint32_t`, `numer` y `denom`, offsets 0 y 4, tamaño 8 bytes y alineación 4 bytes.
- `pid_t`: entero con signo de 32 bits.
- `uid_t`: entero sin signo de 32 bits.
- `uint64_t`: entero sin signo de 64 bits.
- Referencia de puntero: valor ilustrativo de 64 bits, sin apuntar a memoria real.

El laboratorio serializa muestras ilustrativas en little-endian. No implementa un ABI invitado funcional, no ejecuta instrucciones ARM64 y no crea memoria invitada.

## Hito 4: evaluación de compatibilidad iOS 26 / iPhone X

La evaluación técnica se encuentra en `docs/COMPATIBILIDAD_IOS26_IPHONEX.md`. La guía oficial de Apple para iOS 26.5 no incluye iPhone X. Bajo las restricciones actuales (mantener iOS 16.7.16 intacto, sin modificar firmware/arranque ni evadir firma o sandbox), arrancar iOS 26 como sistema real en este iPhone es **NO-GO**.

## Hito 5: pruebas automatizadas ABI con XCTest

La Fase 5 separa el modelo de datos de la vista:
- `Sources/ABIModel.swift` contiene tipos, metadatos de layout, codificación little-endian y descripción de retornos AArch64.
- `Sources/ABICompatibilityLabView.swift` presenta el modelo sin duplicar su implementación.
- `Tests/ABICompatibilityTests.swift` valida layouts C del SDK anfitrión, tamaños/alineaciones Darwin, bytes de muestras y coherencia de los registros de retorno modelados.

Las pruebas consultan `MemoryLayout` para `mach_timebase_info_data_t`, `pid_t`, `uid_t`, `UInt64`, `CLong` y `UnsafeRawPointer`. Para AArch64, `x0` es el registro de resultado; `w0` es su vista inferior de 32 bits. La interfaz muestra `w0` para describir el ancho de valores de 32 bits y `x0` para valores de 64 bits.

GitHub Actions ejecuta el conjunto XCTest en el simulador iPhone 16 con iOS 18.5 usando `macos-15` y Xcode 16.4. Después construye los destinos de simulador y dispositivo y empaqueta la IPA sin firma.

**Criterio de éxito:** XCTest pasa y las compilaciones de simulador y dispositivo terminan correctamente. Esto valida el modelo frente al SDK y compilador usados por CI; no prueba compatibilidad con iOS 26 ni viabilidad de un sistema invitado.

## Qué no hace el proyecto

- No arranca un segundo kernel.
- No ejecuta un root filesystem de iOS 26.
- No proporciona una máquina virtual ni un traductor de llamadas XNU.
- No instala aplicaciones dentro de un sistema invitado.
- No evita la firma de código, el sandbox ni las políticas de ejecución de iOS.

## Seguridad y alcance

No guardar firmware IPSW, imágenes de sistema, claves, certificados, datos personales del dispositivo ni archivos extraídos del firmware. No se incluyen mecanismos para evadir la firma de código, el sandbox o las protecciones de iOS. No se harán pruebas de flasheo, restauración ni modificación del arranque.

## Referencias técnicas

- [Apple — modelos compatibles con iOS 26](https://support.apple.com/guide/iphone/iphone-models-compatible-with-ios-26-iphe3fa5df43/26)
- [Apple Platform Security — proceso de arranque de iPhone](https://support.apple.com/guide/security/boot-process-for-ipad-and-iphone-devices-secb3000f149/web)
- [Apple — firma de código en iOS](https://support.apple.com/guide/security/app-code-signing-process-in-ios-ipad-os-and-vision-os-sec7c917bf14/web)
- [Apple — Virtualization framework](https://developer.apple.com/documentation/virtualization)
- [Arm — AArch64 Procedure Call Standard](https://github.com/ARM-software/abi-aa/blob/main/aapcs64/aapcs64.rst)
- [XNU — `mach_timebase_info_data_t`](https://github.com/apple-oss-distributions/xnu/blob/main/osfmk/mach/mach_time.h)
