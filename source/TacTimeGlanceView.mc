import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Position;
import Toybox.Time;
import Toybox.WatchUi;

(:glance)
class TacTimeGlanceView extends WatchUi.GlanceView {
    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        var h = dc.getHeight() / 2;
        var w = dc.getWidth();
        var now = Time.now();
        var color = setting("color");
        line(dc, dtg(now, setting("show") == 0), w/10, h/2, w*9/10, h, color, true);
        var info = Position.getInfo();
        var age = fixAge(info.when, now.value());
        var q = quality(info.accuracy, valid(info.position), age);
        var text = "NO FIX";
        if (q > 0) {
            var grid = info.position.toGeoString(Position.GEO_MGRS);
            text = formatMgrs(grid, setting("precision"));
            if (q == 1) {
                text = "~" + text;
                var suffix = " " + ageText(age);
                if (setting("age") == 1 && dc.getTextWidthInPixels(text + suffix, Graphics.FONT_GLANCE) <= w) {
                    text += suffix;
                }
            }
        }
        line(dc, text, 0, 3*h/2, w, h, q < 2 ? Graphics.COLOR_LT_GRAY : color, true);
    }
}
