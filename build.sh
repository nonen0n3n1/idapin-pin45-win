#!/usr/bin/env bash
set -euo pipefail

PIN="${PIN:-/c/pin}"
PIN_WIN="${PIN_WIN:-C:\\pin}"
WINSDK_WIN="${WINSDK_WIN:-C:\\Program Files (x86)\\Windows Kits\\10\\Include\\10.0.22621.0}"
WINSDK_LIB_WIN="${WINSDK_LIB_WIN:-C:\\Program Files (x86)\\Windows Kits\\10\\Lib\\10.0.22621.0\\um\\x64}"
MSVC_INC_WIN="${MSVC_INC_WIN:-C:\\Program Files\\Microsoft Visual Studio\\18\\Community\\VC\\Tools\\MSVC\\14.52.37025\\include}"

export PATH="$PIN/intel64/pinrt/bin:$PATH"
mkdir -p obj-intel64

pin-clang-cl++ -Wno-non-c-typedef-for-linkage -Wno-microsoft-include -Wno-unicode \
  -D__STRALIGN_H_ \
  -FIpthread.h \
  -I"${PIN_WIN}\\source\\include\\pin" \
  -I"${PIN_WIN}\\source\\include\\pin\\gen" \
  -I"${PIN_WIN}\\intel64\\pinrt\\include\\adaptor" \
  -I"${PIN_WIN}\\extras\\components\\include" \
  -I"${PIN_WIN}\\extras\\xed-intel64\\include\\xed" \
  -I"${PIN_WIN}\\source\\tools\\Utils" \
  //clang:-idirafter //clang:"${WINSDK_WIN}\\um" \
  //clang:-idirafter //clang:"${WINSDK_WIN}\\shared" \
  //clang:-idirafter //clang:"${MSVC_INC_WIN}" \
  -std:c++17 -MD -O2 -c -Foobj-intel64/idadbg.obj idadbg.cpp

pin-ld -dll -EXPORT:main -ENTRY:_DllMainCRTStartup -OUT:obj-intel64/idadbg.dll \
  -LIBPATH:"${PIN_WIN}\\intel64\\lib" \
  -LIBPATH:"${PIN_WIN}\\intel64\\lib-ext" \
  -LIBPATH:"${PIN_WIN}\\intel64\\pinrt\\lib" \
  -LIBPATH:"${PIN_WIN}\\extras\\xed-intel64\\lib" \
  -LIBPATH:"${WINSDK_LIB_WIN}" \
  obj-intel64/idadbg.obj \
  "${PIN_WIN}\\intel64\\pinrt\\lib\\stdlib_new_delete.obj" \
  "${PIN_WIN}\\intel64\\pinrt\\lib\\abort_message.obj" \
  pin.lib xed.lib c++.lib pincrt4.lib pinos-dynamic.lib compiler-rt.lib pinrt-adaptor-static.lib \
  ws2_32.lib kernel32.lib

cp obj-intel64/idadbg.dll obj-intel64/idadbg64.dll
echo "Built obj-intel64/idadbg64.dll"
