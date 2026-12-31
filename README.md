# TacTime

A Garmin Connect IQ widget that shows the military Date-Time Group (DTG) and your MGRS grid position at a glance.

```
301412AOCT26
31U FT 4533 7324
```

## Using TacTime

The glance shows a Date-Time Group and MGRS grid without starting GPS. Open it for the full-screen display. Use the next-page action (Down on supported watches) to cycle through Local, Zulu and Both. Press Select or Menu, or tap the screen for settings, Save position and Saved positions.

- **Time** uses the watch's local date and NATO zone letter or UTC with Z. Non-whole-hour offsets and offsets beyond ±12 hours use J. Both puts Zulu on the glance and adds local time above it on the full screen.
- **Position** shows NO FIX when unavailable. The ring or bar flashes while searching. POOR, FAIR and GOOD indicate Garmin's fix quality. LOST means the app had a live fix and is searching again.
- **Freshness** uses the GPS timestamp. A last-known position or one at least a minute old gets a ~ on the glance and LAST on the full screen. Age is shown when enabled and space permits. A question mark means the age is unknown.
- **Single fix** stops GPS after a good fix and labels the result HELD. Reopen the widget for a new fix. Off uses the watch's last position. Continuous requests multi-band GPS where supported. Closing the full screen stops the widget's GPS requests.
- **Saved positions** stores the last ten manual captures on the watch, newest first. Each entry keeps the coordinates as displayed when the menu opened and the fix's Zulu DTG, or “Time unknown” if unavailable. Saving also works with last-known positions. The eleventh capture replaces the oldest.

## Settings

| Setting | Choices | Default |
|---|---|---|
| Time | Local, Zulu, Both | Local |
| Color | White, Green, Amber, Red, Blue, Cyan | White |
| Coordinates (full screen) | MGRS, UTM, decimal degrees, DMS | MGRS |
| MGRS digits | 4 (1 km), 6 (100 m), 8 (10 m), 10 (1 m) | 8 |
| GPS | Continuous, Single fix, Off | Continuous |
| Fix vibration | Once on first good fix, or off | On |
| Position age | On, Off | On |
| Night mode | Dim red on color screens, white on monochrome | Off |

MGRS digits specify grid resolution. Actual accuracy depends on the GPS fix. UTM uses zone and hemisphere followed by easting and northing in meters. Polar locations use UPS grids. Night mode applies to the widget content. Garmin controls the system menus and backlight.

## Building

Requires the [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) and a developer key.

```sh
monkeyc -f monkey.jungle -d enduro3 -o bin/TacTime.prg -y <developer_key>      # one device
monkeyc --unit-test -f monkey.jungle -d enduro3 -o bin/test.prg -y <developer_key> && monkeydo bin/test.prg enduro3 -t
monkeyc -e -r -f monkey.jungle -o bin/TacTime.iq -y <developer_key>           # store package
```

## License

MIT, see [LICENSE](LICENSE).
