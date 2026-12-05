#include "boot.h"
#include "request.h"
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/sysctl.h>
#include <unistd.h>
#include <uuid/uuid.h>

static const char boot_record[] = "boot-session-uuid";
static const char ownership_record[] = "sleep-disabled-owner";

enum record_status { RECORD_MISSING, RECORD_CURRENT, RECORD_OLD_OR_INVALID };

static bool private_root_file(int descriptor, bool directory) {
    struct stat info;
    return fstat(descriptor, &info) == 0 && info.st_uid == 0 && !(info.st_mode & 0077) &&
           (directory ? S_ISDIR(info.st_mode) : S_ISREG(info.st_mode) && info.st_nlink == 1);
}

static int update_record(int directory, const char *name, const char *boot) {
    char temporary[64];
    snprintf(temporary, sizeof(temporary), ".boot-session-%u", arc4random());
    int file = openat(directory, temporary, O_WRONLY | O_CREAT | O_EXCL | O_NOFOLLOW, 0600);
    if (file < 0)
        return -1;
    size_t length = strlen(boot);
    int result = -1;
    if (write(file, boot, length) == (ssize_t)length && fsync(file) == 0 &&
        renameat(directory, temporary, directory, name) == 0 && fsync(directory) == 0)
        result = 0;
    close(file);
    unlinkat(directory, temporary, 0);
    return result;
}

static enum record_status read_record(const struct helper_boot *boot, const char *name) {
    int file = openat(boot->directory, name, O_RDONLY | O_NOFOLLOW | O_NONBLOCK);
    if (file < 0)
        return errno == ENOENT ? RECORD_MISSING : RECORD_OLD_OR_INVALID;
    char previous[37];
    ssize_t count = private_root_file(file, false) ? read(file, previous, sizeof(previous)) : -1;
    close(file);
    return count == 36 && memcmp(previous, boot->uuid, 36) == 0 ? RECORD_CURRENT : RECORD_OLD_OR_INVALID;
}

static int open_state_directory(void) {
    int parent = open("/Library/Application Support", O_RDONLY | O_DIRECTORY | O_NOFOLLOW);
    if (parent < 0)
        return -1;
    struct stat info;
    int directory = -1;
    if (fstat(parent, &info) == 0 && info.st_uid == 0 && !(info.st_mode & 0022) &&
        (mkdirat(parent, HELPER_APP_IDENTIFIER, 0700) == 0 || errno == EEXIST))
        directory = openat(parent, HELPER_APP_IDENTIFIER, O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC);
    close(parent);
    if (directory >= 0 && !private_root_file(directory, true)) {
        close(directory);
        return -1;
    }
    return directory;
}

bool helper_store_ownership(const struct helper_boot *boot, bool owned) {
    if (boot->directory < 0)
        return false;
    if (owned)
        return update_record(boot->directory, ownership_record, boot->uuid) == 0;
    if (unlinkat(boot->directory, ownership_record, 0) != 0)
        return errno == ENOENT;
    return fsync(boot->directory) == 0;
}

int cleanup_boot(struct helper_boot *boot, bool *owned) {
    *boot = (struct helper_boot){.directory = -1};
    *owned = false;
    size_t length = sizeof(boot->uuid);
    uuid_t parsed;
    if (sysctlbyname("kern.bootsessionuuid", boot->uuid, &length, NULL, 0) != 0 || boot->uuid[36] != '\0' ||
        uuid_parse(boot->uuid, parsed) != 0)
        return -1;
    boot->directory = open_state_directory();
    if (boot->directory < 0)
        return -1;

    enum record_status previous = read_record(boot, boot_record);
    enum record_status ownership = read_record(boot, ownership_record);
    *owned = ownership == RECORD_CURRENT;
    // 読めない起動の記録は前の起動と区別できない。今の起動の所有だけは、再接続を待つために保つ。
    if (previous == RECORD_OLD_OR_INVALID && !*owned && !helper_set_sleep_disabled(false))
        return -1;
    if (ownership == RECORD_OLD_OR_INVALID && !helper_store_ownership(boot, false))
        return -1;
    return previous == RECORD_CURRENT ? 0 : update_record(boot->directory, boot_record, boot->uuid);
}
