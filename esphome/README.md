# ESPHome setup

1. Copy `garage-fridge-freezer.yaml` to ESPHome Device Builder. Merge the example secret keys into your existing ESPHome `secrets.yaml`, not Home Assistant Core's secrets file.
2. Generate a unique API encryption key (32 random bytes encoded in base64; e.g. `openssl rand -base64 32`) and OTA password (e.g. `openssl rand -hex 24`). Never commit secrets.yaml.
3. Validate and install using USB on the bare ESP32-C3. If USB is not detected, try a known data cable, hold BOOT and tap RESET; select the correct board. After the initial USB flash, use OTA.
4. Connect a single DS18B20 and restart. The 1-Wire scan in ESPHome logs reports the detected ROM address. Label it and repeat with the other probe. Replace both placeholder addresses in the YAML with the actual 64-bit addresses; keep the physical fridge and freezer probes correctly assigned; use the layout switch to change their visual positions. Reflash and verify.
5. Add the discovered ESPHome node to Home Assistant using the matching API key. Check temperature and diagnostic entities.
6. Verify the display orientation and colour order; panels and LED modules vary. The tested configuration uses ESPHome 2026.12.3, `epaper_spi` with the `ssd1683` driver, native 122 × 250 pixels, rotation 270°, `mirror_y: true`, and software SPI. Other panel revisions may need different driver or orientation settings.

Both probes update every 10 s. A stale/missing reading becomes a fault. The clock is synced from Home Assistant. While HA/network is unavailable, local temperature and LED logic continue; the timestamp may be unsynced. E-paper retains an image when power is removed.

## Display refresh and layout controls

In Home Assistant, open the ESPHome device under Settings → Devices & services → ESPHome. Two controls appear automatically after installation:

| Control | Behaviour |
|---|---|
| Swap Display Sides (switch) | Off = freezer left, fridge right (default); on = fridge left, freezer right. The ESP32 remembers the setting across restarts. Both labels, readings and warnings move together; sensor identities, thresholds and LED behaviour do not change. |
| Refresh Display (button) | Force a full redraw, even with unchanged readings. If the panel is busy, wait up to 30 seconds before skipping and logging a warning. |

The local refresh scheduler checks once per second and waits until the panel is idle. It requests a full redraw in these circumstances:

| Trigger | Timing |
|---|---|
| Either temperature changes by at least 0.5 °C compared with the last drawn value | At least 60 seconds since the last redraw |
| No redraw for 10 minutes | Scheduled refresh, including the timestamp |
| Warning level or probe validity changes | As soon as the display is idle |
| API connection, clock validity or layout selection changes | As soon as the display is idle |
| Manual refresh button | As soon as idle (30 s timeout) |

The timestamp indicates when the screen was last drawn, not the age of the last sensor sample. Sensor reporting, LED logic and Home Assistant alerts are independent of display timing. The firmware logs the reasons for automatic redraws under the `display_refresh` tag.

For other installations, the Home Assistant entity IDs depend on the ESPHome device name. With the default name they are normally `switch.garage_fridge_freezer_swap_display_sides` and `button.garage_fridge_freezer_refresh_display`. Adjust the device name, friendly name, time zone and secret values for your own installation.

### Display acceptance checks

- With valid probes at normal temperatures, verify less than 0.5 °C change does not trigger an early refresh; verify a cumulative change of at least 0.5 °C does once the 60-second interval has elapsed.
- With stable readings, verify a redraw after 10 minutes.
- Change warning level or disconnect a test probe; verify the display updates without waiting for the normal temperature interval.
- Toggle Swap Display Sides in both directions; verify all headings, readings and warning labels move together, then restart and verify the choice persists.
- Press Refresh Display; verify a full redraw.
- Confirm that temperature entity IDs and LED operation have not changed.

The prototype's firmware was compiled and installed successfully, and the manual redraw and layout-triggered redraws were confirmed in device logs. The temperature-triggered and 10-minute paths, physical sensor readings and persistence across power loss still require end-to-end acceptance testing.

| LED | Meaning |
|---|---|
| Purple blink | Startup while probes initialise (up to 45 seconds) |
| Green slow pulse | Both temperatures normal, HA API connected |
| Blue slow pulse | Both temperatures normal, HA API not connected |
| Amber blink | Temperature outside normal range |
| Red fast blink | Missing/invalid probe or critical warm reading |
| Off for an extended time | No visible heartbeat; investigate supply, board or LED |

The temperature limits are display warning defaults, not food safety determinations. The monitor never controls a fridge or freezer directly.
