# ESPHome setup

1. Copy `garage-fridge-freezer.yaml` to ESPHome Device Builder. Merge the example secret keys into your existing ESPHome `secrets.yaml`, not Home Assistant Core's secrets file.
2. Generate a unique API encryption key (32 random bytes encoded in base64; e.g. `openssl rand -base64 32`) and OTA password (e.g. `openssl rand -hex 24`). Never commit secrets.yaml.
3. Validate and install using USB on the bare ESP32-C3. If USB is not detected, try a known data cable, hold BOOT and tap RESET; select the correct board. After the initial USB flash, use OTA.
4. Connect a single DS18B20 and restart. The 1-Wire scan in ESPHome logs reports the detected ROM address. Label it and repeat with the other probe. Replace both placeholder addresses in the YAML with the actual 64-bit addresses; keep the physical fridge and freezer probes correctly assigned; use the layout switch to change their visual positions. Reflash and verify.
5. Add the discovered ESPHome node to Home Assistant using the matching API key. Check temperature and diagnostic entities.
6. Verify the display orientation and colour order; panels and LED modules vary. The tested configuration uses ESPHome 2026.12.3, `epaper_spi` with the `ssd1683` driver, native 122 × 250 pixels, rotation 270°, `mirror_y: true`, and software SPI. Other panel revisions may need different driver or orientation settings.

Both probes update every 10 s. A stale/missing reading becomes a fault. The clock is synced from Home Assistant. While HA/network is unavailable, local temperature and LED logic continue; the timestamp may be unsynced. E-paper retains an image when power is removed.

## Probe calibration

The public YAML starts with a separate `offset: 0.0` filter for each DS18B20. The installed prototype was calibrated at the ice point, but the correction is specific to each individual sensor.

1. Use a cup of crushed ice and just enough clean water to fill the gaps (no salt). Stir gently and allow the mixture to equilibrate.
2. With offsets still at zero, immerse only the waterproof portion of both probes in the centre of the ice-water mixture. Keep the probes off the sides and bottom and all unsealed joints dry.
3. Wait around 10 minutes, stirring occasionally. Use Home Assistant history to check that each probe has reached a stable reading over several minutes.
4. Calculate an additive offset for each probe: **0.0 °C minus its average reading**. For example, a stable reading of −0.4 °C needs an offset of +0.4 °C. Set the respective `offset` values in the YAML.
5. Validate, install and repeat the check. Confirm both sensors are still mapped to the correct appliance.

An ice-point check corrects a local offset, not necessarily the error across the whole temperature range. For confidence at freezer temperatures, compare with a suitable calibrated reference thermometer near −18 °C. Do not assume close agreement between two probes guarantees accuracy.

## Display refresh and layout controls

In Home Assistant, open the ESPHome device under Settings → Devices & services → ESPHome. Two controls appear automatically after installation:

| Control | Behaviour |
|---|---|
| Swap Display Sides (switch) | Off = freezer left, fridge right (default); on = fridge left, freezer right. The ESP32 remembers the setting across restarts. Both labels, readings, arrows and warnings move together; sensor identities, thresholds and LED behaviour do not change. |
| Refresh Display (button) | Force a full redraw, even with unchanged readings. If the panel is busy, wait up to 30 seconds before skipping and logging a warning. |

The local refresh scheduler checks once per second and waits until the panel is idle. It requests a full redraw in these circumstances:

| Trigger | Timing |
|---|---|
| Either temperature changes by at least 0.5 °C compared with the last drawn value | At least 60 seconds since the last redraw |
| Either probe's trend changes (including returning to stable) | At least 60 seconds since the last redraw |
| No redraw for 10 minutes | Scheduled refresh, including the timestamp |
| Warning level or probe validity changes | As soon as the display is idle |
| API connection, clock validity or layout selection changes | As soon as the display is idle |
| Manual refresh button | As soon as idle (30 s timeout) |

