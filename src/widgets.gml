// Generated from SiRanLib/src/ui.gml. Native actions are selected by the caller.
function TrailCompanion_Chinese() {
    var _language = variable_global_get("__ALL_LANGS__")[variable_global_get("__LANG_ENUM")];
    return (_language == "chinese_simplified" || _language == "chinese_traditional");
}

// Half-open bounds keep adjacent slots from sharing the same click.
function TrailCompanion_Hit(_x, _y, _r) {
    return _x >= _r[0] && _x < _r[0] + _r[2] && _y >= _r[1] && _y < _r[1] + _r[3];
}

function TrailCompanion_ClearActions(_keys) {
    for (var _i = 0; _i < array_length(_keys); _i++) {
        if (variable_global_exists(_keys[_i])) variable_global_set(_keys[_i], false);
    }
}

// SiRanLib. One pointer state per panel. All rectangles use [x, y, width, height].
function TrailCompanion_UIPointer() {
    return {mx: 0, my: 0, left: false, right: false, press: false, wheel: 0,
        drag: "", closing: false, dx: 0, dy: 0};
}

// Call before handling controls. False means the caller can hide the panel now.
function TrailCompanion_UIBegin(_u, _bounds, _x, _y, _press, _active, _rightPress, _rightActive, _wheel) {
    _u.mx = _x; _u.my = _y;
    var _inside = TrailCompanion_Hit(_x, _y, _bounds);
    _u.left = _active && (_press ? _inside : _u.left);
    _u.right = _rightActive && (_rightPress ? _inside : _u.right);
    if (!_u.left || _press) _u.drag = "";
    if (_u.left) TrailCompanion_ClearActions(["__K_USE_ITEM", "__K_USE_ITEM_PRESSED", "__K_USE_ITEM_RELEASED",
        "__K_MENU_LEFT_CLICK", "__K_MENU_LEFT_CLICK_PRESSED", "__K_MENU_LEFT_CLICK_RELEASED",
        "__K_INVENTORY_PICKUP_ITEM_PRESSED", "__K_INVENTORY_PICKUP_ITEM_RELEASED"]);
    if (_u.right) TrailCompanion_ClearActions(["__K_USE_ITEM_ALT", "__K_USE_ITEM_ALT_PRESSED", "__K_USE_ITEM_ALT_RELEASED",
        "__K_MENU_RIGHT_CLICK", "__K_MENU_RIGHT_CLICK_PRESSED", "__K_MENU_RIGHT_CLICK_RELEASED", "__K_INVENTORY_DROP_ITEM_PRESSED"]);
    if (_inside && _wheel != 0) TrailCompanion_ClearActions(["__K_SELECT_ITEM_LEFT_PRESSED", "__K_SELECT_ITEM_RIGHT_PRESSED"]);
    _u.press = !_u.closing && _u.left && _press;
    _u.wheel = (!_u.closing && _inside && _u.drag == "") ? _wheel : 0;
    if (_u.closing && !_u.left && !_u.right) { _u.closing = false; return false; }
    return true;
}

function TrailCompanion_UIMouse(_u, _bounds) {
    var _l = mouse_check_button_pressed(mb_left), _r = mouse_check_button_pressed(mb_right);
    return TrailCompanion_UIBegin(_u, _bounds, device_mouse_x_to_gui(0), device_mouse_y_to_gui(0),
        _l, _l || mouse_check_button(mb_left) || mouse_check_button_released(mb_left),
        _r, _r || mouse_check_button(mb_right) || mouse_check_button_released(mb_right),
        mouse_wheel_down() - mouse_wheel_up());
}

// Visit topmost controls first. A disabled control still consumes the press.
function TrailCompanion_UIClick(_u, _rect, _enabled = true) {
    if (!_u.press || !TrailCompanion_Hit(_u.mx, _u.my, _rect)) return false;
    _u.press = false;
    return _enabled;
}

function TrailCompanion_UIDragWindow(_u, _panel, _title, _width, _height) {
    if (TrailCompanion_UIClick(_u, _title)) {
        _u.drag = "window"; _u.dx = _u.mx - _panel.x; _u.dy = _u.my - _panel.y;
    }
    if (_u.drag == "window") { _panel.x = _u.mx - _u.dx; _panel.y = _u.my - _u.dy; }
    _panel.x = clamp(_panel.x, 0, max(0, _width - _panel.w));
    _panel.y = clamp(_panel.y, 0, max(0, _height - _panel.h));
}

