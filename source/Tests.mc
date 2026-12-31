import Toybox.Lang;
import Toybox.Math;
import Toybox.Position;
import Toybox.Test;
import Toybox.Time;

// Run with: monkeyc --unit-test ... && monkeydo <prg> <device> -t

(:debug)
function assertEq(logger as Logger, got as String, want as String) as Void {
    logger.debug(got);
    Test.assertEqualMessage(got, want, got + " != " + want);
}

(:test)
function testDtgZoneLetters(logger as Logger) as Boolean {
    // 5 March 2025 21:25 UTC; only the zone letter depends on the offset here
    var t = Time.Gregorian.utcInfo(Time.Gregorian.moment({:year => 2025, :month => 3, :day => 5, :hour => 21, :minute => 25}), Time.FORMAT_SHORT);
    assertEq(logger, dateTimeGroup(t, 0), "052125ZMAR25");
    assertEq(logger, dateTimeGroup(t, 3600), "052125AMAR25");
    assertEq(logger, dateTimeGroup(t, -5 * 3600), "052125RMAR25");
    assertEq(logger, dateTimeGroup(t, 12 * 3600), "052125MMAR25");
    assertEq(logger, dateTimeGroup(t, -12 * 3600), "052125YMAR25");
    assertEq(logger, dateTimeGroup(t, 19800), "052125JMAR25"); // UTC+5:30 has no letter
    assertEq(logger, dateTimeGroup(t, 14 * 3600), "052125JMAR25"); // beyond +12
    return true;
}

(:test)
function testDtgPadsAndMonths(logger as Logger) as Boolean {
    var t = Time.Gregorian.utcInfo(Time.Gregorian.moment({:year => 2030, :month => 12, :day => 1, :hour => 0, :minute => 5}), Time.FORMAT_SHORT);
    assertEq(logger, dateTimeGroup(t, 0), "010005ZDEC30");
    return true;
}

(:test)
function testMgrs(logger as Logger) as Boolean {
    assertEq(logger, formatMgrs("31U FT 4533373249", 8), "31U FT 4533 7324");
    assertEq(logger, formatMgrs("00Z BA 0611998170", 8), "Z BA 0611 9817");
    assertEq(logger, coordinates(new Position.Location({:latitude => 52.0907, :longitude => 5.1214, :format => :degrees}), 0, 8), "31U FT 4533 7324");
    assertEq(logger, coordinates(new Position.Location({:latitude => -85.0, :longitude => 45.0, :format => :degrees}), 0, 8), "B FR 9278 9278");
    Test.assert(!valid(new Position.Location({:latitude => Math.PI, :longitude => Math.PI, :format => :radians})));
    Test.assert(!valid(null));
    return true;
}

(:test)
function testFixStates(logger as Logger) as Boolean {
    Test.assertEqual(0, quality(4, false, 0));
    Test.assertEqual(0, quality(0, true, 0));
    Test.assertEqual(1, quality(1, true, 0));
    Test.assertEqual(4, quality(4, true, 59));
    Test.assertEqual(1, quality(4, true, 60));
    Test.assertEqual(-1, fixAge(null, 100));
    assertEq(logger, ageText(-1), "?");
    assertEq(logger, ageText(59), "<1m");
    assertEq(logger, ageText(60), "1m");
    assertEq(logger, ageText(3600), "1h");
    assertEq(logger, ageText(86400), "1d");
    return true;
}

(:test)
function testGridFormats(logger as Logger) as Boolean {
    var grid = "31U FT 0012398765";
    assertEq(logger, formatMgrs(grid, 4), "31U FT 00 98");
    assertEq(logger, formatMgrs(grid, 6), "31U FT 001 987");
    assertEq(logger, formatMgrs(grid, 10), "31U FT 00123 98765");
    assertEq(logger, formatMgrs("", 8), "NO FIX");
    assertEq(logger, utm("31U FT 4533373249"), "31N 645333 5773249");
    assertEq(logger, utm("32N NF 0000000000"), "32N 500000 0000000");
    assertEq(logger, utm("56H LH 3436850948"), "56S 334368 6250948");
    assertEq(logger, utm("00Z BA 0611998170"), "UPS Z BA 06119 98170");
    return true;
}

(:test)
function testCalendar(logger as Logger) as Boolean {
    var leap = Time.Gregorian.moment({:year=>2024, :month=>2, :day=>29, :hour=>23, :minute=>59});
    assertEq(logger, dtg(leap, false), "292359ZFEB24");
    assertEq(logger, dtg(leap.add(new Time.Duration(60)), false), "010000ZMAR24");
    var end = Time.Gregorian.moment({:year=>2025, :month=>12, :day=>31, :hour=>23, :minute=>59});
    assertEq(logger, dtg(end.add(new Time.Duration(60)), false), "010000ZJAN26");
    var letters = "ZABCDEFGHIKLMNOPQRSTUVWXY";
    var t = Time.Gregorian.utcInfo(end, Time.FORMAT_SHORT);
    for (var i = 0; i < 25; i++) {
        var offset = i <= 12 ? i : 12-i;
        assertEq(logger, dateTimeGroup(t, offset*3600).substring(6,7), letters.substring(i,i+1));
    }
    return true;
}

(:test)
function testAlternates(logger as Logger) as Boolean {
    var loc = new Position.Location({:latitude=>-33.8688, :longitude=>151.2093, :format=>:degrees});
    for (var fmt = 1; fmt <= 3; fmt++) {
        var text = coordinates(loc, fmt, 8);
        logger.debug(text);
        Test.assert(text.length() > 10);
        if (fmt >= 2) { Test.assert(coordinateBreak(text) != null); }
    }
    var dms = coordinates(loc, 3, 8);
    Test.assert(dms.find((0xE0B0).toChar().toString()) == null);
    Test.assertEqual(4, dms.find((0xB0).toChar().toString()));
    var opts = options();
    for (var i = 0; i < opts.size(); i++) {
        Test.assert(opts[i][2].indexOf(setting(opts[i][0])) >= 0);
    }
    return true;
}

(:test)
function testBoundaries(logger as Logger) as Boolean {
    var west = new Position.Location({:latitude=>50.0, :longitude=>5.999, :format=>:degrees});
    var east = new Position.Location({:latitude=>50.0, :longitude=>6.001, :format=>:degrees});
    assertEq(logger, coordinates(west, 1, 8).substring(0,3), "31N");
    assertEq(logger, coordinates(east, 1, 8).substring(0,3), "32N");
    Test.assertEqual(4, coordinateBreak("N 10W 20"));
    Test.assert(coordinateBreak("31U ET 1234 5678") == null);
    // Local wall times on either side of the European spring change.
    var before = Time.Gregorian.moment({:year=>2026,:month=>3,:day=>29,:hour=>1,:minute=>59});
    var after = before.add(new Time.Duration(3660));
    assertEq(logger, dateTimeGroup(Time.Gregorian.utcInfo(before, Time.FORMAT_SHORT), 3600), "290159AMAR26");
    assertEq(logger, dateTimeGroup(Time.Gregorian.utcInfo(after, Time.FORMAT_SHORT), 7200), "290300BMAR26");
    return true;
}
