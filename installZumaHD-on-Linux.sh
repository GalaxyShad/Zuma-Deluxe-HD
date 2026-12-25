#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/s4lat/Zuma-Deluxe-HD.git"
REPO_DIR="Zuma-Deluxe-HD"

echo "=========================================="
echo "  Instalador Automático - Zuma Deluxe HD  "
echo "=========================================="

# 1. Instala dependências conforme a distribuição
echo "[1/4] Instalando dependências do sistema..."
if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update
    sudo apt-get install -y \
        build-essential cmake pkg-config git python3 \
        libx11-dev libxext-dev libxrandr-dev libxcursor-dev \
        libxi-dev libxfixes-dev libxss-dev libgl1-mesa-dev \
        libasound2-dev libpulse-dev libopenmpt-dev
elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y \
        gcc gcc-c++ cmake pkgconf-pkg-config git python3 \
        libX11-devel libXext-devel libXrandr-devel libXcursor-devel \
        libXi-devel libXfixes-devel libXScrnSaver-devel mesa-libGL-devel \
        alsa-lib-devel pulseaudio-libs-devel libopenmpt-devel
elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm \
        base-devel cmake pkgconf git python \
        libx11 libxext libxrandr libxcursor \
        libxi libxfixes libxss mesa \
        alsa-lib libpulse libopenmpt
else
    echo "[AVISO] Gerenciador de pacotes não reconhecido."
    echo "Certifique-se de ter instalados: cmake, gcc/g++, pkg-config, git, python3, SDL2/X11 dev, ALSA/PulseAudio dev e libopenmpt-dev."
fi

# 2. Clona o repositório (caso o script não esteja sendo rodado de dentro dele)
echo "[2/4] Obtendo código-fonte do Zuma Deluxe HD..."
if [ -f "CMakeLists.txt" ] && [ -d "src" ]; then
    echo " -> Já está dentro da pasta do projeto."
else
    if [ ! -d "$REPO_DIR" ]; then
        git clone --recursive "$REPO_URL" "$REPO_DIR"
    else
        echo " -> Pasta '$REPO_DIR' já existe, entrando nela..."
    fi
    cd "$REPO_DIR"
fi

if [ -d ".git" ]; then
    git submodule update --init --recursive || true
fi

# 3. Ajusta CMakeLists.txt se thirdparty/libopenmpt estiver vazio ou sem CMakeLists.txt
echo "[3/4] Verificando configuração do libopenmpt no CMakeLists.txt..."
if [ ! -f "thirdparty/libopenmpt/CMakeLists.txt" ] && grep -q "add_subdirectory(thirdparty/libopenmpt)" CMakeLists.txt; then
    cp CMakeLists.txt CMakeLists.txt.bak
    python3 - <<'PY'
from pathlib import Path

p = Path("CMakeLists.txt")
src = p.read_text(encoding="utf-8")
old = "add_subdirectory(thirdparty/libopenmpt)"
new = """if(EXISTS "${PROJECT_SOURCE_DIR}/thirdparty/libopenmpt/CMakeLists.txt")
    add_subdirectory(thirdparty/libopenmpt)
else()
    find_package(PkgConfig REQUIRED)
    pkg_check_modules(LIBOPENMPT REQUIRED IMPORTED_TARGET libopenmpt)
    add_library(libopenmpt ALIAS PkgConfig::LIBOPENMPT)
endif()"""

if old in src:
    p.write_text(src.replace(old, new, 1), encoding="utf-8")
    print(" -> CMakeLists.txt atualizado para usar libopenmpt do sistema.")
PY
fi

# 4. Compila o projeto
echo "[4/4] Compilando o Zuma HD..."
rm -rf build
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel "$(nproc)"

echo ""
echo "=========================================="
echo "  Compilação concluída com sucesso!       "
echo "=========================================="
if [ -f "build/bin/ZumaHD" ]; then
    echo "Para jogar, execute:"
    echo "  cd $(pwd)/build/bin && ./ZumaHD"
elif [ -f "ZumaHD" ]; then
    echo "Para jogar, execute:"
    echo "  cd $(pwd) && ./ZumaHD"
fi