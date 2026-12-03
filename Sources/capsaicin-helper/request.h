#ifndef CAPSAICIN_HELPER_REQUEST_H
#define CAPSAICIN_HELPER_REQUEST_H
#include <stdbool.h>
#include <sys/types.h>
#include <xpc/xpc.h>

enum helper_command {
    HELPER_COMMAND_INVALID,
    HELPER_COMMAND_ON,
    HELPER_COMMAND_OFF,
};

struct helper_boot;

struct helper_state {
    size_t request_count;
    bool owns_sleep_disabled;
};

bool helper_set_sleep_disabled(bool disabled);
int helper_read_sleep_disabled(void);
enum helper_command helper_request_command(xpc_object_t request);
bool helper_uid_is_admin(uid_t uid);
bool helper_add_request(struct helper_state *state, bool *requested, uid_t uid, const struct helper_boot *boot);
bool helper_remove_request(struct helper_state *state, bool *requested, const struct helper_boot *boot);
bool helper_clear_owned_sleep(struct helper_state *state, const struct helper_boot *boot);
#endif
