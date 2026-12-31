import Toybox.Graphics;
import Toybox.Lang;

(:mono, :glance)
function ink(c as Number) as Number {
    return Graphics.COLOR_WHITE;
}

(:color, :glance)
function ink(c as Number) as Number {
    return setting("night") == 1 ? 0xAA0000 : c;
}

(:glance)
function line(dc as Dc, text as String, x as Number, y as Number, width as Number,
              height as Number, color as Number, glance as Boolean) as Void {
    var fonts = glance ? [Graphics.FONT_GLANCE, Graphics.FONT_SMALL, Graphics.FONT_XTINY]
        : [Graphics.FONT_LARGE, Graphics.FONT_MEDIUM, Graphics.FONT_SMALL, Graphics.FONT_TINY, Graphics.FONT_XTINY];
    var font = Graphics.FONT_XTINY;
    for (var i = 0; i < fonts.size(); i++) {
        if (dc.getFontHeight(fonts[i]) <= height && dc.getTextWidthInPixels(text, fonts[i]) <= width) {
            font = fonts[i];
            break;
        }
    }
    dc.setColor(ink(color), Graphics.COLOR_TRANSPARENT);
    dc.drawText(x, y, font, text, Graphics.TEXT_JUSTIFY_VCENTER |
        (glance ? Graphics.TEXT_JUSTIFY_LEFT : Graphics.TEXT_JUSTIFY_CENTER));
}
