# IDA Pro PIN Tracer (`idadbg64.dll`) for Intel Pin 4.5.0 (Windows x64 Only)

Patch and build script to port Hex-Rays' `idapin` (IDA 9.4) Pintool to **Intel Pin 4.5.0** (PinRT) on Windows.

> **Note:** This port and build script are strictly for **Windows x64 (64-bit) only**. 32-bit (x86 / IA-32) targets and builds are not supported.

## What Was Fixed
1. **PinRT Socket I/O (`EINVAL` / error 22):** Replaced POSIX `read()`/`write()` with `recv()`/`send()` in `pin_recv()` and `pin_send()` for Pin 4.x on Windows.
2. **UI Freeze on `READ SYMBOLS`:** Added a full-buffer `while` loop to `pin_send()` to handle partial sends on large symbol packets.
3. **Stack Overflow on Suspend (`ACCESS_WINDOWS_STACK_OVERFLOW` in `__chkstk`):** Moved `idatrace_events_t trc_events` in `handle_read_trace()` to `static` storage so it does not overflow the small Pin 4.x internal thread stack.
4. **DLL Entry & C++ Constructors:** Linked with `pin-ld -dll -EXPORT:main -ENTRY:_DllMainCRTStartup` to properly initialize global C++ constructors and Pin Knobs.

## How to Apply & Build (Git Bash / MSYS2 UCRT64)
1. Copy the original `idapin` source from your IDA Pro installation to `C:\pin\source\tools\idapin`.
2. Apply the patch:
   ```bash
   cd /c/pin/source/tools/idapin
   patch -p1 < /path/to/idapin94-pin45.patch
   ```
3. Copy `build.sh` into `/c/pin/source/tools/idapin`, adjust `PIN`, `WINSDK_WIN`, `WINSDK_LIB_WIN`, and `MSVC_INC_WIN` if needed, and run:
   ```bash
   ./build.sh
   ```

## Usage with IDA Pro
1. Point IDA's PIN debugger to `C:\pin\pin.exe` and `obj-intel64\idadbg64.dll`.
2. In **Debugger → Process options**, set **Hostname** to `127.0.0.1` (avoids IPv6 `::1` resolution issues with `localhost`) and **Port** to `23946`.