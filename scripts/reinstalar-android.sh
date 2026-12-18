#!/usr/bin/env bash
set -euo pipefail

# Run on the host terminal, where Gradle and ADB can open their sockets.
# Optional argument: the connection address from Wireless debugging (not pairing).
if (( $# > 1 )); then
  printf 'Uso: %s [IP:PUERTO_DE_CONEXIÓN]\n' "$0" >&2
  exit 2
fi

project_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd -- "$project_dir"

adb_executable="$(command -v adb || true)"
if [[ -z "$adb_executable" ]]; then
  printf 'No se encontró adb en el PATH de esta terminal.\n' >&2
  exit 1
fi

flutter_executable="$(command -v flutter || true)"
if [[ -z "$flutter_executable" && -f android/local.properties ]]; then
  while IFS='=' read -r property_key property_value; do
    if [[ "$property_key" == 'flutter.sdk' ]]; then
      flutter_executable="${property_value%$'\r'}/bin/flutter"
      break
    fi
  done < android/local.properties
fi
if [[ -z "$flutter_executable" || ! -x "$flutter_executable" ]]; then
  printf 'No se encontró Flutter. Añádelo al PATH o configura flutter.sdk.\n' >&2
  exit 1
fi

if (( $# == 1 )); then
  "$adb_executable" connect "$1"
fi
device_list="$("$adb_executable" devices)"
mapfile -t device_serials < <(awk 'NR > 1 && $2 == "device" {print $1}' <<< "$device_list")
if (( ${#device_serials[@]} != 1 )); then
  printf 'Debe haber exactamente un dispositivo conectado y autorizado.\n%s\n' "$device_list" >&2
  printf 'Conéctalo por USB o ejecuta este script con IP:PUERTO de conexión inalámbrica.\n' >&2
  exit 1
fi
device_serial="${device_serials[0]}"

printf 'Compilando UTP Hub desde el código actualizado…\n'
"$flutter_executable" pub get --offline
"$flutter_executable" build apk --release --no-pub
apk_path="$project_dir/build/app/outputs/flutter-apk/app-release.apk"
if [[ ! -s "$apk_path" ]]; then
  printf 'No se generó el APK. Se detiene la reinstalación.\n' >&2
  exit 1
fi

# Transfer the successfully built APK before removing the installed app.
remote_apk="/data/local/tmp/utp-hub-reinstall-$$.apk"
"$adb_executable" -s "$device_serial" push "$apk_path" "$remote_apk"
trap '"$adb_executable" -s "$device_serial" shell rm -f "$remote_apk" >/dev/null 2>&1 || true' EXIT

package_id='pa.ac.utp.utp_hub'
installed_package="$("$adb_executable" -s "$device_serial" shell pm list packages "$package_id")"
if [[ "${installed_package//$'\r'/}" == "package:$package_id" ]]; then
  printf 'Desinstalando la versión anterior (se borrarán sus datos locales)…\n'
  uninstall_result="$("$adb_executable" -s "$device_serial" shell pm uninstall "$package_id")"
  printf '%s\n' "$uninstall_result"
  if [[ "${uninstall_result//$'\r'/}" != 'Success' ]]; then
    exit 1
  fi
fi

printf 'Instalando la versión nueva en %s…\n' "$device_serial"
install_result="$("$adb_executable" -s "$device_serial" shell pm install -t "$remote_apk")"
printf '%s\n' "$install_result"
if [[ "${install_result//$'\r'/}" != 'Success' ]]; then
  exit 1
fi
"$adb_executable" -s "$device_serial" shell am start -n "$package_id/.MainActivity"
printf 'UTP Hub reinstalada y abierta en el dispositivo.\n'
