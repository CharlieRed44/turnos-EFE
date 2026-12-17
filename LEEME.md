# Turnos EFE: iPhone (.ipa) y Android (.apk)

App para organizar la rotación **4 Día (07–19) · 4 Descanso · 4 Noche (23–07) · 1 Reposo · 3 Descanso**.
Calcula horas extra, horas nocturnas (22:00–07:00, más un bono de 9 h en el Reposo y en el 1.er Descanso) y horas en feriados de Chile.
En días sin turno se pueden registrar horas trabajadas con **motivo y justificación obligatoria**, y luego enviar un informe del período.

```
ios/       App nativa SwiftUI (iOS 16+) y script para generar la .ipa firmada
android/   App Android que lleva dentro la app web (funciona sin internet)
web/       La app web (la misma que en Claude); el APK se arma con este archivo
.github/   Compilación automática del APK en GitHub
```

---

## iPhone: generar la .ipa con tu firma de desarrollador

Necesitas un **Mac con Xcode** (desde la App Store) y tu **Apple ID** iniciado en Xcode > Settings > Accounts.

### Opción A: script (genera `Turnos.ipa`)
Esta opción requiere la cuenta de pago de Apple Developer (US$99 al año).

```bash
brew install xcodegen
cd ios
./build_ipa.sh TU_TEAM_ID          # Team ID: developer.apple.com > Account > Membership
```
El archivo queda en `ios/build/Turnos.ipa`, firmado para desarrollo.
Para instalarlo, conecta el iPhone por cable y en Xcode abre **Window > Devices and Simulators**, elige el iPhone, toca **+** y selecciona la .ipa.
El iPhone tiene que estar registrado en tu cuenta. Si es el mismo que conectaste al compilar, Xcode lo registra solo.

### Opción C: .ipa sin firma para ESign (sin Mac)
1. Sube esta carpeta completa a un repositorio de GitHub (puede ser privado).
2. En la pestaña **Actions** abre **"Compilar IPA iOS (sin firma, para ESign)"**. Se ejecuta solo al subir los archivos, o puedes lanzarlo con *Run workflow*.
3. Cuando termine (unos 5 a 10 minutos), descarga **Turnos-IPA-sin-firma**. Es un .zip que trae `Turnos-sin-firma.ipa`.
4. Pasa la .ipa al iPhone, ábrela con **ESign**, fírmala con tu certificado e instálala.

### Opción B: sin pagar (Apple ID gratis)
```bash
brew install xcodegen
cd ios && xcodegen generate && open TurnosEFE.xcodeproj
```
En Xcode, entra a **Signing & Capabilities**, elige tu equipo (Personal Team) y, si te lo pide, cambia el Bundle Identifier por uno único (ej. `cl.tunombre.turnos`). Luego conecta el iPhone y presiona ▶︎.
Con la cuenta gratis la app dura **7 días**; después basta con volver a presionar ▶︎. Tus datos no se pierden.

**En el iPhone**, la primera vez:
- Activa **Ajustes > Privacidad y seguridad > Modo de desarrollador** y reinicia el teléfono.
- Luego ve a **Ajustes > General > VPN y gestión de dispositivos** y confía en tu certificado.

---

## Android: generar el APK

### Con GitHub (no necesitas instalar nada)
1. Crea un repositorio en github.com (puede ser privado) y sube esta carpeta completa.
2. Ve a la pestaña **Actions**. El flujo **"Compilar APK Android"** se ejecuta solo, o puedes lanzarlo con *Run workflow*.
3. Cuando termine (unos 3 a 5 minutos), descarga **Turnos-APK**. Es un .zip que trae `Turnos.apk`.
4. Pasa `Turnos.apk` al teléfono, ábrelo y acepta **"Instalar apps desconocidas"** para el gestor de archivos o el navegador.

### Con Android Studio
Abre la carpeta `android/` y elige **Build > Build App Bundle(s) / APK(s) > Build APK(s)**.
Antes, copia `web/index.html` a `android/app/src/main/assets/` si cambiaste la app web.

El APK viene firmado con la llave de depuración. Sirve para instalarlo en tu propio teléfono, pero no para publicarlo en Google Play.

---

## Dónde se guardan los datos
- **iPhone (nativa):** en el propio teléfono. Usa *Ajustes > Exportar respaldo* para guardar una copia en Archivos o iCloud Drive.
- **Android:** en el propio teléfono. Usa *Ajustes > Respaldo > Copiar respaldo* y guárdalo en Drive o en tus notas.
- **Versión web en Claude:** sincronizada con tu cuenta de Claude.

Las tres versiones son independientes: lo que anotes en una no aparece en las otras.
