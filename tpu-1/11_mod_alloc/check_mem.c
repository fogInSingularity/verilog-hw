#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdbool.h>

#include <sys/ioctl.h>
#include <unistd.h>
#include <fcntl.h>

#include "cmds.h"

#define DEV "/dev/alloc"

int main(int argc, char** argv) {
    if (argc != 3) {
        fprintf(stderr, "Usage: %s kmalloc|vmalloc size\n", argv[0]);
        return EXIT_FAILURE;
    }

    unsigned long long size = strtoull(argv[2], NULL, 10);

    _Bool is_kmalloc;

    if (strcmp(argv[1], "kmalloc") == 0) {
        is_kmalloc = true;
    } else if (strcmp(argv[1], "vmalloc") == 0) {
        is_kmalloc = false;
    } else {
        fprintf(stderr, "Expect kmalloc or vmalloc\n");
        return EXIT_FAILURE;
    }

    int fd = open(DEV, O_RDONLY);
    if (fd < 0) {
        perror("open " DEV);
        return EXIT_FAILURE;
    }

    int err = ioctl(fd, is_kmalloc ? CHECK_KMALLOC : CHECK_VMALLOC, &size);
    if (err < 0) {
        perror("ioctl " DEV);
        close(fd);
        return EXIT_FAILURE;
    }

    printf("success!\n");
    close(fd);

    return 0;
}
