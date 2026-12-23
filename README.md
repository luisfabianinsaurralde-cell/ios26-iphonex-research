# iOS 26 / iPhone X Research

Proyecto de investigación para estudiar, con pruebas reproducibles, qué partes de un entorno de compatibilidad podrían ejecutarse en un iPhone X (A11, `iPhone10,6`).

> **Estado real:** este repositorio contiene únicamente una app anfitriona SwiftUI de prueba y una compilación automatizada. No ejecuta, virtualiza ni emula iOS 26. No modifica el firmware ni el arranque del iPhone.

## Objetivo de la primera etapa

- Verificar que podemos generar una app iOS nativa desde Windows usando GitHub Actions en macOS.
- Mantener iOS 16.0 como deployment target para que la app anfitriona pueda instalarse en el iPhone X con iOS 16.7.16, una vez firmada con un método legítimo.
- Registrar claramente la versión del sistema anfitrión y el estado del prototipo.

## Estructura

- `Sources/`: aplicación SwiftUI mínima.
- `project.yml`: definición del proyecto para XcodeGen.
- `.github/workflows/ios-build.yml`: compilación en un runner macOS 15 con Xcode 16.4.
- `docs/ARQUITECTURA.md`: límites y próximos hitos de investigación.

## Compilación automática

Cada push a `main`, o una ejecución manual desde Actions, ejecuta la generación del proyecto Xcode y compila para el simulador y para el destino genérico iOS. La compilación de dispositivo es **sin firma**; sirve para validar el código, no para instalarlo directamente.

El workflow publica la app del simulador como artefacto. Esa app no se puede instalar en un iPhone físico.

## Compilación local en Mac

Requiere Xcode 16.4 y XcodeGen:

```sh
brew install xcodegen
xcodegen generate --spec project.yml
xcodebuild -project iOS26Research.xcodeproj -scheme iOS26Research -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

## Seguridad y alcance

No guardar en este repositorio firmware IPSW, imágenes de sistema, claves, certificados, datos personales del dispositivo ni archivos extraídos del firmware. No se incluye ningún mecanismo para evadir la firma de código, el sandbox o las protecciones de iOS.
