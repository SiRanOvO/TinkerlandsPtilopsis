function OQ_Native(_name) { return method(undefined,asset_get_index(_name)); }
function OQ_Check(_ok,_label) {
    show_debug_message((_ok?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+_label);
    if (!_ok) game_end();
    return _ok;
}
OnModLoad(function(){global.OQ={frame:0,tick:0,shot:""};});
function OQ_Click(_t) {
    if (_t<405 || _t>442) return;
    var _x=_t<=416 ? 522 : 432;
    variable_global_set("__MOUSE_WINDOW_X__",_x);
    variable_global_set("__MOUSE_WINDOW_Y__",274);
    variable_global_set("__K_MENU_LEFT_CLICK_PRESSED",_t==405 || _t==430);
    variable_global_set("__K_MENU_LEFT_CLICK",(_t>=405 && _t<408) || (_t>=430 && _t<433));
    variable_global_set("__K_MENU_LEFT_CLICK_RELEASED",_t==408 || _t==433);
}
OnModDraw(function() {OQ_Click(global.OQ.tick);});
OnModUpdate(function(){
    var _q=global.OQ;
    _q.frame++;
    if (_q.frame==25) {
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@"; _load.mainIslandName="@QA_WORLD_SLOT@";
        OQ_Native("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p) || !MINIMAP.initialized || _p.netRegion!=WORLD.currentRegion) return;
    _q.tick++;
    var _t=_q.tick;
    if (_t<50) return;
    var _bag=variable_global_get("__INVENTORY");
    _p.inputAllowed=true;
    if (_t==50) {
        Container.Clear(_bag);
        OQ_Native("container_item_add_position")(0,0,"TrailCompanion@bell",_bag,1);
    }
    if (_t==115 || _t==116) {
        variable_global_set("__MOUSE_WINDOW_X__",566);
        variable_global_set("__MOUSE_WINDOW_Y__",270);
        variable_global_set("__K_USE_ITEM_PRESSED",_t==115);
        variable_global_set("__K_USE_ITEM",_t==115);
        variable_global_set("__K_USE_ITEM_RELEASED",_t==116);
    }
    var _a=global.TrailCompanion.actor;
    if (_t==188) {
        if (!OQ_Check(instance_exists(_a),"book opens and visitor appears")) return;
        _p.x=_a.x; _p.y=_a.y+16; _p.phyX=_p.x; _p.phyY=_p.y;
    }
    if (_t==205) _a.interact(_p);
    if (_t==235) _q.shot="zh-960";
    if (_t==250) window_set_size(1280,720);
    if (_t==266) _q.shot="zh-1280";
    if (_t==280) OQ_Native("change_language")(0);
    if (_t==306) _q.shot="en-1280";
    if (_t==306 || _t==375) {
        var _native=instance_find(asset_get_index("objGUINPCController"),0);
        if (!OQ_Check(instance_exists(_native) && _native.options[0][0]==(_t==306?"Gift":"赠送"),
            "the visible gift button follows the live dialogue language "+string(_t))) return;
    }
    if (_t==320) window_set_size(800,600);
    if (_t==343) _q.shot="en-800";
    if (_t==350) OQ_Native("change_language")(7);
    if (_t==375) _q.shot="hant-800";
    if (_t==392) {
        var _d=instance_find(asset_get_index("objGUINPCController"),0);
        if (!OQ_Check(instance_exists(_d) && _d.npc==_a && _a.name=="白面鸮","same dialogue after language and size changes")) return;
    }
    if (_t==394) {
        var _hud=instance_find(asset_get_index("objGUIIngameController"),0);
        var _other=variable_struct_get(_hud.chat,"write");
        _other("Other message",c_white);
    }
    OQ_Click(_t);
    if (_t==416 || _t==442) {
        var _menu=instance_find(asset_get_index("objGUINPCController"),0);
        var _quiet=string_pos("治疗模式",_menu.text)>0;
        if (!OQ_Check(_quiet==(_t==416),"change tactics on resized dialogue "+string(_t))) return;
    }
    if (_t==450) {
        variable_global_set("__K_CANCEL_PRESSED",true);
    }
    if (_t==495) {
        var _hud=instance_find(asset_get_index("objGUIIngameController"),0);
        var _rows=_hud.chat.data, _other=0, _hold=0, _guard=0;
        for (var _i=0;_i<array_length(_rows);_i++) {
            if (_rows[_i].text=="Other message" && _rows[_i].color==c_white) _other++;
            if (string_pos("治疗模式",_rows[_i].text)>0) _hold++;
            if (string_pos("战术支援系统上线",_rows[_i].text)>0) _guard++;
        }
        if (!OQ_Check(_other==1 && _hold==0 && _guard==0,"orders do not echo in chat and unrelated messages stay intact")) return;
        if (!OQ_Check(!instance_exists(asset_get_index("objGUINPCController")),"dialogue closes after returning to guard")) return;
        _p.x=1480; _p.y=1752; _p.phyX=_p.x; _p.phyY=_p.y;
    }
    if (_t==548) {
        _q.toad=OQ_Native("create_mob")(_p.x+76,_p.y,1);
        _q.toad.aiUpdateEnabled=false;
        _q.toad.canMove=false;
        _q.hp=_q.toad.hp;
    }
    if (_t==650) {
        if (!OQ_Check(instance_exists(_q.toad) && _q.toad.hp<_q.hp,"resuming guard restores attacks")) return;
        show_debug_message("QOLPROBE_DONE"); game_end();
    }
});
OnModDrawGUIEnd(function(){
    var _q=global.OQ;
    if (_q.shot=="") return;
    var _d=instance_find(asset_get_index("objGUINPCController"),0);
    show_debug_message("ORDERS "+string([_q.shot,display_get_gui_width(),display_get_gui_height(),GUI_SCALE,_d.text]));
    screen_save("@QA_GAME@"+_q.shot+".png");
    _q.shot="";
});
