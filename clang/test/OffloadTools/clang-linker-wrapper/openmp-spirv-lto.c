// Verify that the OpenMP SPIR-V device link is chosen from the inputs: bitcode
// is linked with LTO, SPIR-V with spirv-link, and the two cannot be mixed.
// UNSUPPORTED: system-windows
// REQUIRES: x86-registered-target
// REQUIRES: spirv-registered-target

// RUN: %clang -cc1 %s -triple spirv64-intel -emit-obj -o %t.spirv.o
// RUN: %clang -cc1 %s -triple spirv64-intel -emit-llvm-bc -o %t.spirv.bc
// RUN: llvm-offload-binary -o %t.native.out \
// RUN:   --image=file=%t.spirv.o,kind=openmp,triple=spirv64-intel,arch=generic
// RUN: %clang -cc1 %s -triple x86_64-unknown-linux-gnu -emit-obj -o %t.native.o -fembed-offload-object=%t.native.out
// RUN: llvm-offload-binary -o %t.bitcode.out \
// RUN:   --image=file=%t.spirv.bc,kind=openmp,triple=spirv64-intel,arch=generic
// RUN: %clang -cc1 %s -triple x86_64-unknown-linux-gnu -emit-obj -o %t.bitcode.o -fembed-offload-object=%t.bitcode.out

// SPIR-V objects are linked by spirv-link. The linker wrapper adds the
// spirv-link flags if they are missing and drops the -mllvm options. It also
// appends -fno-lto, which overrides any LTO option for the device link, such
// as -flto=full here.
// RUN: clang-linker-wrapper --host-triple=x86_64-unknown-linux-gnu --dry-run \
// RUN:   --device-compiler=spirv64-intel=-flto=full --device-compiler=spirv64-intel=-mllvm \
// RUN:   --device-compiler=spirv64-intel=--spirv-ext=+SPV_INTEL_inline_assembly \
// RUN:   --linker-path=/usr/bin/ld %t.native.o -o a.out 2>&1 \
// RUN: | FileCheck %s --check-prefix=NATIVE --implicit-check-not=spirv-ext
// NATIVE: clang{{.*}} --target=spirv64-intel {{[^ ]*}}.o -Xlinker --allow-partial-linkage -Xlinker --create-library -flto=full -fno-lto{{$}}

// Bitcode objects are linked with LTO. The linker wrapper appends -flto=full
// if no LTO option is given. It drops the spirv-link flags, which llvm-lto
// rejects; the driver passes them for a link without LTO.
// RUN: clang-linker-wrapper --host-triple=x86_64-unknown-linux-gnu --dry-run \
// RUN:   --linker-path=/usr/bin/ld %t.bitcode.o -o a.out 2>&1 | FileCheck %s --check-prefix=BITCODE
// RUN: clang-linker-wrapper --host-triple=x86_64-unknown-linux-gnu --dry-run \
// RUN:   --device-compiler=spirv64-intel=-flto=full \
// RUN:   --linker-path=/usr/bin/ld %t.bitcode.o -o a.out 2>&1 | FileCheck %s --check-prefix=BITCODE
// RUN: clang-linker-wrapper --host-triple=x86_64-unknown-linux-gnu --dry-run \
// RUN:   --device-linker=spirv64-intel=--allow-partial-linkage --device-linker=spirv64-intel=--create-library \
// RUN:   --linker-path=/usr/bin/ld %t.bitcode.o -o a.out 2>&1 | FileCheck %s --check-prefix=BITCODE
// BITCODE: clang{{.*}} --target=spirv64-intel {{[^ ]*}}.o -flto=full{{$}}

// The -mllvm options become llvm-lto options. They come before the explicit
// linker options, which override them: --spirv-ext=- comes last here.
// -disable-llvm-optzns is a cc1 option and is dropped. With --embed-bitcode the
// device code is only linked, so the -mllvm options are dropped.
// RUN: clang-linker-wrapper --host-triple=x86_64-unknown-linux-gnu --dry-run \
// RUN:   --device-compiler=spirv64-intel=-mllvm --device-compiler=spirv64-intel=--spirv-ext=+SPV_INTEL_inline_assembly \
// RUN:   --device-compiler=spirv64-intel=-mllvm --device-compiler=spirv64-intel=-disable-llvm-optzns \
// RUN:   --device-linker=spirv64-intel=--spirv-ext=-SPV_INTEL_inline_assembly \
// RUN:   --linker-path=/usr/bin/ld %t.bitcode.o -o a.out 2>&1 | FileCheck %s --check-prefix=BITCODE-MLLVM
// BITCODE-MLLVM: clang{{.*}} --target=spirv64-intel {{[^ ]*}}.o -Xlinker --spirv-ext=+SPV_INTEL_inline_assembly -Xlinker --spirv-ext=-SPV_INTEL_inline_assembly -flto=full{{$}}
// RUN: clang-linker-wrapper --host-triple=x86_64-unknown-linux-gnu --dry-run --embed-bitcode \
// RUN:   --device-compiler=spirv64-intel=-mllvm --device-compiler=spirv64-intel=-inline-threshold=100 \
// RUN:   --linker-path=/usr/bin/ld %t.bitcode.o -o a.out 2>&1 | FileCheck %s --check-prefix=BITCODE-EMBED
// BITCODE-EMBED: clang{{.*}} --target=spirv64-intel {{[^ ]*}}.o -emit-llvm -flto=full{{$}}

// The last LTO option decides. If it disables LTO, the linker wrapper still
// appends -flto=full for bitcode objects. -flto-jobs= is not an LTO option, so
// it must not hide the -fno-lto before it.
// RUN: clang-linker-wrapper --host-triple=x86_64-unknown-linux-gnu --dry-run \
// RUN:   --device-compiler=spirv64-intel=-fno-lto --device-compiler=spirv64-intel=-flto-jobs=2 \
// RUN:   --linker-path=/usr/bin/ld %t.bitcode.o -o a.out 2>&1 | FileCheck %s --check-prefix=BITCODE-NO-LTO
// BITCODE-NO-LTO: clang{{.*}} --target=spirv64-intel {{[^ ]*}}.o -fno-lto -flto-jobs=2 -flto=full{{$}}
// RUN: clang-linker-wrapper --host-triple=x86_64-unknown-linux-gnu --dry-run \
// RUN:   --device-compiler=spirv64-intel=-flto=full --device-compiler=spirv64-intel=-flto=none \
// RUN:   --linker-path=/usr/bin/ld %t.bitcode.o -o a.out 2>&1 | FileCheck %s --check-prefix=BITCODE-LTO-NONE
// BITCODE-LTO-NONE: clang{{.*}} --target=spirv64-intel {{[^ ]*}}.o -flto=full -flto=none -flto=full{{$}}

// RUN: not clang-linker-wrapper --host-triple=x86_64-unknown-linux-gnu --dry-run \
// RUN:   --linker-path=/usr/bin/ld %t.native.o %t.bitcode.o -o a.out 2>&1 | FileCheck %s --check-prefix=MIXED
// MIXED: error: Linking SPIR-V device code compiled with and without LTO is not supported

int x;
