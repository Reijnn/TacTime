import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Position;
import Toybox.System;
import Toybox.Time;
import Toybox.Timer;
import Toybox.WatchUi;

class TacTimeView extends WatchUi.View {
    private var _timer as Timer.Timer = new Timer.Timer();
    private var _buzzed as Boolean = false;
    private var _active as Boolean = false;
    private var _visible as Boolean = false;
    private var _hadLive as Boolean = false;
    private var _mode as Number = -1;
    private var _held as Position.Info or Null;
    var current as Position.Info or Null;

    function initialize() {
        View.initialize();
    }

    function onShow() as Void {
        _visible = true;
        configure();
    }

    function configure() as Void {
        if (!_visible) { return; }
        var mode = setting("gps");
        if (mode != _mode) {
            stopGps();
            _mode = mode;
            _held = null;
            _buzzed = false;
            _hadLive = false;
        }
        if (!_active && mode != 2 && _held == null) {
            _active = true;
            startGps(method(:onPosition));
        }
        WatchUi.requestUpdate();
    }

    function stopGps() as Void {
        if (_active) {
            _active = false;
            Position.enableLocationEvents(Position.LOCATION_DISABLE, null);
        }
    }

    function onHide() as Void {
        _visible = false;
        _timer.stop();
        stopGps();
    }

    function onPosition(info as Position.Info) as Void {
        if (!_active) { return; }
        var q = quality(info.accuracy, valid(info.position), fixAge(info.when, Time.now().value()));
        if (q >= Position.QUALITY_POOR) { _hadLive = true; }
        if (q == Position.QUALITY_GOOD) {
            if (!_buzzed && setting("buzz") == 1 && Attention has :vibrate) {
                Attention.vibrate([new Attention.VibeProfile(50, 300)]);
                _buzzed = true;
            }
            if (_mode == 1) {
                _held = info;
                stopGps();
            }
        }
        WatchUi.requestUpdate();
    }

    function tick() as Void {
        if (_visible) { WatchUi.requestUpdate(); }
    }

    function onUpdate(dc as Dc) as Void {
        var now = Time.now();
        var info = _held == null ? Position.getInfo() : _held as Position.Info;
        current = info;
        var age = fixAge(info.when, now.value());
        var q = quality(info.accuracy, valid(info.position), age);
        if (!_active && q > 0) { q = 1; }
        var searching = _active && q < 2;
        var status = _held != null ? "HELD" : (_mode == 2 ? "GPS OFF" :
            (searching ? (_hadLive ? "LOST" : "SEARCH") : ["","","POOR","FAIR","GOOD"][q]));
        if (q == 1) {
            if (_held == null) { status += " LAST"; }
            if (setting("age") == 1) { status += " " + ageText(age); }
        }
        // GPS callbacks drive live updates. Blink only while acquiring.
        var delay = 60 - now.value() % 60;
        if (q == 1 && age >= 0 && setting("age") == 1) {
            var untilAge = 60 - age % 60;
            if (untilAge < delay) { delay = untilAge; }
        }
        if (_visible) {
            _timer.stop();
            _timer.start(method(:tick), searching ? 1000 : delay * 1000, false);
        }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        var sub = (WatchUi has :getSubscreen) ? WatchUi.getSubscreen() : null;
        drawFixBar(dc, sub, q, searching);
        var grid = q == 0 ? "NO FIX" : coordinates(info.position, setting("format"), setting("precision"));
        var show = setting("show");
        render(dc, sub, dtg(now, show == 0), show == 2 ? dtg(now, true) : null, grid, status, q >= 2);
    }
}

