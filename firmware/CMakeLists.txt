# The PAW3222 and hires-dial drivers include ZMK headers (drivers/behavior.h, zmk/...).
zephyr_include_directories(${ZEPHYR_BASE}/../zmk/app/include)
add_subdirectory(zmk-config)
add_subdirectory(modules/paw3222-wk42)
