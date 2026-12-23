# Fase 4 — Evaluación de compatibilidad de iOS 26 con iPhone X (A11)

**Fecha de revisión:** 23 de diciembre de 2026
**Dispositivo de referencia:** iPhone X A1901 · `iPhone10,6` · A11 Bionic · plataforma `t8015`
**Sistema anfitrión comprobado por el proyecto:** iOS 16.7.16 · build `20H392`
**Estado:** evaluación documental; no se ha intentado modificar el firmware ni el arranque.

## 1. Resumen ejecutivo

Apple no incluye al iPhone X entre los modelos compatibles con iOS 26. La guía oficial actual de Apple para iOS 26.5 enumera modelos desde iPhone 11 y iPhone SE (2.ª generación), además de modelos posteriores; iPhone X no aparece en esa lista. Esta es una conclusión de **falta de soporte oficial**, no una afirmación de que cada detalle interno del hardware sea públicamente conocido.

El proyecto ha demostrado algo diferente y más limitado: una aplicación SwiftUI normal, compilada para dispositivo ARM64 y firmada para instalación, puede ejecutarse sobre el iOS 16.7.16 que ya tiene el iPhone X. También consulta algunas APIs públicas del proceso anfitrión y contiene modelos de datos ABI ilustrativos. Nada de eso arranca, virtualiza ni ejecuta iOS 26.

**Conclusión de viabilidad bajo las condiciones actuales:**

- **NO-GO:** arrancar iOS 26 como sistema operativo nativo o invitado dentro del iPhone X manteniendo intactos el firmware, la cadena de arranque, la firma de código y el sandbox, y sin privilegios de plataforma.
- **GO:** continuar la investigación reproducible en espacio de usuario: APIs públicas, ABI, estructuras, pruebas unitarias, análisis de binarios propios y una herramienta de comparación entre el anfitrión iOS 16 y modelos de interfaces documentadas.

La conclusión NO-GO se limita al objetivo de ejecutar el sistema operativo iOS 26 real en este dispositivo bajo las restricciones declaradas. No impide estudiar APIs, formatos o compatibilidad de aplicaciones en un laboratorio separado.

## 2. Matriz de compatibilidad

| Área | Hecho confirmado | Evaluación para iPhone X |
|---|---|---|
| Compatibilidad oficial | El iPhone X no figura en la lista oficial de modelos compatibles con iOS 26.5. La lista sí incluye iPhone 11 y iPhone SE (2.ª generación) como modelos antiguos compatibles. | **No compatible oficialmente.** |
| Identidad del dispositivo | El proyecto identifica el objetivo como A1901 / `iPhone10,6` / A11 / `t8015`; esos datos se basan en la identificación previa del dispositivo, no en detección dinámica de la pantalla ABI. | Identidad de referencia conocida. |
| Arquitectura de CPU | El dispositivo ejecuta la aplicación anfitriona ARM64 y el proyecto compila un destino genérico iOS para dispositivo. | ARM64 compilable **no equivale** a compatibilidad del sistema operativo. |
| RAM | La lista oficial de compatibilidad de Apple no publica un requisito general de RAM por modelo. | No usar la RAM aislada para declarar compatibilidad o incompatibilidad. |
| GPU / Metal | La aplicación anfitriona no mide el conjunto de funciones Metal ni valida los controladores de GPU de iOS 26. | Requisito exacto y compatibilidad de drivers: **no verificados** por este proyecto. |
| SEP / biometría | Apple documenta que el Secure Enclave realiza su propia cadena de arranque seguro y verifica el firmware sepOS. | No se ha demostrado compatibilidad del SEP del iPhone X con un sistema iOS 26; no se debe intentar actualizar ni sustituir firmware SEP. |
| Módem / baseband | Apple incluye el firmware de banda base entre los componentes de la cadena de arranque verificados. | No se ha verificado soporte de iPhone10,6 en iOS 26; no experimentar con firmware de módem. |
| Drivers y periféricos | La ausencia del modelo en la lista oficial significa que Apple no ofrece soporte de iOS 26 para ese teléfono. La lista no detalla qué drivers concretos faltan. | Los drivers específicos que impedirían un arranque no están auditados públicamente aquí. |
| Arranque seguro | Apple describe una cadena de confianza que verifica componentes firmados, incluidos cargadores de arranque, kernel, extensiones y firmware baseband. | Una aplicación ordinaria no sustituye esta cadena ni convierte un IPA en un sistema operativo. |
| Virtualización | La documentación de Virtualization.framework describe VMs en equipos Mac Intel y Apple silicon para invitados macOS y Linux. | No documenta una API para ejecutar una VM iOS 26 desde una app corriente en iPhone. |
| Toolchain del proyecto | El workflow actual fija Xcode 16.4; Apple indica que Xcode 16.4 incluye SDK iOS 18.5. El deployment target del proyecto es iOS 16.0. | El CI actual valida la app anfitriona para iOS 16+, no compila contra el SDK iOS 26. |

