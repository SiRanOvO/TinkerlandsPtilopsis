// Inspect the visible greeting and NPC dialogue. Never print the local account number.
function IDT_Fn(_name) {return method(undefined,asset_get_index(_name));}
function IDT_Check(_ok,_label) {
    show_debug_message((_ok ? "QOLPROBE_PASS " : "QOLPROBE_FAIL ")+_label);
    if (!_ok) game_end();
    return _ok;
}
OnModLoad(function(){
    global.IDT={frame:0,tick:0,match:environment_get_variable("PTILOPSIS_ACCOUNT_CASE")=="owner",shot:"",
        regular:0,asides:[0,0,0,0],lastAside:-1};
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
        IDT_Fn("npc_set_amity")(global.TrailCompanion.index,59);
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
    var _visit=(_t-255) div 58, _phase=(_t-255) mod 58;
    if (_visit==31 && _phase==0) {
        if(!IDT_Check(_q.regular==30,"no asides in 30 conversations at 59 amity"))return;
        IDT_Fn("npc_set_amity")(global.TrailCompanion.index,60);
    }
    if (_phase==0) {
        _p.x=_n.x; _p.y=_n.y+16; _p.phyX=_p.x; _p.phyY=_p.y;
        _n.interact(_p);
    }
    if (_phase==27) {
        var _d=instance_find(asset_get_index("objGUINPCController"),0);
        if (!instance_exists(_d)||_d.npc!=_n){IDT_Check(false,"missing dialogue "+string(_visit));return;}
        var _text=_d.text;
        var _original=["深度睡眠","种族特性","赫默博士","罗德岛","重构",_q.match?"您好，术思染":"您好，博士","说话方式"];
        var _extras=["如何叫醒","接着说","三局棋","天气很好"], _extra=-1;
        for(var _i=0;_i<array_length(_extras);_i++)if(string_pos(_extras[_i],_text)>0)_extra=_i;
        if (_extra>=0) {
            if (_visit<=30 || _extra==_q.lastAside || string_pos("术思染",_text)>0) {
                IDT_Check(false,"repeated or personal aside "+_text);return;
            }
            _q.lastAside=_extra;
            _q.asides[_extra]++;
            if (_q.asides[_extra]==1) _q.shot="aside-"+string(_extra);
        } else {
            var _expect=_visit==0 ? _original[5] : _original[_q.regular mod (_visit<=30?6:7)];
            if (string_pos(_expect,_text)<=0||(!_q.match&&string_pos("术思染",_text)>0)) {
                IDT_Check(false,"expected "+_expect+" on visit "+string(_visit+1)+" got "+_text);return;
            }
            if (_visit==0 || _q.regular<5) _q.shot=(_q.match?"private-talk-":"ordinary-talk-")+string(_q.regular+(_visit==0?1:2));
            if (_visit>0)_q.regular++;
        }
        if (_q.shot!="") show_debug_message("TALK "+_q.shot+" "+_text);
    }
    if (_phase==42 || _phase==43) variable_global_set("__K_CANCEL_PRESSED",_phase==42);
    if (_visit==90 && _phase==49) {
        show_debug_message("TALK distribution "+string([_q.match,_q.regular,_q.asides]));
        if (!IDT_Check(_q.regular>=30&&_q.regular<90,"60 high-amity conversations with shared asides and intact original order"))return;
        show_debug_message("QOLPROBE_DONE");game_end();
    }
});
OnModDrawGUIEnd(function(){
    var _q=global.IDT;
    if (_q.shot!="") {screen_save("@QA_GAME@"+_q.shot+".png");_q.shot="";}
});
