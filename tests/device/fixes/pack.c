// Packs standard input with brotli, for the download test. Runs on the Mac.
#include <compression.h>
#include <stdio.h>
#include <stdlib.h>
int main(void) {
    size_t room = 4 << 20;
    unsigned char *in = malloc(room), *out = malloc(room);
    size_t n = fread(in, 1, room, stdin), m = compression_encode_buffer(out, room, in, n, NULL, COMPRESSION_BROTLI);
    return !m || fwrite(out, 1, m, stdout) != m;
}
