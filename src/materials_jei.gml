// JEI 1.11 closes its inventory overlay during NPC dialogues. Its detail
// renderer can use the live catalog with an independent, read-only view.
function TrailCompanion_HasJEI() {
    if (!variable_global_exists("__JEI_API")) return false;
    var _api=variable_global_get("__JEI_API");
    var _off=variable_global_get("__ML_DISABLED_SCRIPTS__");
    if (is_struct(_off) && variable_struct_exists(_off,"JEI@cs_jei_on_mod_update")) return false;
    var _jei=ModInstance.Find("jei");
    return is_struct(_api) && _api.version==1 && ModInstance.Exists(_jei) &&
        is_callable(JEI_Init) && is_callable(JEI_CatalogCopy) && is_callable(JEI_Select) &&
        is_callable(JEI_Layout) && is_callable(JEI_Hit) && is_callable(JEI_Frame) && is_callable(JEI_Acquisitions) &&
        is_callable(JEI_DrawRecipe) && is_callable(JEI_DrawTooltip) && is_callable(JEI_PanelInk);
}

function TrailCompanion_MaterialInput(_s,_d) {
    var _tip=_s.materials;
    _s.materialHover=-1;
    if (is_undefined(_tip) || !_tip.linked || _s.returningToTalk) return false;
    var _trigger=_s.bookOpen ? 1 : 2;
    if (_s.hover!=_trigger) return false;
    var _x=variable_global_get("__MOUSE_WINDOW_X__"), _y=variable_global_get("__MOUSE_WINDOW_Y__");
    var _inside=TrailCompanion_Hit(_x,_y,[_tip.x,_tip.y,_tip.w,_tip.h]);
    // The diagonal to the last gem crosses the bottom of the book. Keep the
    // card up on that path, but always give a click on Back to the book.
    var _crossing=false;
    if (_s.bookOpen) {
        var _preview=_s.study.preview;
        _crossing=_x>=_preview[0] && _x<_tip.x && _y>=_preview[1] && _y<_tip.y+_tip.h;
    } else {
        _crossing=_x>=_tip.x && _x<_tip.x+_tip.w && _y>=_s.actions.top+_s.actions.h && _y<_tip.y;
    }
    if (_inside) {
        var _row=floor((_y-_tip.y-_tip.rowTop)/_tip.rowHeight);
        if (_row>=0 && _row<array_length(_tip.rows)) _s.materialHover=_row;
    }
    var _press=variable_global_get("__K_MENU_LEFT_CLICK_PRESSED");
    var _up=variable_global_get("__K_MENU_LEFT_CLICK_RELEASED");
    var _cancel=variable_global_get("__K_CANCEL_PRESSED");
    if (_cancel || (!_inside && _s.materialPress<0 && (!_crossing || _press || _up || _s.pressed>=0))) {
        _s.materialPress=-1;
        return false;
    }
    if (_press) _s.materialPress=_s.materialHover;
    if (_up) {
        if (_s.materialPress>=0 && _s.materialPress==_s.materialHover) {
            _s.lookup={item:_tip.rows[_s.materialHover].item.id,view:undefined,closing:false};
            _d.visible=false;
        }
        _s.materialPress=-1;
    }
    _s.pressed=-1;
    TrailCompanion_ClearActions(_s.actions.keys);
    return true;
}

function TrailCompanion_LookupInput(_s,_d) {
    var _query=_s.lookup;
    var _x=variable_global_get("__MOUSE_WINDOW_X__"), _y=variable_global_get("__MOUSE_WINDOW_Y__");
    var _press=variable_global_get("__K_MENU_LEFT_CLICK_PRESSED");
    var _held=variable_global_get("__K_MENU_LEFT_CLICK");
    var _up=variable_global_get("__K_MENU_LEFT_CLICK_RELEASED");
    var _cancel=variable_global_get("__K_CANCEL_PRESSED");
    if (_query.closing && !_press && !_held && !_up && !_cancel &&
        !variable_global_get("__K_INVENTORY_PICKUP_ITEM_PRESSED") && !variable_global_get("__K_INVENTORY_PICKUP_ITEM_RELEASED")) {
        _s.lookup=undefined;
        _d.visible=!_s.bookOpen;
        return;
    }
    TrailCompanion_ClearActions(_s.actions.keys);
    if (_cancel || !TrailCompanion_HasJEI()) _query.closing=true;
    if (_query.closing || is_undefined(_query.view)) return;
    var _view=_query.view;
    var _w=display_get_gui_width(), _h=display_get_gui_height();
    var _layout=TrailCompanion_LookupLayout(_view,_w,_h);
    var _inside=JEI_Hit(_layout.popup,_x,_y);
    if (_press && !_inside) {_query.closing=true;return;}
    var _wheel=mouse_wheel_down()-mouse_wheel_up();
    if (_wheel!=0) TrailCompanion_ClearActions(["__K_SELECT_ITEM_LEFT_PRESSED","__K_SELECT_ITEM_RIGHT_PRESSED"]);
    var _input={x:_x,y:_y,focused:_inside || _view.dragTarget!="",leftPressed:_press,leftDown:_held,
        rightPressed:false,wheel:_wheel};
    JEI_Frame(_view,_input,_w,_h,_layout);
    _query.item=_view.selected;
    if (!_press && !_held && !_up && _wheel==0) _view.paintLayout=_layout;
}

function TrailCompanion_LookupLayout(_view,_w,_h) {
    var _layout=JEI_Layout(_view,_w,_h);
    // A recipe opened in conversation cannot transfer items to a workstation.
    _layout.transfer=[0,0,0,0];
    return _layout;
}

function TrailCompanion_DrawLookup(_s) {
    var _q=_s.lookup;
    if (_q.closing && !TrailCompanion_HasJEI()) return;
    var _jei=ModInstance.Find("jei");
    // Only advance JEI's existing, sliced job while the player is awaiting an answer.
    if ((!_jei.catalogReady || _jei.language!=variable_global_get("__LANG_ENUM")) && is_callable(JEI_BackgroundCatalog)) {
        JEI_BackgroundCatalog(_jei,10000);
    }
    var _ready=_jei.catalogReady && _jei.acquisitionsReady && _jei.language==variable_global_get("__LANG_ENUM");
    var _view=_q.view;
    if (is_undefined(_view) || _view.catalogReady!=_ready || (_ready && _view.searchDocs!=_jei.searchDocs)) {
        _view={};
        JEI_Init(_view);
        if (_ready) JEI_CatalogCopy(_jei,_view);
        _view.open=true;
        _view.catalogReady=_ready;
        JEI_Select(_view,_q.item);
        var _sources=JEI_Acquisitions(_view,_q.item);
        for (var _i=0;_i<array_length(_sources);_i++) variable_struct_set(_view.sourceExpanded,_sources[_i].kind,true);
        _q.view=_view;
    }
    var _layout=_view.paintLayout;
    _view.paintLayout=undefined;
    if (!is_struct(_layout)) _layout=TrailCompanion_LookupLayout(_view,display_get_gui_width(),display_get_gui_height());
    var _muted=make_color_rgb(211,199,226);
    JEI_DrawRecipe(_view,_layout,JEI_PanelInk(),_muted);
    JEI_DrawTooltip(_view,_layout,make_color_rgb(255,235,205),_muted);
}