function TrailCompanion_UITipRect(_x, _y, _w, _h, _width, _height, _gap) {
    var _tx = _x + _gap, _ty = _y + _gap;
    if (_tx + _w > _width) _tx = _x - _gap - _w;
    if (_ty + _h > _height) _ty = _y - _gap - _h;
    _w = min(_w, _width); _h = min(_h, _height);
    return [clamp(_tx, 0, _width - _w), clamp(_ty, 0, _height - _h), _w, _h];
}

function TrailCompanion_UIFill(_rect, _colour) {
    var _old = draw_get_color(), _alpha = draw_get_alpha();
    draw_set_alpha(1); draw_set_color(_colour);
    draw_rectangle(_rect[0], _rect[1], _rect[0] + _rect[2], _rect[1] + _rect[3], false);
    draw_set_color(_old); draw_set_alpha(_alpha);
}

function TrailCompanion_UIButton(_u, _rect, _label, _scale, _enabled = true) {
    var _hot = _enabled && _u.drag == "" && TrailCompanion_Hit(_u.mx, _u.my, _rect);
    var _gold = make_color_rgb(245, 207, 138), _edge = _hot ? _gold : make_color_rgb(128, 105, 146);
    TrailCompanion_UIFill(_rect, _edge);
    TrailCompanion_UIFill([_rect[0]+1, _rect[1]+1, _rect[2]-2, _rect[3]-2],
        _hot ? make_color_rgb(99, 76, 111) : make_color_rgb(58, 46, 78));
    var _ink = _enabled ? (_hot ? _gold : c_white) : make_color_rgb(150, 136, 162);
    GUI.DrawText(_rect[0]+_rect[2]/2, _rect[1]+_rect[3]/2, _label, 5, _ink, 1, _scale);
}

// The view includes the track. Counts are in rows, so a partial last row is reachable.
function TrailCompanion_UIList(_id, _visible, _barWidth) {
    return {id: _id, visible: _visible, bar: _barWidth, first: 0, hovered: -1,
        track: undefined, thumb: undefined, hot: false};
}

function TrailCompanion_UIScroll(_u, _list, _view, _count) {
    var _limit = max(0, _count - _list.visible), _h = _view[3], _bar = _list.bar;
    var _over = TrailCompanion_Hit(_u.mx, _u.my, _view), _id = "scroll:" + _list.id;
    _list.hovered = -1;
    if (_limit == 0) {
        _list.first = 0; _list.thumb = undefined; _list.track = undefined; _list.hot = false;
        if (_u.drag == _id) _u.drag = "";
    } else {
        if (_over) { _list.first += _u.wheel; _u.wheel = 0; }
        _list.first = clamp(_list.first, 0, _limit);
        var _x = _view[0] + _view[2] - _bar, _y = _view[1];
        var _height = max(min(_bar * 2, _h / 2), _h * _list.visible / _count);
        var _travel = _h - _height;
        var _top = _y + _travel * _list.first / _limit;
        _list.track = [_x, _y, _bar, _h];
        if (TrailCompanion_UIClick(_u, _list.track)) {
            _u.drag = _id;
            _u.dy = _u.my >= _top && _u.my < _top + _height ? _u.my - _top : _height / 2;
        }
        if (_u.drag == _id) {
            _list.first = round(clamp((_u.my - _y - _u.dy) / _travel, 0, 1) * _limit);
            _top = _y + _travel * _list.first / _limit;
        }
        _list.thumb = [_x, _top, _bar, _height];
        _list.hot = _u.drag == _id || (_u.drag == "" && TrailCompanion_Hit(_u.mx, _u.my, _list.track));
        if (_u.mx >= _x) return -1;
    }
    if (!_over || _u.drag != "") return -1;
    var _row = _list.first + floor((_u.my - _view[1]) * _list.visible / _h);
    if (_row >= _count) return -1;
    _list.hovered = _row;
    return TrailCompanion_UIClick(_u, _view) ? _row : -1;
}

function TrailCompanion_UIDrawScroll(_list) {
    if (is_undefined(_list.thumb)) return;
    TrailCompanion_UIFill(_list.track, make_color_rgb(42, 32, 54));
    TrailCompanion_UIFill(_list.thumb, _list.hot ? make_color_rgb(245, 207, 138) : make_color_rgb(156, 132, 174));
}

// Per-mod preferences. IDs are stable across translation and list reordering.
function TrailCompanion_Option(_key, _english, _chinese, _default = false) {
    return {key:_key, labels:[_english, _chinese], initial:_default, value:_default};
}

