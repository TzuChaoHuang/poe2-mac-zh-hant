#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/clonefile.h>

int main(int argc, char **argv)
{
    if (argc != 4) {
        fputs("Usage: ggpk-fileops clone|swap source destination\n", stderr);
        return EXIT_FAILURE;
    }

    int result;
    if (strcmp(argv[1], "clone") == 0) {
        result = clonefile(argv[2], argv[3], CLONE_NOFOLLOW);
    } else if (strcmp(argv[1], "swap") == 0) {
        result = renamex_np(argv[2], argv[3], RENAME_SWAP);
    } else {
        fputs("Unknown GGPK file operation\n", stderr);
        return EXIT_FAILURE;
    }

    if (result != 0) {
        perror(argv[1]);
        return EXIT_FAILURE;
    }
    return EXIT_SUCCESS;
}
