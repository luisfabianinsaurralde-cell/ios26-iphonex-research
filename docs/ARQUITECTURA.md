# Arquitectura y límites actuales

## Fase 0: app anfitriona

La primera compilación contiene una aplicación SwiftUI normal. Su función es verificar el flujo de trabajo Windows → GitHub → macOS/Xcode y establecer un destino mínimo de iOS 16.0.

## Qué no hace

- No arranca un segundo kernel.
- No ejecuta un root filesystem de iOS 26.
- No proporciona una máquina virtual ni un traductor de llamadas XNU.
- No instala aplicaciones dentro de un sistema invitado.
- No evita la firma de código, el sandbox ni las políticas de ejecución de iOS.

## Riesgos técnicos que la investigación debe resolver

1. Modelo de procesos e hilos disponible para una aplicación iOS ordinaria.
2. Memoria virtual y transiciones entre código anfitrión y código invitado dentro de las restricciones de iOS.
3. Interfaz de llamadas BSD/Mach y compatibilidad ABI para la compilación concreta de iOS 26 elegida.
4. Frameworks, servicios y controladores que requieren hardware o servicios de sistema no expuestos a aplicaciones de terceros.
5. Distribución, firma y permisos legítimos para probar en el dispositivo.

## Próximos hitos medibles

- Hito 0: workflow compila el target iOS Simulator y el target genérico iOS.
- Hito 1: app anfitriona se instala y abre en el iPhone X mediante firma legítima.
- Hito 2: prototipo separado de laboratorio que prueba estructuras de datos y despacho de llamadas simuladas, sin ejecutar firmware de Apple.
- Hito 3: evaluación documentada de viabilidad antes de considerar cualquier ejecución de código invitado.