function TrailCompanion_ReadSettings(_panel, _options) {
    ini_open("TrailCompanion.ini");
    _panel.anchorX = clamp(ini_read_real("window", "x", 0.5), 0, 1);
    _panel.anchorY = clamp(ini_read_real("window", "y", 0.5), 0, 1);
    for (var _i = 0; _i < array_length(_options); _i++) {
        var _o = _options[_i];
        _o.value = ini_read_real("options", _o.key, _o.initial ? 1 : 0) != 0;
    }
    ini_close();
}

function TrailCompanion_PlacePanel(_panel, _gw, _gh) {
    _panel.x = round(max(0, _gw - _panel.w) * _panel.anchorX);
    _panel.y = round(max(0, _gh - _panel.h) * _panel.anchorY);
}

function TrailCompanion_WriteSettings(_panel, _options) {
    var _dx = display_get_gui_width() - _panel.w, _dy = display_get_gui_height() - _panel.h;
    if (_dx > 0) _panel.anchorX = clamp(_panel.x / _dx, 0, 1);
    if (_dy > 0) _panel.anchorY = clamp(_panel.y / _dy, 0, 1);
    ini_open("TrailCompanion.ini");
    ini_write_real("window", "x", _panel.anchorX);
    ini_write_real("window", "y", _panel.anchorY);
    if (variable_struct_exists(_panel, "shortcut")) ini_write_real("keyboard", "panel", _panel.shortcut);
    for (var _i = 0; _i < array_length(_options); _i++) {
        var _o = _options[_i];
        ini_write_real("options", _o.key, _o.value ? 1 : 0);
    }
    ini_close();
}

function TrailCompanion_ResetSettings(_panel, _options) {
    for (var _i = 0; _i < array_length(_options); _i++) _options[_i].value = _options[_i].initial;
    _panel.x = round(max(0, display_get_gui_width() - _panel.w) / 2);
    _panel.y = round(max(0, display_get_gui_height() - _panel.h) / 2);
}

function TrailCompanion_UIDrawSwitch(_x, _y, _z, _on) {
    var _bg = _on ? make_color_rgb(62, 132, 118) : make_color_rgb(84, 69, 101);
    var _fg = _on ? make_color_rgb(158, 248, 209) : make_color_rgb(187, 170, 201);
    TrailCompanion_UIFill([_x, _y, 24*_z, 12*_z], _bg);
    TrailCompanion_UIFill([_x+(_on ? 14 : 2)*_z, _y+2*_z, 8*_z, 8*_z], _fg);
}

// One native editor at a time. Filter results are source indices, never row copies.
function TrailCompanion_Search() {
    return {query:"", editor:noone, wait:false, previous:undefined, language:-1,
        matches:[], readings:{}, label:undefined, measure:method(undefined,asset_get_index("scribble")),
        textScale:method(undefined,asset_get_index("draw_get_text_scale"))};
}

function TrailCompanion_FocusSearch(_s) {
    if (instance_exists(objGUITextInput)) return;
    variable_global_set("__TrailCompanion_SearchOwner", _s);
    create_text_input(_s.query, function(_data) {
        var _owner = variable_global_get("__TrailCompanion_SearchOwner");
        _owner.query = _data.text;
        _owner.editor = noone;
        _owner.wait = true;
        variable_global_set("__TrailCompanion_SearchOwner", undefined);
    });
    _s.editor = instance_find(objGUITextInput, 0);
    if (instance_exists(_s.editor)) {
        _s.editor.visible = false;
        _s.editor.maxLength = 64;
    }
}

function TrailCompanion_BlurSearch(_s) {
    if (!instance_exists(_s.editor)) return;
    _s.query = _s.editor.text;
    instance_destroy(_s.editor);
    _s.editor = noone;
    _s.wait = true;
    variable_global_set("__TrailCompanion_SearchOwner", undefined);
}

// Return true while clicks and keys belong to the editor. Clicking outside the
// panel ends editing without consuming a press owned by a different window.
function TrailCompanion_UISearch(_s, _u, _r, _outsidePress, _escape) {
    var _editing = instance_exists(_s.editor);
    if ((_editing || _s.wait) && _escape) TrailCompanion_ClearActions(["__K_PAUSE_PRESSED"]);
    if (_s.wait) {
        if (!_u.left && !_u.right && !_escape && !keyboard_check(vk_enter) && !keyboard_check_released(vk_enter)) _s.wait = false;
        return true;
    }
    if (_editing) _s.query = _s.editor.text;
    if (TrailCompanion_UIClick(_u, _r)) {
        if (_s.query != "" && _u.mx >= _r[0]+_r[2]-_r[3]) {
            if (_editing) TrailCompanion_BlurSearch(_s);
            _s.query = "";
        } else if (!_editing) TrailCompanion_FocusSearch(_s);
        return true;
    }
    if (!_editing) return false;
    var _ime = variable_global_exists("__IME_TYPING") && variable_global_get("__IME_TYPING");
    if (_outsidePress || _u.press || (_escape && !_ime)) TrailCompanion_BlurSearch(_s);
    return _ime || _escape || _outsidePress;
}

