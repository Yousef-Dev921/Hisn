// CVE-2026-111497: a malformed brotli stream makes the decoder write outside its buffer.
//
// Brotli is an open-source format for compressed web pages and web fonts. iOS has version 1.0.9 of Google's decoder
// inside libcompression; versions 1.0.3 to 1.2.0 are vulnerable. Instead of patching the old decoder, this uses the
// fixed one: brotli/ is the decoder of Google's release 1.2.1, unchanged. It takes over the system's stream functions for
// this format, and its one-call function, in apps, in their extensions and services, and in the processes of web pages.
//
// Data in other formats is handed on after one test.
#include "fix.h"
#include "brotli/include/brotli/decode.h"
#include <compression.h>
#include <dlfcn.h>
#include <stdlib.h>
#include <string.h>
#include <substrate.h>

// Must begin like the state that libcompression makes itself: kind of work, algorithm, 8 unused bytes. Those bytes
// hold a mark here, so a stream that was opened before the patch was installed still goes to the system.
typedef struct { uint32_t operation, algorithm; uint64_t mark; BrotliDecoderState *decoder; } own_state;
#define MARK(s) ((uint64_t)(uintptr_t)(s) ^ 0x4849534E42524F54ULL)

static __typeof__(compression_stream_init) *orig_init;
static __typeof__(compression_stream_process) *orig_process;
static __typeof__(compression_stream_destroy) *orig_destroy;
static __typeof__(compression_decode_buffer) *orig_buffer;

static own_state *own(const compression_stream *s) {
    own_state *o = s ? s->state : NULL;
    return o && o->algorithm == COMPRESSION_BROTLI && o->mark == MARK(o) ? o : NULL;
}

static compression_status init(compression_stream *s, compression_stream_operation operation, compression_algorithm algorithm) {
    if (algorithm != COMPRESSION_BROTLI || operation != COMPRESSION_STREAM_DECODE || !s) return orig_init(s, operation, algorithm);
    own_state *o = calloc(1, sizeof *o);
    BrotliDecoderState *d = o ? BrotliDecoderCreateInstance(NULL, NULL, NULL) : NULL;
    if (!d) { free(o); return COMPRESSION_STATUS_ERROR; }
    BrotliDecoderSetParameter(d, BROTLI_DECODER_PARAM_LARGE_WINDOW, 1);   // as the system does
    *o = (own_state){(uint32_t)operation, (uint32_t)algorithm, MARK(o), d};
    s->state = o;
    return COMPRESSION_STATUS_OK;
}

static compression_status process(compression_stream *s, int flags) {
    own_state *o = own(s);
    if (!o) return orig_process(s, flags);
    size_t in = s->src_size, out = s->dst_size;
    switch (BrotliDecoderDecompressStream(o->decoder, &s->src_size, &s->src_ptr, &s->dst_size, &s->dst_ptr, NULL)) {
        case BROTLI_DECODER_RESULT_SUCCESS: return COMPRESSION_STATUS_END;
        case BROTLI_DECODER_RESULT_NEEDS_MORE_INPUT:
        case BROTLI_DECODER_RESULT_NEEDS_MORE_OUTPUT:
            // "That was all" and still nothing happened: the data was cut off. The system returns an error here too; an app that
            // continues until the result is no longer OK would otherwise loop forever.
            return (flags & COMPRESSION_STREAM_FINALIZE) && s->src_size == in && s->dst_size == out ? COMPRESSION_STATUS_ERROR : COMPRESSION_STATUS_OK;
        default:
            if (BrotliDecoderGetErrorCode(o->decoder) == BROTLI_DECODER_ERROR_FORMAT_BLOCK_SWITCH) hisn_fix_refused(HISN_FIX_BROTLI);
            return COMPRESSION_STATUS_ERROR;
    }
}

static compression_status destroy(compression_stream *s) {
    own_state *o = own(s);
    if (!o) return orig_destroy(s);
    s->state = NULL;
    BrotliDecoderDestroyInstance(o->decoder);
    o->mark = 0;
    free(o);
    return COMPRESSION_STATUS_OK;
}

// Answers as the system's function does for Brotli: 0 unless the whole output fits, and no large windows. (The SDK header
// says that a cut output returns the size of the room; that is true for the other formats only.)
static size_t decode_buffer(uint8_t *restrict out, size_t room, const uint8_t *restrict in, size_t size, void *restrict scratch, compression_algorithm algorithm) {
    if (algorithm != COMPRESSION_BROTLI) return orig_buffer(out, room, in, size, scratch, algorithm);
    return BrotliDecoderDecompress(size, in, &room, out) == BROTLI_DECODER_RESULT_SUCCESS ? room : 0;
}

static bool install(void) {
    // Found at run time, not linked, so that no process loads libcompression because of this patch.
    void *i = dlsym(RTLD_DEFAULT, "compression_stream_init"), *p = dlsym(RTLD_DEFAULT, "compression_stream_process");
    void *d = dlsym(RTLD_DEFAULT, "compression_stream_destroy"), *b = dlsym(RTLD_DEFAULT, "compression_decode_buffer");
    if (!i || !p || !d || !b) return false;
    // `init` comes last: only a stream it opened is treated differently by the other two, so a half-finished change does nothing.
    MSHookFunction(p, (void *)process, (void **)&orig_process);
    if (orig_process) MSHookFunction(d, (void *)destroy, (void **)&orig_destroy);
    if (orig_destroy) MSHookFunction(i, (void *)init, (void **)&orig_init);
    // Apps need this one too: CoreText unpacks WOFF2 fonts with it, and any app may call it itself.
    if (orig_init) MSHookFunction(b, (void *)decode_buffer, (void **)&orig_buffer);
    return orig_init && orig_buffer;
}

// Every hook costs a process 64 to 112 KB, so plain system services are left out: they talk to Apple's servers only.
// nsurlsessiond is the one that downloads for apps.
static bool here(void) { return hisn_fix_in_bundle() || strcmp(hisn_fix_program(), "nsurlsessiond") == 0; }

const hisn_fix hisn_fix_BROTLI = {"/usr/lib/libcompression.dylib", here, install, false};