### Distinción esencial

1. **ISA / arquitectura:** indica qué instrucciones puede ejecutar la CPU.
2. **ABI:** define cómo se representan tipos, estructuras, argumentos y resultados entre componentes compilados.
3. **SDK / deployment target:** define las APIs disponibles al compilar y la versión mínima del sistema para la app.
4. **Compatibilidad de un sistema operativo:** además requiere kernel, controladores, servicios, firmware, configuración de placa y cadena de arranque para ese modelo.

Que `A11Lab.app` compile para `arm64` y se ejecute en iOS 16 no prueba que un kernel, un root filesystem ni los servicios de iOS 26 sean compatibles con `iPhone10,6`.

## 3. Arquitectura por capas

### 3.1 Arranque y confianza

Modelo conceptual simplificado documentado por Apple:

`Boot ROM → iBoot → kernel de iOS → launchd → servicios del sistema → SpringBoard`

Cada transición relevante participa en una cadena de confianza. Apple documenta la verificación criptográfica de cargadores de arranque, kernel, extensiones de kernel y firmware de banda base. El Secure Enclave ejecuta su propio proceso de arranque seguro y verifica sepOS.

Este proyecto **no** modifica, reemplaza ni inspecciona de forma invasiva esos componentes. No se realizarán experimentos de flasheo, restauración, modificación de boot arguments, carga de kernels, sustitución de trust caches ni cambios de firmware.

### 3.2 Kernel y espacio de usuario

XNU combina componentes Mach y BSD. Una aplicación iOS normal puede estudiar las APIs públicas que Apple expone y las llamadas permitidas dentro de su proceso. El hecho de que una interfaz exista en el código abierto de XNU no significa que cualquier app tenga permiso para usarla ni que esa interfaz sea un contrato público estable.

El proyecto puede medir APIs públicas como `mach_absolute_time`, `mach_timebase_info`, `getpid` y `getuid` en su proceso anfitrión. No puede inferir desde esas mediciones que controle otros procesos, acceda al kernel como invitado o pueda sustituir servicios de iOS.

### 3.3 Firma y sandbox

Apple exige firma de código para ejecutar aplicaciones en iOS. Los entitlements conceden capacidades concretas; no son permisos genéricos para obtener control del sistema. La firma del IPA de A11Lab permite instalar **esa aplicación anfitriona**. No permite instalar un kernel ni cargar un sistema operativo alternativo.

### 3.4 Virtualización

Virtualization.framework se documenta para crear y administrar máquinas virtuales en Mac Intel y Apple silicon, con invitados macOS o Linux. Esa documentación no ofrece una ruta para convertir una app de iPhone en un hipervisor ni para ejecutar iOS 26 como invitado en el iPhone X.

QEMU/UTM pueden servir para aprender emulación de máquinas genéricas en un PC, pero una VM ARM genérica no reproduce por sí sola el SoC, el SEP, los controladores, la configuración de placa ni la cadena de confianza de un iPhone real.

## 4. Auditoría del repositorio actual

La revisión se basa en los archivos de `main` consultados para esta fase:

- `Sources/ContentView.swift`: pantalla SwiftUI, diagnóstico del anfitrión, identificación de referencia del iPhone X y conexión de los laboratorios.
- `Sources/GuestCallLabView.swift`: consultas públicas del proceso anfitrión separadas de respuestas sintéticas de referencia.
- `Sources/ABICompatibilityLabView.swift`: modelo estático de tamaños, alineaciones, offsets y bytes de ejemplo; no asigna memoria invitada ni ejecuta instrucciones ARM64.
- `project.yml`: deployment target iOS 16.0; incluye las fuentes de `Sources`.
- `.github/workflows/ios-build.yml`: Xcode 16.4, compilación de simulador, compilación genérica de dispositivo sin firma y empaquetado del IPA.

### Pendiente del Hito ABI

La vista de firmas de llamadas todavía describe resultados de 32 bits conceptualmente en `x0`. Debe revisarse para representar el valor devuelto en `w0` (la vista de 32 bits del registro `x0`) cuando corresponda, y `x0` para resultados enteros de 64 bits. Esta corrección queda registrada como pendiente y no se considera resuelta en esta fase.

