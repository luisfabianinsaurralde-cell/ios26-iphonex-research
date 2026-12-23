# iOS 26 / iPhone X Research

Proyecto experimental para estudiar la compatibilidad de componentes de software en un iPhone X (A11, iPhone10,6).

> **Estado real:** el repositorio contiene una app anfitriona SwiftUI, un diagnóstico de APIs públicas del iOS anfitrión y un laboratorio separado de despacho simulado. No ejecuta, virtualiza ni emula iOS 26. No modifica el firmware ni el arranque del iPhone.

## Fase 2: diagnóstico del anfitrión

La app consulta, dentro del proceso anfitrión, `mach_absolute_time`, `mach_timebase_info`, `getpid` y `getuid`. Los resultados se muestran localmente y se identifican como `source = ios_host`. No son llamadas de un sistema invitado.

El uso de `mach_absolute_time` se declara en `Resources/PrivacyInfo.xcprivacy` con el motivo de medir tiempo transcurrido entre eventos de la propia app. La aplicación no envía esos resultados a un servidor.

## Laboratorio de despacho simulado

La app conserva cuatro operaciones de referencia que devuelven respuestas fijas de demostración. No llaman al kernel para simular un sistema invitado, no ejecutan código invitado y no consultan firmware de Apple.

## Compilación automática

Cada push a `main` ejecuta XcodeGen y compila la aplicación para el simulador y para el destino genérico iOS. La IPA publicada por el workflow se compila sin firma y necesita firma legítima antes de poder instalarse.
