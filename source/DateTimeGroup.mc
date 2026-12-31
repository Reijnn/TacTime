import Toybox.Lang;
import Toybox.System;
import Toybox.Time;

(:glance)
function dtg(now as Time.Moment, local as Boolean) as String {
    return local ? dateTimeGroup(Time.Gregorian.info(now, Time.FORMAT_SHORT), System.getClockTime().timeZoneOffset)
        : dateTimeGroup(Time.Gregorian.utcInfo(now, Time.FORMAT_SHORT), 0);
}

// DDHHMM + zone letter + mmmYY for time t at UTC offset off (seconds),
// e.g. 052125ZMAR25 in UTC, 052225AMAR25 local at UTC+1
(:glance)
function dateTimeGroup(t as Time.Gregorian.Info, off as Number) as String {
    var h = off / 3600;

    // Zone letters for UTC-12..UTC+12; J means local time with no zone letter
    var zone = "J";
    if (off % 3600 == 0 && h.abs() <= 12) {
        zone = "YXWVUTSRQPONZABCDEFGHIKLM".substring(h + 12, h + 13);
    }

    var m = (t.month as Number) * 3;
    return t.day.format("%02d") + t.hour.format("%02d") + t.min.format("%02d")
        + zone + "JANFEBMARAPRMAYJUNJULAUGSEPOCTNOVDEC".substring(m - 3, m) + t.year.toString().substring(2, 4);
}
