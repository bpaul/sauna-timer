// ABOUTME: The screen the app opens on: Start, then sauna minutes, cool-down minutes and rounds.
// ABOUTME: Start begins the session on the timer screen; a setting opens a number picker and stores its value.

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class SetupMenu extends WatchUi.Menu2 {

    public function initialize() {
        Menu2.initialize({:title=>Rez.Strings.SetupTitle});
        addItem(new WatchUi.MenuItem(Rez.Strings.Start, null, :start, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.SaunaItem, valueText(Settings.SAUNA_MINUTES), Settings.SAUNA_MINUTES, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.CoolItem, valueText(Settings.COOL_MINUTES), Settings.COOL_MINUTES, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.RoundsItem, valueText(Settings.ROUNDS), Settings.ROUNDS, null));
    }

    //! How a setting's stored value reads under its menu label, such as "15 min" or "Off".
    public function valueText(key as String) as String {
        var value = Settings.get(key);
        if (key.equals(Settings.ROUNDS)) {
            return value.toString();
        }
        if (value == 0) {
            return WatchUi.loadResource(Rez.Strings.Off) as String;
        }
        return value + " " + (WatchUi.loadResource(Rez.Strings.Minutes) as String);
    }
}

class SetupMenuDelegate extends WatchUi.Menu2InputDelegate {

    private var _controller as SaunaController;
    private var _menu as SetupMenu;

    public function initialize(controller as SaunaController, menu as SetupMenu) {
        Menu2InputDelegate.initialize();
        _controller = controller;
        _menu = menu;
    }

    public function onSelect(item as MenuItem) as Void {
        if (item.getId() == :start) {
            _controller.toggle();
            WatchUi.switchToView(new SaunaView(_controller), new SaunaDelegate(_controller), WatchUi.SLIDE_LEFT);
            return;
        }
        var key = item.getId() as String;
        var picker = new NumberPicker(item.getLabel(), Settings.minimum(key), Settings.maximum(key), Settings.get(key));
        WatchUi.pushView(picker, new NumberPickerDelegate(_controller, item, _menu), WatchUi.SLIDE_LEFT);
    }

    public function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}

class NumberPicker extends WatchUi.Picker {

    public function initialize(title as String, first as Number, last as Number, current as Number) {
        var factory = new NumberFactory(first, last);
        Picker.initialize({
            :title=>new WatchUi.Text({:text=>title, :color=>Graphics.COLOR_WHITE, :font=>Graphics.FONT_SMALL,
                :locX=>WatchUi.LAYOUT_HALIGN_CENTER, :locY=>WatchUi.LAYOUT_VALIGN_BOTTOM}),
            :pattern=>[factory],
            :defaults=>[factory.getIndex(current)]
        });
    }

    public function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        Picker.onUpdate(dc);
    }
}

class NumberPickerDelegate extends WatchUi.PickerDelegate {

    private var _controller as SaunaController;
    private var _item as MenuItem;
    private var _menu as SetupMenu;

    public function initialize(controller as SaunaController, item as MenuItem, menu as SetupMenu) {
        PickerDelegate.initialize();
        _controller = controller;
        _item = item;
        _menu = menu;
    }

    public function onAccept(values as Array) as Boolean {
        var key = _item.getId() as String;
        Settings.set(key, values[0] as Number);
        _item.setSubLabel(_menu.valueText(key));
        _controller.reloadSettings();
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }

    public function onCancel() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}

//! The whole numbers from first to last, one per picker position.
class NumberFactory extends WatchUi.PickerFactory {

    private var _first as Number;
    private var _last as Number;

    public function initialize(first as Number, last as Number) {
        PickerFactory.initialize();
        _first = first;
        _last = last;
    }

    public function getIndex(value as Number) as Number {
        return value - _first;
    }

    public function getSize() as Number {
        return _last - _first + 1;
    }

    public function getValue(index as Number) as Object? {
        return _first + index;
    }

    public function getDrawable(index as Number, selected as Boolean) as Drawable? {
        return new WatchUi.Text({:text=>(_first + index).toString(), :color=>Graphics.COLOR_WHITE,
            :font=>Graphics.FONT_NUMBER_MEDIUM, :locX=>WatchUi.LAYOUT_HALIGN_CENTER, :locY=>WatchUi.LAYOUT_VALIGN_CENTER});
    }
}
