#!/usr/bin/env bash
set -euo pipefail

TARGET_OS="${TARGET_OS:-linux}"
TARGET_CPU="${TARGET_CPU:-x86_64}"
TARGET_NAME="${TARGET_OS}-${TARGET_CPU}"

# Project to build. The default is the BGRA Controls demo; the stock LCL demo
# (app-stock/) is selected with PROJECT_FILE=/workspace/app-stock/… and PACKAGES="".
PROJECT_FILE="${PROJECT_FILE:-/workspace/app/lazarus_build_station_example.lpi}"
# Suffix of the output directory: dist/<os>-<cpu>[-<variant>]. Used to keep
# widgetset-specific stock builds apart, e.g. VARIANT=stock-gtk3.
VARIANT="${VARIANT:-}"
# Lazarus widgetset passed to lazbuild as --ws=<name> (gtk3, qt5, ...).
# Windows targets always use --ws=win32 below.
WIDGETSET="${WIDGETSET:-}"

BGRABITMAP_PKG="${BGRABITMAP_PKG:-/workspace/components/bgrabitmap/bgrabitmap/bgrabitmappack.lpk}"
BGRACONTROLS_PKG="${BGRACONTROLS_PKG:-/workspace/components/bgracontrols/bgracontrols.lpk}"
# Space-separated .lpk files to build and register before the project.
# Default: the two vendored BGRA packages. PACKAGES="" builds without packages.
PACKAGES="${PACKAGES-$BGRABITMAP_PKG $BGRACONTROLS_PKG}"

SUFFIX="${TARGET_NAME}${VARIANT:+-$VARIANT}"
PCP_DIR="${PCP_DIR:-/tmp/lazarus-build-station-${SUFFIX}}"
PROJECT_DIR="$(dirname "${PROJECT_FILE}")"
PROJECT_NAME="$(basename "${PROJECT_FILE}" .lpi)"
ARTIFACTS_DIR="${ARTIFACTS_DIR:-/workspace/dist/${SUFFIX}}"

mkdir -p "${PCP_DIR}"
mkdir -p "${ARTIFACTS_DIR}"

LAZBUILD_ARGS=()
if [[ "${TARGET_OS}" == win32 || "${TARGET_OS}" == win64 ]]; then
  LAZBUILD_ARGS+=(--os="${TARGET_OS}" --ws=win32)
elif [[ -n "${WIDGETSET}" ]]; then
  LAZBUILD_ARGS+=(--ws="${WIDGETSET}")
fi

build_pkg() {
  local pkg_path="$1"
  lazbuild --pcp="${PCP_DIR}" "${LAZBUILD_ARGS[@]}" -B "${pkg_path}" >/dev/null
  lazbuild --pcp="${PCP_DIR}" --add-package-link "${pkg_path}" >/dev/null
}

for pkg in ${PACKAGES}; do
  build_pkg "${pkg}"
done

lazbuild --pcp="${PCP_DIR}" "${LAZBUILD_ARGS[@]}" -B "${PROJECT_FILE}"

if [[ "${TARGET_OS}" == win* ]]; then
  cp "${PROJECT_DIR}/${PROJECT_NAME}.exe" "${ARTIFACTS_DIR}/"
else
  cp "${PROJECT_DIR}/${PROJECT_NAME}" "${ARTIFACTS_DIR}/"
fi
