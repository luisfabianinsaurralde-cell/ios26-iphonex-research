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

- `mach_timebase_info_data_t`: dos campos `uint32_t`, `numer` y `denom`, con offsets 0 y 4, tamaño total 8 bytes y alineación 4 bytes.
- `pid_t`: entero con signo de 32 bits.
- `uid_t`: entero sin signo de 32 bits.
- `uint64_t`: entero sin signo de 64 bits.
- Referencia de puntero: valor ilustrativo de 64 bits, sin apuntar a memoria real.

El laboratorio serializa muestras ilustrativas en little-endian y verifica que el número de bytes coincida con el tamaño modelado. También muestra las firmas C de cuatro APIs de referencia, su modelo de argumentos y el tipo de retorno.

Este hito NO implementa un ABI invitado funcional. No ejecuta instrucciones ARM64, no llama a Mach/BSD, no crea memoria invitada, no traduce syscalls, no carga binarios ni comprueba compatibilidad con un firmware o una compilación concreta de iOS 26. Es un modelo de datos y documentación ejecutado localmente por la app.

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

## Referencias técnicas

- Apple, Writing ARM64 code for Apple platforms: https://developer.apple.com/documentation/xcode/writing-arm64-code-for-apple-platforms
- XNU, `mach_timebase_info_data_t`: https://github.com/apple-oss-distributions/xnu/blob/main/osfmk/mach/mach_time.h
- XNU, tipos Darwin `pid_t` y `uid_t`: https://github.com/apple-oss-distributions/xnu/blob/main/bsd/sys/_types.h
