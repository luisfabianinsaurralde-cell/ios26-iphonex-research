# iOS 26 / iPhone X Research

Proyecto de investigación para estudiar, con pruebas reproducibles, qué partes de un entorno de compatibilidad podrían ejecutarse en un iPhone X (A11, iPhone10,6).

> **Estado real:** este repositorio contiene una app anfitriona SwiftUI, un laboratorio de despacho simulado y una compilación automatizada. No ejecuta, virtualiza ni emula iOS 26. No modifica el firmware ni el arranque del iPhone.

## Objetivos de esta etapa

- Verificar que podemos generar una app iOS nativa desde Windows usando GitHub Actions en macOS.
- Mantener iOS 16.0 como deployment target para que la app anfitriona pueda instalarse en el iPhone X con iOS 16.7.16, una vez firmada con un método legítimo.
- Registrar claramente la versión del sistema anfitrión y el estado del prototipo.
- Probar un modelo de selección y despacho de operaciones invitadas usando únicamente resultados sintéticos.

## Laboratorio de despacho simulado

La pantalla A11 Lab ofrece cuatro operaciones de referencia relacionadas con APIs Mach/BSD. Al ejecutarlas, devuelve valores fijos de demostración. No llama al kernel, no ejecuta código invitado y no consulta firmware de Apple. Su propósito es validar la estructura del laboratorio antes de implementar pruebas más rigurosas.

## Estructura

- Sources/: aplicación SwiftUI y laboratorio simulado.
- project.yml: definición del proyecto para XcodeGen.
- .github/workflows/ios-build.yml: compilación en un runner macOS con Xcode 16.4.
- docs/ARQUITECTURA.md: límites y próximos hitos de investigación.

## Compilación automática

Cada push a main, o una ejecución manual desde Actions, ejecuta la generación del proyecto Xcode y compila para el simulador y para el destino genérico iOS. La compilación de dispositivo es **sin firma**; sirve para validar el código, no para instalarlo directamente.

El workflow publica la app del simulador como artefacto. Esa app no se puede instalar en un iPhone físico.

## Seguridad y alcance

No guardar en este repositorio firmware IPSW, imágenes de sistema, claves, certificados, datos personales del dispositivo ni archivos extraídos del firmware. No se incluye ningún mecanismo para evadir la firma de código, el sandbox o las protecciones de iOS.
