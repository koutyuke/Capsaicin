#ifndef CAPSAICIN_HELPER_BOOT_H
#define CAPSAICIN_HELPER_BOOT_H
#include <stdbool.h>

struct helper_boot {
    int directory;
    char uuid[37];
};

int cleanup_boot(struct helper_boot *boot, bool *owned);
bool helper_store_ownership(const struct helper_boot *boot, bool owned);
#endif
