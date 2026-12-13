set shell := ["bash", "-eu", "-o", "pipefail", "-c"]

image_latest := "ghcr.io/attid/lazarus-build-station:latest"
image_amd64 := "ghcr.io/attid/lazarus-build-station:latest-amd64"
image_386 := "ghcr.io/attid/lazarus-build-station:latest-i386"
image_amd64_gtk3 := "ghcr.io/attid/lazarus-build-station:latest-amd64-gtk3"
image_amd64_qt5 := "ghcr.io/attid/lazarus-build-station:latest-amd64-qt5"
container_workspace := "/workspace"

bgra_project := container_workspace + "/app/lazarus_build_station_example.lpi"
bgra_packages := container_workspace + "/components/bgrabitmap/bgrabitmap/bgrabitmappack.lpk " + container_workspace + "/components/bgracontrols/bgracontrols.lpk"
stock_project := container_workspace + "/app-stock/lazarus_build_station_stock.lpi"

default:
  @just --list

pull:
  docker pull {{image_latest}}
  docker pull {{image_amd64}}
  docker pull {{image_386}}

pull-variant-images:
  docker pull {{image_amd64_gtk3}}
  docker pull {{image_amd64_qt5}}

# PROJECT_FILE / PACKAGES / WIDGETSET / VARIANT come from the caller's
# environment; unset ones fall back to the BGRA demo defaults.
_build image target_os target_cpu:
  docker run --rm \
    -v "$PWD:{{container_workspace}}" \
    --user "$(id -u):$(id -g)" \
    -e TARGET_OS={{target_os}} \
    -e TARGET_CPU={{target_cpu}} \
    -e PROJECT_FILE="{{env_var_or_default('PROJECT_FILE', bgra_project)}}" \
    -e PACKAGES="{{env_var_or_default('PACKAGES', bgra_packages)}}" \
    -e WIDGETSET="{{env_var_or_default('WIDGETSET', '')}}" \
    -e VARIANT="{{env_var_or_default('VARIANT', '')}}" \
    {{image}} \
    bash {{container_workspace}}/scripts/build-in-container.sh

make:
  just make-linux64
  just make-win64
  just make-linux32
  just make-win32
  just make-stock

make-linux64:
  just _build {{image_amd64}} linux x86_64

make-win64:
  just _build {{image_amd64}} win64 x86_64

make-linux32:
  just _build {{image_386}} linux i386

make-win32:
  just _build {{image_386}} win32 i386

# Stock LCL controls demo: no packages, four targets plus gtk3/qt5 on Linux x86_64.
make-stock:
  just make-stock-linux64
  just make-stock-win64
  just make-stock-linux32
  just make-stock-win32
  just make-stock-gtk3
  just make-stock-qt5

make-stock-linux64:
  PROJECT_FILE={{stock_project}} PACKAGES="" VARIANT=stock just _build {{image_amd64}} linux x86_64

make-stock-win64:
  PROJECT_FILE={{stock_project}} PACKAGES="" VARIANT=stock just _build {{image_amd64}} win64 x86_64

make-stock-linux32:
  PROJECT_FILE={{stock_project}} PACKAGES="" VARIANT=stock just _build {{image_386}} linux i386

make-stock-win32:
  PROJECT_FILE={{stock_project}} PACKAGES="" VARIANT=stock just _build {{image_386}} win32 i386

make-stock-gtk3:
  PROJECT_FILE={{stock_project}} PACKAGES="" VARIANT=stock-gtk3 WIDGETSET=gtk3 just _build {{image_amd64_gtk3}} linux x86_64

make-stock-qt5:
  PROJECT_FILE={{stock_project}} PACKAGES="" VARIANT=stock-qt5 WIDGETSET=qt5 just _build {{image_amd64_qt5}} linux x86_64

test:
  fpc -Fuapp tests/demo_logic_test.pas
  ./tests/demo_logic_test

clean:
  rm -rf app/lib
  rm -rf app-stock/lib
  rm -rf dist
  rm -f app/*.o app/*.ppu app/*.res app/lazarus_build_station_example
  rm -f app-stock/*.o app-stock/*.ppu app-stock/*.res app-stock/lazarus_build_station_stock
  rm -f app/*.exe app-stock/*.exe
  rm -f tests/*.o tests/*.ppu tests/demo_logic_test
  rm -f packagefiles.xml

status:
  git status -sb