function TrailCompanion_Filter(_s, _list, _options, _language) {
    if (_s.previous == _s.query && _s.language == _language) return _s.matches;
    _s.previous = _s.query; _s.language = _language; _list.first = 0;
    var _needle = string_lower(string_trim(_s.query)), _letters = "", _rows = [];
    if (_language == 1 && string_byte_length(_needle) == string_length(_needle))
        _letters = string_replace_all(_needle, " ", "");
    for (var _i = 0; _i < array_length(_options); _i++) {
        var _label = _options[_i].labels[_language];
        if (_needle == "" || string_pos(_needle, string_lower(_label)) > 0) {
            array_push(_rows, _i);
        } else if (_letters != "") {
            var _reading = variable_struct_get(_s.readings, _label);
            if (is_undefined(_reading)) {
                _reading = "";
                variable_struct_set(_s.readings, _label, _reading);
            }
            if (string_pos(_letters, _reading) > 0) array_push(_rows, _i);
        }
    }
    _s.matches = _rows;
    return _rows;
}

function TrailCompanion_SearchWidth(_s, _text, _font) {
    var _line = _s.measure("[" + _font + "]" + _text);
    _line.starting_format(_font, c_white);
    return _line.get_width();
}

function TrailCompanion_SearchLabel(_s, _hint, _editing, _width, _scale) {
    var _fonts = variable_global_get("__FONTS"), _last = _s.label;
    var _unit = _s.textScale(_scale), _locale = variable_global_get("__LANG_ENUM");
    if (is_struct(_last) && _last.query == _s.query && _last.hint == _hint && _last.locale == _locale
        && _last.editing == _editing && _last.width == _width && _last.scale == _unit && _last.font == _fonts.normal) return _last.text;
    var _text = _s.query == "" && !_editing ? _hint : _s.query;
    _text = string_replace_all(string_replace_all(_text, "[", "［"), "]", "］");
    if (_editing) _text += "|";
    if (string_byte_length(_text) != string_length(_text)) {
        var _ensure = method(undefined, asset_get_index("font_ttf_ensure"));
        _ensure(_text, _fonts.normalString);
    }
    // Keep the end that is being typed visible. Measure only on text or layout changes.
    if (TrailCompanion_SearchWidth(_s, _text, _fonts.normalString) * _unit > _width) {
        var _n = string_length(_text), _low = 0, _high = _n;
        while (_low < _high) {
            var _mid = ceil((_low + _high) / 2);
            var _suffix = "..." + string_copy(_text, _n - _mid + 1, _mid);
            if (TrailCompanion_SearchWidth(_s, _suffix, _fonts.normalString) * _unit <= _width) _low = _mid;
            else _high = _mid - 1;
        }
        _text = "..." + string_copy(_text, _n - _low + 1, _low);
    }
    _s.label = {query:_s.query, hint:_hint, locale:_locale, editing:_editing, width:_width, scale:_unit, font:_fonts.normal, text:_text};
    return _text;
}

function TrailCompanion_UIDrawSearch(_s, _r, _hint, _z) {
    var _editing = instance_exists(_s.editor), _mid = _r[1]+_r[3]/2;
    var _muted = make_color_rgb(193, 176, 206), _gold = make_color_rgb(251, 209, 137);
    var _label = TrailCompanion_SearchLabel(_s, _hint, _editing, _r[2]-_r[3]-12*_z, 1.17*_z);
    TrailCompanion_UIFill(_r, _editing ? _gold : make_color_rgb(116, 94, 135));
    TrailCompanion_UIFill([_r[0]+1,_r[1]+1,_r[2]-2,_r[3]-2], make_color_rgb(39, 29, 52));
    GUI.DrawText(_r[0]+9*_z, _mid, _label, 4, _s.query == "" && !_editing ? _muted : c_white, 1, 1.17*_z);
    if (_s.query != "") GUI.DrawText(_r[0]+_r[2]-_r[3]/2, _mid, "x", 5, _muted, 1, 1.18*_z);
}
