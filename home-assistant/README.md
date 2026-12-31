# Home Assistant notifications and optional recovery

The example blueprints are independent of the firmware and work with any
relevant temperature sensors and smart plugs exposing switch entities.
These are reusable reference automations; validate in your HA version and test
with a non-critical load before enabling on an actual appliance.

## Initial setup

1. Add the ESPHome device to HA. Verify the two temperature entity IDs and check readings against another thermometer. Ensure the monitor is powered separately from appliance plugs.
2. Add the [Uptime integration](https://www.home-assistant.io/integrations/uptime/) via Settings → Devices & services. Use its timestamp sensor (HA start time), not a numeric uptime in seconds. Check that the state is a valid date/time. All examples require this sensor: they intentionally suppress alerts if its state is unavailable and should be checked after HA upgrades. The default five-minute startup grace suppresses restart-related messages but alerts on continuing faults after the grace.
3. Enable Home Assistant Companion notifications and test your actual notification action (e.g. `notify.mobile_app_your_phone`) from Developer Tools. Each blueprint asks for that action name, not a phone identifier from another installation.
4. Copy the three YAML files in `blueprints/` to `/config/blueprints/automation/fridge_freezer_monitor/`; reload automations or restart HA. In Settings → Automations & scenes → Blueprints, create automation instances from the imported blueprints.

## Local display controls

After flashing the current firmware, the ESPHome device exposes **Swap Display Sides** (a persistent switch) and **Refresh Display** (a button). Add them to a dashboard if desired; no Home Assistant helper or automation is required. These controls affect only the display, not the reported temperature entities or watchdogs. Use the actual entity IDs from your installation.

## Plug watchdog — one instance per appliance

Create a separate **Dropdown** helper (input_select) for each plug, with exactly the following options (first option normal):
```text
normal
off_alerted
attempting
off_failed
offline
offline_attempted
```

Select the correct plug's switch, helper, uptime, appliance name and notification action. Set initial helper state to normal, and allow it to restore state after restart (do not configure a fixed initial state). **Auto-restore is disabled by default.** If your appliance and plug explicitly permit automatic recovery after loss of power, enable it and set a compressor rest interval at least as long as the manufacturer requires (default 5 min). Disable the automation for defrosting, cleaning, servicing or planned power-off. Never automatically re-energise a socket that has tripped a protective device, shows overheating or is known faulty.

| Condition | Behaviour |
|---|---|
| Plug reports OFF, auto-restore disabled | Emergency notification after 1 minute of observed OFF |
| Plug reports OFF, auto-restore enabled | Wait at least 5 min (configurable); send one ON command, then verify on subsequent polls |
| Plug ON and stable for at least 60 s after an incident | Recovery notification; avoids claiming that relay state proves cooling |
| Plug stays OFF after recovery attempt | Emergency notification, latch until stable ON; no repeated automatic ON attempts |
| Plug unknown or unavailable for 2 min | Emergency notification, check manually; power state cannot be verified |
| Plug reconnects OFF after a failed attempt | Emergency notification; no repeat attempt until stable ON |
| HA startup | Grace period, then recheck remaining incidents |

The automation polls every minute; timings include up to one additional poll interval. State latches suppress repeated incident alerts. An OFF state can be intentional; always disable the automation before maintenance. Do not force power after a protective trip. An ON report is only the plug's relay state; it does not verify compressor operation or mains voltage at the appliance. If available, power metering can provide additional diagnostic data, but cycling compressor loads mean zero watts is not necessarily a fault.

## Temperature / probe watchdog — one instance per appliance

For each instance create a separate Dropdown helper (input_select) with `normal`, `unavailable`, `warm` and a separate Date and/or time helper (input_datetime) with **both date and time**. Initialise that date/time helper to a past date before the HA boot time (e.g. 2000-01-01 00:00:00) and dropdown to normal. Do not fix initial values so latches can survive reboot.

Choose the correct temperature sensor in °C, two helpers, uptime and notification action. Suggested starting warning values for investigation: fridge above 5 °C for 15 minutes, freezer above -15 °C for 15 minutes. Adjust for normal defrost cycles and door opening after observing data. These are operational warning examples, not food safety guarantees. A reported warm condition is sampled once per minute and can miss short intervening changes. Warm observations restart after HA reboots; unavailable temperature alerts fire after 2 minutes plus startup grace if applicable. A valid reading within the configured limit clears the latch and notifies once.

## Generic device-offline monitor

For each entity that normally has a known state (including Zigbee/Z-Wave), create a dedicated Toggle helper (input_boolean), initially off, that restores its state. Configure one automation instance per entity with appropriate offline timeout and the uptime sensor. Only a new unavailable incident sends an alert; a known state stable for 60 seconds clears it. Avoid duplicate alerts if the plug or temperature is already watched by the other blueprints.

## Phone emergency notification settings

The optional emergency data field is passed through as the mobile notification data object. The default is an ordinary notification. To request a critical notification, configure and test the platform-specific fields in the blueprint.

For iOS Companion (requires critical-alert permission):
```yaml
push:
  sound:
    name: default
    critical: 1
    volume: 1.0
```

For Android Companion (check OS notification channel/DND permissions; exact behaviour varies by device):
```yaml
ttl: 0
priority: high
channel: alarm_stream
```

See [Companion critical notifications](https://companion.home-assistant.io/docs/notifications/critical-notifications/) and [blueprint selectors](https://www.home-assistant.io/docs/blueprint/selectors/). Notification delivery relies on network, mobile device settings and infrastructure. Critical alerts are not a guaranteed alarm service.

## Acceptance tests

Before relying on the installation, test via a non-critical lamp or spare rated socket. Have physical access to the appliance.

- Normal: both sensors valid; plug ON; latches normal.
- Test alert-only: set test plug OFF; confirm one emergency, no retries, recovery notification after ON.
- Test optional recovery: enable restore on a test load; set OFF; confirm the configured delay, one ON command, stable reporting and recovery notification.
- Test recovery failure (simulated non-responsive switch, no live protective trip): confirm one urgent notification and no repeat attempts.
- Test plug unavailable (test load disconnected): verify offline alert and recovery.
- Disconnect probe; verify invalid reading and fault alert, then reconnect and verify clear.
- Warm a test probe, hold above configured threshold; confirm delayed warning and recovery after cooling.
- Restart HA while test devices reconnect; verify no restart flood, alerts for continuing outages, and latches persist.
- Verify notifications arrive even when phone is locked or in Do Not Disturb according to permissions.
- Verify the monitor LED and display and review HA history regularly. Use independent alarm/backup arrangements for important cold storage.
