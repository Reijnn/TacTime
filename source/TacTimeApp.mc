import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class TacTimeApp extends Application.AppBase {
    private var _view as TacTimeView or Null;

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        var view = new TacTimeView();
        _view = view;
        return [view, new Controls(view)];
    }

    function onSettingsChanged() as Void {
        if (_view != null) { _view.configure(); }
    }

    (:glance)
    function getGlanceView() as [GlanceView] or [GlanceView, GlanceViewDelegate] or Null {
        return [new TacTimeGlanceView()];
    }
}
