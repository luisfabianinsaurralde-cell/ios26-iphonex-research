# Arquitectura y límites actuales

## Fase 0: app anfitriona

La primera compilación contiene una aplicación SwiftUI normal. Su función es verificar el flujo de trabajo Windows → GitHub → macOS/Xcode y establecer un destino mínimo de iOS 16.0.

## Hito 1: laboratorio de despacho simulado

La app contiene un selector de cuatro operaciones de referencia relacionadas con APIs Mach/BSD y devuelve respuestas sintéticas deterministas. Esto permite comprobar la separación entre selección, despacho y resultado sin invocar el kernel anfitrión.

El laboratorio simulado NO:
- ejecuta llamadas Mach o BSD reales;
- crea procesos invitados;
- ejecuta binarios Mach-O;
- carga firmware, dyld shared cache ni componentes extraídos de un IPSW;
- implementa XNU, SpringBoard o servicios de iOS 26.

Los valores devueltos son datos ficticios de demostración. No deben interpretarse como mediciones del dispositivo ni como resultados obtenidos de iOS 26.

## Hito 2: diagnóstico real del anfitrión

La app consulta APIs públicas del proceso iOS que la está ejecutando:
- `mach_absolute_time` para medir un intervalo corto de la propia consulta;
- `mach_timebase_info` para obtener la fracción de conversión de ticks a nanosegundos;
- `getpid` para obtener el PID del proceso anfitrión;
- `getuid` para obtener el UID del proceso anfitrión.

Los resultados se identifican con `source = ios_host` y se muestran localmente. No representan llamadas de un sistema invitado ni proceden de iOS 26. El uso de `mach_absolute_time` se declara en `Resources/PrivacyInfo.xcprivacy` con el motivo `35F9.1`, para medir tiempo transcurrido entre eventos que ocurren dentro de la app.

## Qué no hace el proyecto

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

## Seguridad y alcance

No guardar en este repositorio firmware IPSW, imágenes de sistema, claves, certificados, datos personales del dispositivo ni archivos extraídos del firmware. No se incluye ningún mecanismo para evadir la firma de código, el sandbox o las protecciones de iOS.
