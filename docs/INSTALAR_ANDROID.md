# Actualizar UTP Hub en Android

Para instalar estos cambios conservando las cuentas y datos locales, ejecuta en tu terminal local:

```bash
bash /home/sam/Proyectos/utp_hub/scripts/actualizar-android.sh
```

Puedes añadir `192.168.1.142:PUERTO_DE_CONEXIÓN` si necesitas reconectar por Wi-Fi. El puerto es el de la pantalla principal de Depuración inalámbrica. El script compila antes de instalar, usa `adb install -r` y se detiene si hay varios dispositivos, falla la compilación o la firma no es compatible. No desinstala la app para solucionar una diferencia de firmas.

## Reinstalación borrando los datos

Ejecuta desde una terminal local, con el dispositivo ya emparejado y conectado:

```bash
/home/sam/Proyectos/utp_hub/scripts/reinstalar-android.sh
```

Si necesitas conectarlo por Wi-Fi, pasa la dirección que aparece en la pantalla principal de Depuración inalámbrica (el puerto de conexión puede diferir del de emparejamiento):

```bash
/home/sam/Proyectos/utp_hub/scripts/reinstalar-android.sh 192.168.1.142:PUERTO_DE_CONEXIÓN
```

El script requiere exactamente un dispositivo conectado y autorizado. Compila el APK release con el código actual, lo transfiere al teléfono y después desinstala `pa.ac.utp.utp_hub`, instala el APK nuevo y abre la aplicación. Si la compilación o transferencia falla, se detiene antes de desinstalar. **La desinstalación borra los datos locales de la app y tendrás que volver a conectar tus cuentas.**

Se verificó la sintaxis y se simularon cuatro situaciones: varios dispositivos, fallo de compilación con un APK antiguo presente, fallo de transferencia y reinstalación exitosa. Estas comprobaciones no sustituyen la instalación real en un teléfono.

## Límite de esta sesión

La verificación del 6 de octubre de 2026 no pudo iniciar el servidor ADB (`could not install *smartsocket* listener: Operation not permitted`). La compilación release se detuvo porque la caché de Gradle del usuario es de solo lectura en el entorno restringido. No se desinstaló ni instaló la app. Un APK preexistente no verifica estos cambios: usa el script de actualización para compilar desde el código actual en la terminal local.
