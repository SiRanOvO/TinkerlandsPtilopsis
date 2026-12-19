// Inspect the visible greeting and NPC dialogue. Never print the local account number.
function IDT_Fn(_name) {return method(undefined,asset_get_index(_name));}
function IDT_Check(_ok,_label) {
    show_debug_message((_ok ? "QOLPROBE_PASS " : "QOLPROBE_FAIL ")+_label);
    if (!_ok) game_end();
    return _ok;
}
OnModLoad(function(){
    global.IDT={frame:0,tick:0,match:environment_get_variable("PTILOPSIS_ACCOUNT_CASE")=="owner",shot:""};
});
OnModUpdate(function(){
    var _q=global.IDT;
    _q.frame++;
    if (_q.frame==23) {
        var _value=IDT_Fn("net_local_user_id")(), _id=string(_value);
        if (!IDT_Check(typeof(_value)=="int64" && string_length(_id)==17 && string_digits(_id)==_id &&
            !IDT_Fn("net_is_connected")(),"native single-player Steam ID available as int64")) return;
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@"; _load.mainIslandName="@QA_WORLD_SLOT@";
        IDT_Fn("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p) || !MINIMAP.initialized || WORLD.currentRegion!=_p.netRegion) return;
    _q.tick++;
    var _t=_q.tick, _bag=variable_global_get("__INVENTORY");
    _p.inputAllowed=true; _p.canBeDamaged=false;
    if (_t==55) {
        _p.x=1480; _p.y=1752; _p.phyX=_p.x; _p.phyY=_p.y;
        Container.Clear(_bag);
        IDT_Fn("container_item_add_position")(0,0,"TrailCompanion@bell",_bag,1);
    }
    if (_t==125 || _t==126) {
        variable_global_set("__MOUSE_WINDOW_X__",566);
        variable_global_set("__MOUSE_WINDOW_Y__",270);
        variable_global_set("__K_USE_ITEM_PRESSED",_t==125);
        variable_global_set("__K_USE_ITEM",_t==125);
        variable_global_set("__K_USE_ITEM_RELEASED",_t==126);
    }
    var _n=global.TrailCompanion.actor;
    if (_t==185) {
        var _hud=instance_find(asset_get_index("objGUIIngameController"),0);
        var _rows=_hud.chat.data, _messages=[];
        for (var _i=0;_i<array_length(_rows);_i++) {
            var _text=_rows[_i].text;
            if (string_pos("白面鸮：",_text)==1) array_push(_messages,_text);
        }
        var _tag=_q.match ? "matching account" : "different final digit";
        if (!IDT_Check(instance_exists(_n) && array_length(_messages)==1 &&
            string_pos("前莱茵生命数据维护员",_messages[0])>0 && string_pos("命令行",_messages[0])>0,
            _tag+" onboarding "+string(_messages))) return;
        if (!IDT_Check(instance_number(asset_get_index("objArrow"))==0 && _p.hp==_p.hpMax && _p.mp==_p.mpMax,
            _tag+" no attack or cost during entrance")) return;
        _q.shot=_q.match ? "private" : "ordinary";
    }
    if (_t<255) return;
    var _visit=(_t-255) div 100, _phase=(_t-255) mod 100;
    if (_phase==0) {
        _p.x=_n.x; _p.y=_n.y+16; _p.phyX=_p.x; _p.phyY=_p.y;
        _n.interact(_p);
    }
    if (_phase==27) {
        var _d=instance_find(asset_get_index("objGUINPCController"),0);
        var _expected=[_q.match?"您好，术思染":"您好，博士","深度睡眠","种族特性","赫默博士","罗德岛","重构"];
        if (!IDT_Check(instance_exists(_d) && _d.npc==_n && string_pos(_expected[_visit],_d.text)>0 &&
            string_pos("前莱茵生命数据维护员",_d.text)==0 && (_q.match||string_pos("术思染",_d.text)==0),
            "visit "+string(_visit+1)+" "+_d.text)) return;
        _q.shot=(_q.match ? "private-talk-" : "ordinary-talk-")+string(_visit+1);
    }
    if (_phase==42 || _phase==43) variable_global_set("__K_CANCEL_PRESSED",_phase==42);
    if (_t==820) {show_debug_message("QOLPROBE_DONE");game_end();}
});
OnModDrawGUIEnd(function(){
    var _q=global.IDT;
    if (_q.shot!="") {screen_save("@QA_GAME@"+_q.shot+".png");_q.shot="";}
});
