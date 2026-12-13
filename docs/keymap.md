# Keymap

Layers: BASE, LOWER (hold Enter), RAISE (hold Space), ADJUST (LOWER + RAISE, either order), MOUSE (automatic when the ball moves).
Source: `firmware/zmk-config/boards/shields/wk42/wk42-keymap.dtsi`. Everything can be changed at runtime with DYA Studio.

## Thumbs
```
Left  (outer → inner):  ALT | CTRL | ENTER (hold = LOWER)
Right (inner → outer):  SPACE (hold = RAISE) | GUI | ~ (Shift = `)
```

## BASE
```
ESC   Q  W  E  R  T        Y  U  I  O  P  BSPC
TAB   A  S  D  F  G        H  J  K  L  ;  '
SHFT  Z  X  C  V  B        N  M  ,  .  /  SHFT
```

## LOWER — numpad on the right
```
ESC  !  @  #  $  %         -  7  8  9  *  BSPC
_    (  )  [  ]  |         +  4  5  6  /  ENTER
\    ^  &  ç  {  }         =  1  2  3  ,  .
                           0 on the Space thumb (tap = 0, hold = RAISE)
```

## RAISE — navigation
```
---   PRTSC  INS   MENU  C-S-c  C-S-v     PGUP  HOME  ↑   END  ---  DEL
---   GUI    ALT   CTRL  SHIFT  ---       PGDN  ←     ↓   →    ---  BSPC
CAPS  C-z    C-x   C-c   C-v    C-l       C-u   ---   --- ---  ---  ---
```
Holding RAISE turns the trackball into a scroll wheel.

## ADJUST
```
BT_CLR   BT0   BT1   BT2   BT3   BT4        ---  F7  F8  F9  F12  ---
OUT_USB  BRI-  BRI+  ANIM  PAL   ---        ---  F4  F5  F6  F11  ---
OUT_BLE  ---   ---   ---   RESET BOOT       ---  F1  F2  F3  F10  BOOT(right)
```
BRI-/BRI+ = dongle screen brightness (F23/F24), ANIM = screen animation (F21), PAL = colour palette (F20).

## MOUSE (automatic)
Turns on when the ball moves, off 1.5 s after it stops or when you type.
G / H = left click, F / J = middle, D / K = right.
Dial (left): scroll; press = middle click.
