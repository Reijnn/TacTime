import Toybox.Application;
import Toybox.Lang;

(:glance)
function setting(key as String) as Number {
    return Properties.getValue(key) as Number;
}

// Shared by the watch menu and choice handler.
function options() as Array {
    return [
        ["show", "Time", [0, 1, 2], ["Local", "Zulu", "Both"]],
        ["color", "Color", [16777215, 65280, 16755200, 16711680, 43775, 65535], ["White", "Green", "Amber", "Red", "Blue", "Cyan"]],
        ["precision", "MGRS digits", [8, 4, 6, 10], ["8 (10 m)", "4 (1 km)", "6 (100 m)", "10 (1 m)"]],
        ["format", "Coordinates", [0, 1, 2, 3], ["MGRS", "UTM", "Decimal degrees", "DMS"]],
        ["gps", "GPS", [0, 1, 2], ["Continuous", "Single fix", "Off"]],
        ["buzz", "Fix vibration", [1, 0], ["On", "Off"]],
        ["age", "Position age", [1, 0], ["On", "Off"]],
        ["night", "Night mode", [0, 1], ["Off", "On"]],
    ];
}
