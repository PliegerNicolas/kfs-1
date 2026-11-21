#ifndef DRIVERS_INPUT_KEYBOARD_H
# define DRIVERS_INPUT_KEYBOARD_H

# include <stdbool.h>
# include <stdint.h>

/* Scancodes (set 1) of the function keys F1 to F4. */
# define KEY_SC_F1  0x3B
# define KEY_SC_F2  0x3C
# define KEY_SC_F3  0x3D
# define KEY_SC_F4  0x3E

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

#endif /* DRIVERS_INPUT_KEYBOARD_H */