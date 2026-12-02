#include <stdlib.h>
#include <stdio.h>
#include <stdint.h>
#include <string.h>

#include "common.h"

uint8_t output[0x700];
int frame_start = (5 * 32 + 6) * 2;

void trim_tilemap(const uint8_t *data, int filesize) {
    int pos = 0;
    int frame_end = (22 * 32 + 26) * 2;
    for (int i = 0; i < frame_start; i++) output[pos++] = data[i];
    for (int row = 0; row < 17; row++)
        for (int i = 0; i < 12 * 2; i++)
            output[pos++] = data[frame_start + 20 * 2 + row * 32 * 2 + i];
    for (int i = frame_end; i < filesize; i++) output[pos++] = data[i];
}

void expand_tilemap(const uint8_t *data, int filesize) {
    int pos = 0;
    int frame_end = frame_start + 18 * 12 * 2;
    for (int i = 0; i < frame_start; i++) output[pos++] = data[i];
    for (int row = 0; row < 18; row++) {
        for (int i = 0; i < 20 * 2; i++) output[pos++] = 0;
        for (int i = 0; i < 12 * 2; i++) output[pos++] = data[frame_start + row * 12 * 2 + i];
    }
    for (int i = frame_end; i < filesize; i++) output[pos++] = data[i];
}

int main(int argc, char *argv[]) {
    int revert = 0;
    int i = 1;
    if (i < argc && !strcmp(argv[i], "-r")) { revert = 1; i++; }
    if (argc - i < 2) {
        fprintf(stderr, "Usage: trim_sgb_tilemap [-r] infile.tilemap outfile.tilemap\n");
        return 1;
    }
    int in_size = revert ? 0x430 : 0x700;
    int filesize;
    uint8_t *data = read_u8(argv[i], &filesize);
    if (filesize != in_size) {
        fprintf(stderr, "Input SGB tilemap has wrong size.\n");
        return 1;
    }
    if (revert) expand_tilemap(data, filesize);
    else trim_tilemap(data, filesize);
    write_u8(argv[i + 1], output, revert ? 0x700 : 0x430);
    free(data);
    return 0;
}