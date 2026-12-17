// In-process LLVM 18 + LLD 18 backend bridge for the self-hosted `up` compiler (v0.2.0+).
// Exports `up_lld_link` (ELF / Mach-O / COFF / WebAssembly in-process linker) and
// retains the LLVM-C codegen/pass-manager symbols when linked statically into libup_llvm.

#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <mutex>
#include <vector>

#include "llvm/ADT/ArrayRef.h"
#include "llvm/Support/raw_ostream.h"
#include "lld/Common/Driver.h"

#ifndef UP_LLD_ONLY
#include "llvm-c/Core.h"
#include "llvm-c/IRReader.h"
#include "llvm-c/Target.h"
#include "llvm-c/TargetMachine.h"
#include "llvm-c/BitWriter.h"
#include "llvm-c/Transforms/PassBuilder.h"
#endif

#if defined(_WIN32)
#define UP_EXPORT __declspec(dllexport)
#else
#define UP_EXPORT __attribute__((visibility("default")))
#endif

LLD_HAS_DRIVER(elf)
LLD_HAS_DRIVER(macho)
LLD_HAS_DRIVER(coff)
LLD_HAS_DRIVER(wasm)

static std::mutex g_lld_mutex;

extern "C" {

UP_EXPORT const char* up_lld_version(void) {
    return "lld-18-inproc";
}

// flavor: 0 = ELF (ld.lld), 1 = Mach-O (ld64.lld), 2 = COFF (lld-link), 3 = WebAssembly (wasm-ld)
UP_EXPORT int up_lld_link(int flavor, int argc, const char** argv) {
    if (argc <= 0 || argv == nullptr) {
        return 1;
    }
    std::lock_guard<std::mutex> lock(g_lld_mutex);

    std::vector<const char*> args;
    args.reserve(static_cast<size_t>(argc));
    for (int i = 0; i < argc; ++i) {
        if (argv[i] != nullptr) {
            args.push_back(argv[i]);
        }
    }
    if (args.empty()) {
        return 1;
    }

    // Ensure argv[0] matches the requested LLD flavor so lldMain selects the exact driver.
    switch (flavor) {
        case 0: args[0] = "ld.lld"; break;
        case 1: args[0] = "ld64.lld"; break;
        case 2: args[0] = "lld-link"; break;
        case 3: args[0] = "wasm-ld"; break;
        default: return 2;
    }

    static const lld::DriverDef drivers[] = {
        {lld::Gnu, &lld::elf::link},
        {lld::Darwin, &lld::macho::link},
        {lld::WinLink, &lld::coff::link},
        {lld::Wasm, &lld::wasm::link},
    };

    lld::Result res = lld::lldMain(args, llvm::outs(), llvm::errs(), drivers);
    llvm::outs().flush();
    llvm::errs().flush();
    return res.retCode;
}

#ifndef UP_LLD_ONLY
// Retain LLVM-C API entry points in static-linked libup_llvm.{so,dylib,dll}
UP_EXPORT const void* up_llvm_c_anchor(int idx) {
    static const void* const kSyms[] = {
        reinterpret_cast<const void*>(&LLVMContextCreate),
        reinterpret_cast<const void*>(&LLVMContextDispose),
        reinterpret_cast<const void*>(&LLVMCreateMemoryBufferWithMemoryRangeCopy),
        reinterpret_cast<const void*>(&LLVMParseIRInContext),
        reinterpret_cast<const void*>(&LLVMDisposeModule),
        reinterpret_cast<const void*>(&LLVMDisposeMessage),
        reinterpret_cast<const void*>(&LLVMGetDefaultTargetTriple),
        reinterpret_cast<const void*>(&LLVMGetTargetFromTriple),
        reinterpret_cast<const void*>(&LLVMCreateTargetMachine),
        reinterpret_cast<const void*>(&LLVMDisposeTargetMachine),
        reinterpret_cast<const void*>(&LLVMCreateTargetDataLayout),
        reinterpret_cast<const void*>(&LLVMCopyStringRepOfTargetData),
        reinterpret_cast<const void*>(&LLVMDisposeTargetData),
        reinterpret_cast<const void*>(&LLVMSetTarget),
        reinterpret_cast<const void*>(&LLVMSetDataLayout),
        reinterpret_cast<const void*>(&LLVMCreatePassBuilderOptions),
        reinterpret_cast<const void*>(&LLVMDisposePassBuilderOptions),
        reinterpret_cast<const void*>(&LLVMPassBuilderOptionsSetLoopVectorization),
        reinterpret_cast<const void*>(&LLVMPassBuilderOptionsSetSLPVectorization),
        reinterpret_cast<const void*>(&LLVMPassBuilderOptionsSetLoopUnrolling),
        reinterpret_cast<const void*>(&LLVMPassBuilderOptionsSetLoopInterleaving),
        reinterpret_cast<const void*>(&LLVMRunPasses),
        reinterpret_cast<const void*>(&LLVMTargetMachineEmitToFile),
        reinterpret_cast<const void*>(&LLVMWriteBitcodeToFile),
        reinterpret_cast<const void*>(&LLVMGetErrorMessage),
        reinterpret_cast<const void*>(&LLVMDisposeErrorMessage),
        reinterpret_cast<const void*>(&LLVMInitializeX86TargetInfo),
        reinterpret_cast<const void*>(&LLVMInitializeX86Target),
        reinterpret_cast<const void*>(&LLVMInitializeX86TargetMC),
        reinterpret_cast<const void*>(&LLVMInitializeX86AsmPrinter),
        reinterpret_cast<const void*>(&LLVMInitializeX86AsmParser),
        reinterpret_cast<const void*>(&LLVMInitializeAArch64TargetInfo),
        reinterpret_cast<const void*>(&LLVMInitializeAArch64Target),
        reinterpret_cast<const void*>(&LLVMInitializeAArch64TargetMC),
        reinterpret_cast<const void*>(&LLVMInitializeAArch64AsmPrinter),
        reinterpret_cast<const void*>(&LLVMInitializeAArch64AsmParser),
        reinterpret_cast<const void*>(&LLVMInitializeWebAssemblyTargetInfo),
        reinterpret_cast<const void*>(&LLVMInitializeWebAssemblyTarget),
        reinterpret_cast<const void*>(&LLVMInitializeWebAssemblyTargetMC),
        reinterpret_cast<const void*>(&LLVMInitializeWebAssemblyAsmPrinter),
        reinterpret_cast<const void*>(&LLVMInitializeWebAssemblyAsmParser),
    };
    const int n = static_cast<int>(sizeof(kSyms) / sizeof(kSyms[0]));
    if (idx < 0 || idx >= n) return nullptr;
    return kSyms[idx];
}
#endif


#if defined(UP_PORTABLE_LINUX) && !defined(UP_LLD_ONLY)
// Hidden fallback stubs for optional terminfo (color probe) and libxml2 (Windows .manifest
// XML merging in lld-link, unused by `up`) so `libup_llvm.so` has zero distro-specific
// `libxml2.so.{2,16}` or `libtinfo.so.6` runtime dependencies across Linux distributions.
#define UP_HIDDEN __attribute__((visibility("hidden")))

UP_HIDDEN void (*xmlFree)(void*) = std::free;
UP_HIDDEN void* cur_term = nullptr;

UP_HIDDEN int setupterm(const char*, int, int* errret) {
    if (errret != nullptr) *errret = -1;
    return -1;
}
UP_HIDDEN int tigetnum(const char*) { return -1; }
UP_HIDDEN void* set_curterm(void*) { return nullptr; }
UP_HIDDEN int del_curterm(void*) { return 0; }

UP_HIDDEN void* xmlReadMemory(const char*, int, const char*, const char*, int) { return nullptr; }
UP_HIDDEN void* xmlDocGetRootElement(void*) { return nullptr; }
UP_HIDDEN void* xmlDocSetRootElement(void*, void*) { return nullptr; }
UP_HIDDEN void* xmlNewDoc(const unsigned char*) { return nullptr; }
UP_HIDDEN void xmlFreeDoc(void*) {}
UP_HIDDEN void* xmlNewNs(void*, const unsigned char*, const unsigned char*) { return nullptr; }
UP_HIDDEN void* xmlCopyNamespace(void*) { return nullptr; }
UP_HIDDEN void xmlFreeNs(void*) {}
UP_HIDDEN void* xmlNewProp(void*, const unsigned char*, const unsigned char*) { return nullptr; }
UP_HIDDEN void* xmlAddChild(void*, void*) { return nullptr; }
UP_HIDDEN void xmlUnlinkNode(void*) {}
UP_HIDDEN void xmlFreeNode(void*) {}
UP_HIDDEN unsigned char* xmlStrdup(const unsigned char* s) {
    if (s == nullptr) return nullptr;
    size_t n = std::strlen(reinterpret_cast<const char*>(s));
    auto* p = static_cast<unsigned char*>(std::malloc(n + 1));
    if (p != nullptr) std::memcpy(p, s, n + 1);
    return p;
}
UP_HIDDEN int xmlKeepBlanksDefault(int) { return 0; }
UP_HIDDEN void xmlSetGenericErrorFunc(void*, void*) {}
UP_HIDDEN void xmlDocDumpFormatMemoryEnc(void*, unsigned char** mem, int* size, const char*, int) {
    if (mem != nullptr) *mem = nullptr;
    if (size != nullptr) *size = 0;
}
UP_HIDDEN void* xmlNewNode(void*, const unsigned char*) { return nullptr; }
UP_HIDDEN void* xmlCopyNode(void*, int) { return nullptr; }
UP_HIDDEN unsigned char* xmlNodeGetContent(void*) { return nullptr; }
UP_HIDDEN void* xmlHasProp(void*, const unsigned char*) { return nullptr; }
UP_HIDDEN unsigned char* xmlGetProp(void*, const unsigned char*) { return nullptr; }
UP_HIDDEN void* xmlSetProp(void*, const unsigned char*, const unsigned char*) { return nullptr; }
UP_HIDDEN int xmlStrEqual(const unsigned char*, const unsigned char*) { return 0; }
UP_HIDDEN int xmlStrcmp(const unsigned char*, const unsigned char*) { return -1; }
UP_HIDDEN void* xmlGetLastError(void) { return nullptr; }
UP_HIDDEN void xmlResetLastError(void) {}
UP_HIDDEN void* xmlSearchNs(void*, void*, const unsigned char*) { return nullptr; }
UP_HIDDEN void xmlSetNs(void*, void*) {}
UP_HIDDEN void* xmlNewText(const unsigned char*) { return nullptr; }
UP_HIDDEN void xmlFreeProp(void*) {}
#endif

} // extern "C"
