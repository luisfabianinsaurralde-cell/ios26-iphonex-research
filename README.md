# A11Lab — Fase 3: modelo ABI ARM64

Esta actualización agrega un laboratorio estático de compatibilidad ABI ARM64 a la app anfitriona ya existente.

## Qué incluye

- Perfil de referencia ARM64 / LP64, con tipos y alineaciones documentados para Apple ARM64.
- Layout de `mach_timebase_info_data_t` (`numer` y `denom`, ambos `uint32_t`).
- Modelos escalares `pid_t`, `uid_t`, `uint64_t` y una referencia de puntero de 64 bits.
- Serialización local de valores ilustrativos a bytes little-endian y comprobación de longitud.
- Firmas de referencia de `mach_absolute_time`, `mach_timebase_info`, `getpid` y `getuid`, con modelo de argumentos y tipo de retorno.

## Límites

Este laboratorio no implementa un ABI invitado completo. No ejecuta llamadas Mach/BSD, no invoca el kernel, no crea memoria o punteros invitados, no carga binarios, no interpreta código ARM64 y no valida compatibilidad con una compilación concreta de iOS 26. Los valores serializados son ejemplos estáticos creados dentro de la app.

El diagnóstico del anfitrión y el laboratorio simulado de las fases anteriores permanecen separados.

## Referencias técnicas

- Apple, Writing ARM64 code for Apple platforms: https://developer.apple.com/documentation/xcode/writing-arm64-code-for-apple-platforms
- XNU, definición de `mach_timebase_info_data_t`: https://github.com/apple-oss-distributions/xnu/blob/main/osfmk/mach/mach_time.h
- XNU, tipos Darwin `pid_t` y `uid_t`: https://github.com/apple-oss-distributions/xnu/blob/main/bsd/sys/_types.h