También conviene que una siguiente iteración compare los layouts modelados con `MemoryLayout` y pruebas unitarias compiladas para el target ARM64 real. Hasta entonces, los offsets y bytes de la pantalla siguen siendo ejemplos del modelo, no una prueba completa de compatibilidad con un sistema invitado.

## 5. Proyectos comparativos: qué aportan y qué no

| Proyecto | Qué estudia o proporciona | Aplicación al objetivo |
|---|---|---|
| iDroid | Proyecto que plantea ejecutar componentes de sistemas Apple en un entorno Android con una capa propia que atiende interfaces del kernel. | Referencia conceptual sobre compatibilidad de interfaces; no es una app iOS de iPhone ni una ruta directa para iPhone X. |
| Darling | Capa de compatibilidad para ejecutar software de macOS en Linux. | Útil como ejemplo de reimplementación de APIs de usuario; no es iOS 26 ni ofrece UIKit/iOS completo. |
| touchHLE | Reimplementación de alto nivel para aplicaciones y juegos antiguos de iOS. | Demuestra emulación selectiva de APIs; no arranca el sistema operativo iOS. |
| QEMU | Emulador y virtualizador de máquinas y arquitecturas genéricas. | Útil para aprender ARM y probar sistemas invitados genéricos; no contiene automáticamente el hardware/firmware privado de un iPhone. |
| UTM | Interfaz de virtualización/emulación basada en tecnologías como QEMU. | Puede ayudar a estudiar invitados genéricos compatibles; no equivale a ejecutar iOS 26 en iPhone X. |
| Corellium | Plataforma comercial de hardware ARM virtualizado y entornos de investigación. | Referencia de infraestructura especializada; no es un hipervisor instalable como app normal en este iPhone. |

Los proyectos se citan como referencias de arquitectura, no como instrucciones de instalación ni como recomendaciones para alterar las protecciones del dispositivo.

## 6. Hoja de ruta revisada

| Hito | Objetivo | Prueba verificable | Estado / dificultad |
|---|---|---|---|
| Fase 0 | App anfitriona y CI | IPA firmado se instala y abre en iPhone X; builds reproducibles. | Completada · baja. |
| Fase 1 | Despacho sintético | Las cuatro opciones muestran sus respuestas ficticias. | Completada · baja. |
| Fase 2 | Diagnóstico del anfitrión | Las APIs públicas devuelven valores locales identificados como `ios_host`. | Completada · baja. |
| Fase 3 | Modelo ABI ARM64 | La app muestra layouts y serializa ejemplos. Corregir después w0/x0 y añadir comprobaciones automáticas. | Prototipo completado; validación pendiente · media. |
| Fase 4 | Evaluación de compatibilidad | Este documento, matriz de evidencias y decisión de viabilidad. | En curso hasta integrar y revisar este documento · media. |
| Fase 5 | Validación automatizada de ABI | XCTest para tamaños, alineaciones, offsets, codificación little-endian y firmas tipadas; ejecución en CI. | Próximo hito · media. |
| Fase 6 | Inventario de capacidades del anfitrión | Pruebas pequeñas de APIs públicas, resultados con versión de iOS y dispositivo, sin permisos especiales. | Futuro · media. |
| Fase 7 | Informe final Go/No-Go | Evidencia reproducible, límites conocidos y conclusión sobre el objetivo original. | Futuro · baja/media. |

## 7. Criterio Go / No-Go

### NO-GO para un iOS 26 real en este iPhone X

La lista oficial de Apple no incluye iPhone X. La documentación de Apple sobre Secure Boot y firma muestra que arrancar un sistema operativo requiere componentes y confianza de plataforma, no solo un binario `arm64`. La documentación de virtualización de Apple tampoco ofrece un hipervisor iOS para apps ordinarias de iPhone.

Por tanto, bajo las condiciones del proyecto —mantener iOS 16.7.16, no modificar firmware/arranque, no evadir firma ni sandbox y no depender de privilegios no concedidos— no existe una ruta oficial o documentada para arrancar iOS 26 como sistema invitado real en el iPhone X. No se debe seguir invirtiendo en un supuesto motor de arranque iOS 26 para este dispositivo sin nueva evidencia verificable que cambie esas premisas.

### GO para investigación segura y medible

Sí se puede continuar con:

