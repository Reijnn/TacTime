import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Position;
import Toybox.Time;
import Toybox.WatchUi;

function history() as Array {
    var saved = Storage.getValue("points");
    return saved instanceof Array ? saved : [];
}

class Controls extends BehaviorDelegate {
    private var _view as TacTimeView;

    function initialize(view as TacTimeView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() as Boolean { return onMenu(); }

    function onNextPage() as Boolean {
        Properties.setValue("show", (setting("show") + 1) % 3);
        WatchUi.requestUpdate();
        return true;
    }

    function onTap(event as ClickEvent) as Boolean {
        return onMenu();
    }

    function onMenu() as Boolean {
        var menu = new Menu2({:title => "TacTime"});
        var info = _view.current;
        var point = null;
        if (info != null && info.accuracy > 0 && valid(info.position)) {
            var stamp = info.when;
            var grid = coordinates(info.position, setting("format"), setting("precision"));
            var label = stamp == null ? "Time unknown" : dtg(stamp, false);
            point = [label, grid];
            menu.addItem(new MenuItem("Save position", label, :save, null));
        }
        menu.addItem(new MenuItem("Saved positions", history().size().toString(), :saved, null));
        var opts = options();
        for (var i = 0; i < opts.size(); i++) {
            var opt = opts[i];
            var index = opt[2].indexOf(setting(opt[0]));
            menu.addItem(new MenuItem(opt[1], opt[3][index], i, null));
        }
        WatchUi.pushView(menu, new Actions(point), WatchUi.SLIDE_UP);
        return true;
    }
}

class Actions extends Menu2InputDelegate {
    private var _point as Array or Null;

    function initialize(point as Array or Null) {
        Menu2InputDelegate.initialize();
        _point = point;
    }

    function onSelect(item as MenuItem) as Void {
        var id = item.getId();
        if (id == :save && _point != null) {
            var points = history();
            if (points.size() >= 10) { points = points.slice(1, null); }
            points.add(_point);
            Storage.setValue("points", points);

            WatchUi.switchToView(new SavedView(_point), new BehaviorDelegate(), WatchUi.SLIDE_UP);
        } else if (id == :saved) {
            var entries = history();
            var menu = new Menu2({:title => "Saved"});
            if (entries.size() == 0) { menu.addItem(new MenuItem("No positions", null, null, null)); }
            for (var i = entries.size()-1; i >= 0; i--) {
                menu.addItem(new MenuItem(entries[i][0], entries[i][1], i, null));
            }
            WatchUi.pushView(menu, new Choices(null), WatchUi.SLIDE_UP);
        } else if (id instanceof Number) {
            var opt = options()[id];
            var choices = new Menu2({:title => opt[1]});
            for (var j = 0; j < opt[2].size(); j++) {
                choices.addItem(new MenuItem(opt[3][j], null, opt[2][j], null));
            }
            choices.setFocus(opt[2].indexOf(setting(opt[0])));
            WatchUi.pushView(choices, new Choices(opt[0]), WatchUi.SLIDE_UP);
        }
    }
}

class Choices extends Menu2InputDelegate {
    private var _key as String or Null;

    function initialize(key as String or Null) {
        Menu2InputDelegate.initialize();
        _key = key;
    }

    function onSelect(item as MenuItem) as Void {
        var id = item.getId();
        if (!(id instanceof Number)) { return; }
        if (_key == null) {
            WatchUi.pushView(new SavedView(history()[id]), new BehaviorDelegate(), WatchUi.SLIDE_UP);
        } else {
            Properties.setValue(_key, id);
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        }
    }
}

class SavedView extends View {
    private var _point as Array;

    function initialize(point as Array) {
        View.initialize();
        _point = point;
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        var sub = (WatchUi has :getSubscreen) ? WatchUi.getSubscreen() : null;
        render(dc, sub, _point[0], null, _point[1], "SAVED", false);
    }
}
