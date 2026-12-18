#!/usr/bin/env bash
set -euo pipefail

# Update on the host terminal, preserving application data and the Keystore.
if (( $# > 1 )); then
  printf 'Uso: %s [IP:PUERTO_DE_CONEXIÓN]\n' "$0" >&2
  exit 2
fi

project_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd -- "$project_dir"
adb_executable="$(command -v adb || true)"
flutter_executable="$(command -v flutter || true)"
if [[ -z "$flutter_executable" && -f android/local.properties ]]; then
  while IFS='=' read -r property_key property_value; do
    if [[ "$property_key" == 'flutter.sdk' ]]; then
      flutter_executable="${property_value%$'\r'}/bin/flutter"
      break
    fi
  done < android/local.properties
fi
if [[ -z "$adb_executable" || -z "$flutter_executable" || ! -x "$flutter_executable" ]]; then
  printf 'Se necesitan ADB y Flutter (PATH o flutter.sdk en android/local.properties).\n' >&2
  exit 1
fi

if (( $# == 1 )); then
  "$adb_executable" connect "$1"
fi
device_list="$("$adb_executable" devices)"
mapfile -t device_serials < <(awk 'NR > 1 && $2 == "device" {print $1}' <<< "$device_list")
if (( ${#device_serials[@]} != 1 )); then
  printf 'Debe haber exactamente un dispositivo conectado y autorizado.\n%s\n' "$device_list" >&2
  exit 1
fi
device_serial="${device_serials[0]}"

"$flutter_executable" pub get --offline
"$flutter_executable" build apk --release --no-pub
apk_path="$project_dir/build/app/outputs/flutter-apk/app-release.apk"
if [[ ! -s "$apk_path" ]]; then
  printf 'No se generó el APK. Se detiene la actualización.\n' >&2
  exit 1
fi

# Stop if signatures differ; never uninstall or clear the connected accounts.
"$adb_executable" -s "$device_serial" install -r "$apk_path"
"$adb_executable" -s "$device_serial" shell am start -n pa.ac.utp.utp_hub/.MainActivity
printf 'UTP Hub actualizada conservando sus datos y sesiones.\n'