- Comparar APIs públicas disponibles entre versiones de iOS usando apps de prueba propias.
- Validar estructuras y ABI con `MemoryLayout`, XCTest y compilaciones ARM64.
- Construir un modelo de llamadas y datos claramente marcado como simulación.
- Inspeccionar los propios artefactos de compilación con herramientas estándar de Apple.
- Documentar qué interfaces no están disponibles para una app corriente.

## 8. Herramientas y CI

El flujo actual Windows → GitHub → runner macOS/Xcode es válido para una app SwiftUI. Xcode 16.4 aporta el SDK iOS 18.5; por eso el workflow actual no debe describirse como una compilación con el SDK iOS 26. Apple publica requisitos separados para Xcode 26 y sus SDK. Si más adelante se prueba el SDK iOS 26, debe añadirse como una matriz nueva de CI y conservar el target de despliegue iOS 16 para no perder la app anfitriona.

Pruebas recomendadas para el siguiente hito:

1. XCTest de layouts modelados y comparación con `MemoryLayout` de tipos reales disponibles en SDK.
2. Pruebas de serialización little-endian con casos conocidos y longitudes esperadas.
3. Build de simulador y build genérico de dispositivo en CI.
4. Registrar versión Xcode, SDK, deployment target y arquitectura del artefacto en cada ejecución.
5. Inspeccionar solo los artefactos creados por el propio proyecto; no cargar firmware ni binarios de sistema extraídos.

## 9. Referencias primarias

Consultadas el **23 de diciembre de 2026**. La fecha de consulta no debe confundirse con la fecha de publicación original de una guía.

1. Apple Support — [Modelos de iPhone compatibles con iOS 26](https://support.apple.com/guide/iphone/iphone-models-compatible-with-ios-26-iphe3fa5df43/26). La página identifica los modelos compatibles con iOS 26.5; iPhone X no figura.
2. Apple Platform Security — [Boot process for iPad and iPhone devices](https://support.apple.com/guide/security/boot-process-for-ipad-and-iphone-devices-secb3000f149/web). Describe Boot ROM, verificación de iBoot, kernel, componentes firmados y arranque seguro del Secure Enclave.
3. Apple Support — [App code signing process in iOS](https://support.apple.com/guide/security/app-code-signing-process-in-ios-ipad-os-and-vision-os-sec7c917bf14/web). Describe la firma obligatoria del código ejecutable en iOS.
4. Apple Developer — [Virtualization](https://developer.apple.com/documentation/virtualization). Describe VMs en Mac Intel y Apple silicon para invitados macOS y Linux.
5. Apple Developer — [Writing ARM64 code for Apple platforms](https://developer.apple.com/documentation/xcode/writing-arm64-code-for-apple-platforms). Describe convenciones de ARM64 específicas de plataformas Apple.
6. Apple Developer — [Xcode system requirements](https://developer.apple.com/xcode/system-requirements). Tabla de versiones de Xcode, SDKs y deployment targets; Xcode 16.4 incluye SDK iOS 18.5.
7. Apple Open Source — [XNU](https://github.com/apple-oss-distributions/xnu). Código fuente público del kernel XNU; su presencia pública no concede a una app permisos de kernel.
8. iDroid — [sitio del proyecto](https://idroid.run/).
9. Darling — [sitio del proyecto](https://www.darlinghq.org/).
10. touchHLE — [repositorio del proyecto](https://github.com/touchHLE/touchHLE).
11. QEMU — [documentación del proyecto](https://www.qemu.org/docs/master/).
12. UTM — [sitio del proyecto](https://getutm.app/).
13. Corellium — [virtual hardware](https://www.corellium.com/).

## 10. Registro de incertidumbres

- La lista pública de compatibilidad confirma que iPhone X no está soportado, pero no publica una lista completa de cada driver, firmware o subsistema retirado.
- Este proyecto no ha medido el conjunto de funciones Metal del A11 frente a todos los requisitos internos de iOS 26.
- No se ha demostrado ni se afirma aquí una carencia específica de extensiones de virtualización en el A11; lo que sí se confirma es que Apple no documenta Virtualization.framework como función de una app iOS anfitriona.
- No se ha intentado arrancar un kernel alternativo ni se realizará bajo las restricciones actuales.
- El modelo ABI de Fase 3 aún necesita la corrección documentada de los registros de retorno de 32 bits y pruebas automáticas contra el compilador.

---

**Estado final de esta fase:** el objetivo de arrancar iOS 26 real en iPhone X queda clasificado como **NO-GO bajo las condiciones actuales**. El laboratorio A11Lab puede seguir como proyecto de compatibilidad de APIs/ABI en espacio de usuario, con resultados reproducibles y sin comprometer el iPhone.
