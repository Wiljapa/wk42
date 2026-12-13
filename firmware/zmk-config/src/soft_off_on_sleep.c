/*
 * wk42: quando o ZMK decide dormir por inatividade (CONFIG_ZMK_IDLE_SLEEP_TIMEOUT), desliga em
 * soft off. So o soft off arma o "zmk,gpio-key-wakeup-trigger" (tecla de acordar); o sono normal
 * dependeria do kscan, que no charlieplex sem interrupcao nao consegue acordar a placa.
 * SPDX-License-Identifier: MIT
 */
#include <zephyr/kernel.h>
#include <zmk/event_manager.h>
#include <zmk/events/activity_state_changed.h>
#include <zmk/pm.h>

static int wk42_soft_off_listener(const zmk_event_t *eh) {
    const struct zmk_activity_state_changed *ev = as_zmk_activity_state_changed(eh);
    if (ev != NULL && ev->state == ZMK_ACTIVITY_SLEEP) {
        zmk_pm_soft_off(); /* nao volta: a placa desliga e so liga pela tecla de acordar */
    }
    return ZMK_EV_EVENT_BUBBLE;
}

ZMK_LISTENER(wk42_soft_off, wk42_soft_off_listener);
ZMK_SUBSCRIPTION(wk42_soft_off, zmk_activity_state_changed);
