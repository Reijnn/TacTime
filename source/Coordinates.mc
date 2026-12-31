import Toybox.Lang;
import Toybox.Position;
import Toybox.Time;

(:glance)
function valid(loc as Position.Location or Null) as Boolean {
    if (loc == null) { return false; }
    var d = loc.toDegrees();
    return d[0].abs() <= 90 && d[1].abs() <= 180;
}

(:glance)
function fixAge(stamp as Time.Moment or Null, now as Number) as Number {
    return stamp == null ? -1 : now - stamp.value();
}

(:glance)
function ageText(age as Number) as String {
    if (age < 0) { return "?"; }
    if (age < 60) { return "<1m"; }
    if (age < 3600) { return (age / 60) + "m"; }
    if (age < 86400) { return (age / 3600) + "h"; }
    return (age / 86400) + "d";
}

(:glance)
function quality(accuracy as Number, usable as Boolean, age as Number) as Number {
    if (!usable || accuracy == 0) { return 0; }
    return age >= 60 ? 1 : accuracy;
}

// The SDK packs five easting and five northing digits together.
// Truncate each separately. UPS grids omit the SDK's dummy zone 00.
(:glance)
function formatMgrs(s as String, digits as Number) as String {
    if (s.length() != 17) { return "NO FIX"; }
    var n = digits / 2;
    var start = s.substring(0, 2).equals("00") ? 2 : 0;
    return s.substring(start, 7) + s.substring(7, 7+n) + " " + s.substring(12, 12+n);
}

// Decode the SDK's WGS84 MGRS square to retain its zone selection.
// Columns repeat every three zones. Even zones start the row cycle at F.
function utm(s as String) as String {
    var zone = s.substring(0, 2).toNumber();
    if (zone == 0) { return "UPS " + formatMgrs(s, 10); }
    var band = "CDEFGHJKLMNPQRSTUVWX".find(s.substring(2, 3));
    var col = ["ABCDEFGH","JKLMNPQR","STUVWXYZ"][(zone-1)%3].find(s.substring(4, 5));
    var row = "ABCDEFGHJKLMNPQRSTUV".find(s.substring(5, 6));
    if (band == null || col == null || row == null) { return "NO FIX"; }
    // Minimum northing of each latitude band, in 100 km squares.
    var mins = [11,20,28,37,46,55,64,73,82,91,0,8,17,26,35,44,53,62,70,79];
    var north = (row + (zone % 2 == 0 ? 15 : 0)) % 20;
    while (north < mins[band]) { north += 20; }
    return s.substring(0,2) + (band < 10 ? "S " : "N ") + (col+1) + s.substring(7,12)
        + " " + north.format("%02d") + s.substring(12,17);
}

function coordinates(loc as Position.Location, fmt as Number, digits as Number) as String {
    if (fmt >= 2) {
        return fixDegrees(loc.toGeoString(fmt == 2 ? Position.GEO_DEG : Position.GEO_DMS));
    }
    var grid = loc.toGeoString(Position.GEO_MGRS);
    return fmt == 1 && grid.length() == 17 ? utm(grid) : formatMgrs(grid, digits);
}

// The SDK writes degrees as its own character U+E0B0, which some watch fonts (Venu Sq 2) cannot draw.
function fixDegrees(s as String) as String {
    var i = s.find((0xE0B0).toChar().toString());
    while (i != null) {
        s = s.substring(0, i) + (0xB0).toChar() + s.substring(i + 1, s.length());
        i = s.find((0xE0B0).toChar().toString());
    }
    return s;
}

// Garmin prefixes latitude and longitude with their hemispheres.
// Check the first character to exclude grid letters and the NO FIX label.
function coordinateBreak(grid as String) as Number or Null {
    var first = grid.substring(0, 1);
    if (!first.equals("N") && !first.equals("S")) { return null; }
    var east = grid.find("E");
    return east == null ? grid.find("W") : east;
}