function render(dc as Dc, sub as Graphics.BoundingBox or Null, primary as String,
                secondary as String or Null, grid as String, status as String, live as Boolean) as Void {
    var w = dc.getWidth();
    var top = sub == null ? 0 : sub.y + sub.height;
    var h = dc.getHeight() - top;
    var y = top + h / 2;
    var gap = centerGap(dc);
    var step = (h / 2 - gap) * 2 / 5;
    var color = setting("color");
    var muted = Graphics.COLOR_LT_GRAY;
    var width = w * 9 / 10;
    if (secondary != null) {
        centered(dc, sub, secondary, y-gap-step*3/2, w*3/4, step, muted);
    }
    centered(dc, sub, primary, y-gap-step/2, width, secondary == null ? step*3/2 : step, color);
    var split = coordinateBreak(grid);
    if (split != null) {
        var row = (h / 2 - gap) * 3 / 10;
        centered(dc, sub, grid.substring(0, split), y+gap+row/2, width, row, live ? color : muted);
        centered(dc, sub, grid.substring(split, grid.length()), y+gap+3*row/2, width*9/10, row, live ? color : muted);
        centered(dc, sub, status, y+gap+5*row/2, w*3/5, row, muted);
        return;
    }
    centered(dc, sub, grid, y+gap+step/2, width, step, live ? color : muted);
    centered(dc, sub, status, y+gap+step*3/2, w*7/10, step*3/4, muted);
}

// Draws a centered line, narrowed on round screens to what fits inside the GPS ring at that height.
function centered(dc as Dc, sub as Graphics.BoundingBox or Null, text as String, y as Number, width as Number,
                  height as Number, color as Number) as Void {
    var w = dc.getWidth();
    if (sub == null && System.getDeviceSettings().screenShape != System.SCREEN_SHAPE_RECTANGLE) {
        var r = w / 2 - w / 40 - 3;
        // Digits fill about two thirds of the font height
        var edge = (y - dc.getHeight() / 2).abs() + height / 3;
        var fit = edge < r ? (2 * Math.sqrt(r * r - edge * edge)).toNumber() : 0;
        if (fit < width) { width = fit; }
    }
    line(dc, text, w / 2, y, width, height, color, false);
}

// GPS quality in 4 steps, one per Position.QUALITY level (the SDK gives no satellite count).
// Filled steps are thick and colored by the current level, empty steps thin.
// Round screens get a ring along the edge, Instinct-style screens a ring inside the subscreen, rectangles a bar at the bottom.
function drawFixBar(dc as Dc, sub as Graphics.BoundingBox or Null, accuracy as Number, searching as Boolean) as Void {
    var w = dc.getWidth();
    var pen = w / 40;
    var colors = [Graphics.COLOR_RED, Graphics.COLOR_ORANGE, Graphics.COLOR_YELLOW, Graphics.COLOR_GREEN];
    var color = colors[accuracy > 0 ? accuracy - 1 : 0];
    // Without a live fix the next step blinks, to show it is still searching
    var lit = accuracy;
    if (searching && Time.now().value() % 2 == 0) {
        lit++;
    }
    var rect = System.getDeviceSettings().screenShape == System.SCREEN_SHAPE_RECTANGLE;
    var x = w / 2;
    var y = dc.getHeight() / 2;
    var r = x;
    if (sub != null) {
        pen = sub.width / 12;
        x = sub.x + sub.width / 2;
        y = sub.y + sub.height / 2;
        r = sub.width / 2;
        rect = false;
    }
    for (var i = 0; i < 4; i++) {
        var on = i < lit;
        var p = on ? pen : (pen / 3 > 1 ? pen / 3 : 1);
        dc.setColor(ink(on ? color : Graphics.COLOR_DK_GRAY), Graphics.COLOR_TRANSPARENT);
        if (rect) {
            dc.fillRectangle(i * w / 4 + pen, dc.getHeight() - p, w / 4 - 2 * pen, p);
        } else {
            dc.setPenWidth(p);
            dc.drawArc(x, y, r - pen / 2 - 1, Graphics.ARC_CLOCKWISE, 85 - i * 90, 5 - i * 90);
        }
    }
    dc.setPenWidth(1);
}

// Space between the two lines, above and below the center
(:nohands)
function centerGap(dc as Dc) as Number {
    return dc.getHeight() / 24;
}

// The Instinct Crossover parks its physical hands horizontally across the center, so leave room for them
(:hands)
function centerGap(dc as Dc) as Number {
    return dc.getHeight() / 8;
}