### Temperature trend arrows

The numeric readings remain centred in each column; the left column's arrow is on its left edge and the right column's arrow is on its right edge. Each probe has its own rolling 30-sample history in RAM, sampled every 10 seconds. The firmware compares the current reading with the one approximately five minutes earlier.

| Indicator | Meaning |
|---|---|
| ↑ | Warming by at least 0.3 °C in five minutes (including a freezer becoming less negative) |
| ↓ | Cooling by at least 0.3 °C in five minutes |
| No arrow | Smaller change, insufficient history or invalid probe |

Allow roughly five minutes after startup or recovery from a missing probe before expecting a trend. The arrows are local indications of recent movement, not predictions or food safety judgements. Brief changes may not appear immediately because redraws are rate-limited.

The timestamp indicates when the screen was last drawn, not the age of the last sensor sample. Sensor reporting, LED logic and Home Assistant alerts are independent of display timing. The firmware logs the reasons for automatic redraws under the `display_refresh` tag.

For other installations, the Home Assistant entity IDs depend on the ESPHome device name. With the default name they are normally `switch.garage_fridge_freezer_swap_display_sides` and `button.garage_fridge_freezer_refresh_display`. Adjust the device name, friendly name, time zone and secret values for your own installation.

### Display acceptance checks

- With valid probes at normal temperatures and no change in trend or status, verify less than 0.5 °C change does not trigger an early refresh; verify a cumulative change of at least 0.5 °C does once the 60-second interval has elapsed.
- With stable readings, verify a redraw after 10 minutes.
- Allow five minutes of history, then warm or cool each probe by at least 0.3 °C over five minutes; check ↑/↓ at the outer edge without moving the number. Verify the arrow disappears after the trend stabilises, and that arrows follow the correct probe when the display is swapped.
- Disconnect and reconnect a test probe; confirm trend history resets and arrows remain absent until there is sufficient valid history.
- Change warning level or disconnect a test probe; verify the display updates without waiting for the normal temperature interval.
- Toggle Swap Display Sides in both directions; verify all headings, readings and warning labels move together, then restart and verify the choice persists.
- Press Refresh Display; verify a full redraw.
- Confirm that temperature entity IDs and LED operation have not changed.

The prototype's current firmware was compiled and installed successfully. Both installed sensors report to Home Assistant and were checked at the ice point. Manual refresh and layout-triggered redraws were previously confirmed in device logs. Confirm arrow alignment, temperature/trend-triggered and 10-minute redraws, LED brightness, and persistence across power loss on your own installation; not all of these paths have been independently end-to-end verified.

| LED | Meaning |
|---|---|
| Purple smooth pulse | Startup while probes initialise (up to 45 seconds) |
| Green smooth pulse | Both temperatures normal, HA API connected |
| Blue smooth pulse | Both temperatures normal, HA API not connected |
| Amber smooth pulse | Temperature outside normal range |
| Red fast blink | Missing/invalid probe or critical warm reading |
| Off for an extended time | No visible heartbeat; investigate supply, board or LED |

All non-critical colours use a smooth 0% → 30% → 0% brightness cycle lasting four seconds, followed by one second off. Red flashes at 50% brightness, 250 ms on and 250 ms off. A momentarily dark LED is expected; watch for longer than five seconds before concluding that the heartbeat has stopped.

### Local warning thresholds

| Appliance | Normal display | Warning | Critical |
|---|---|---|---|
| Fridge | 0 to 5 °C | Below 0 or above 5 °C | Above 8 °C |
| Freezer | −15 °C or colder | Above −15 °C | Above −10 °C |

A missing or invalid probe displays a fault. Warning thresholds are operational alarm defaults, not recommended storage temperatures or food safety determinations. Aim for approximately 4 °C in the fridge and −18 °C or colder in the freezer; check with an independent thermometer in the appliance. The monitor never controls a fridge or freezer directly.
