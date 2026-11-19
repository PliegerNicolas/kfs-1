#ifndef DRIVERS_KEYBOARD_H
# define DRIVERS_KEYBOARD_H

# include <stdbool.h>
# include <stdint.h>

/* Modifier flags (can be combined with |). */
enum key_modifier {
    KEY_MOD_SHIFT = 1 << 0,
    KEY_MOD_CTRL = 1 << 1,
    KEY_MOD_ALT = 1 << 2,
    KEY_MOD_CAPS_LOCK = 1 << 3,
};

/* One key press or release. */
struct key_event {
    uint8_t scancode;   /* Make code, without the release bit. */
    bool    extended;   /* True if the key was preceded by 0xE0. */
    bool    pressed;    /* True on press, false on release. */
    char    ascii;      /* Character produced, or '\0' if none. */
    uint8_t modifiers;  /* KEY_MOD_* flags active during the event. */
};

/* Non-blocking: returns true and fills event if a key event is available. */
bool    keyboard_poll(struct key_event *event);

#endif /* DRIVERS_KEYBOARD_H */