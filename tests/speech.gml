// Drive the hotbar, actual enemies, time and language. Read what the native chat retained.
function TS_Fn(_key) {return method(undefined,asset_get_index(_key));}
function TS_Check(_ok,_label) {
    show_debug_message((_ok ? "QOLPROBE_PASS " : "QOLPROBE_FAIL ")+_label);
    if (!_ok) game_end();
    return _ok;
}
function TS_Chat(_part) {
    var _hud=instance_find(asset_get_index("objGUIIngameController"),0);
    var _rows=_hud.chat.data, _found=0;
    for (var _i=0;_i<array_length(_rows);_i++) {
        var _line=_rows[_i].text;
        if ((string_pos("白面鸮：",_line)==1 || string_pos("Ptilopsis: ",_line)==1) &&
             string_pos(_part,_line)>0) _found++;
    }
    return _found;
}
function TS_Count(_part) {
    var _log=global.TS.messages, _found=0;
    for (var _i=0;_i<array_length(_log);_i++) if (string_pos(_part,_log[_i])>0) _found++;
    return _found;
}
function TS_Aside() {
    return TS_Chat("如何叫醒")+TS_Chat("接着说")+TS_Chat("三局棋")+TS_Chat("哪一行");
}
function TS_Record(_q) {
    var _hud=instance_find(asset_get_index("objGUIIngameController"),0);
    var _rows=_hud.chat.data;
    if (array_length(_rows)==0) return;
    var _last=_rows[array_length(_rows)-1];
    if (_q.latest==_last) return;
    _q.latest=_last;
    if (string_pos("白面鸮：",_last.text)==1 || string_pos("Ptilopsis: ",_last.text)==1)
        array_push(_q.messages,_last.text);
}
function TS_Ring(_press) {
    variable_global_set("__MOUSE_WINDOW_X__",566);
    variable_global_set("__MOUSE_WINDOW_Y__",270);
    variable_global_set("__K_USE_ITEM_PRESSED",_press);
    variable_global_set("__K_USE_ITEM",_press);
    variable_global_set("__K_USE_ITEM_RELEASED",!_press);
}
OnModLoad(function(){global.TS={frame:0,tick:0,shot:"",hits:0,messages:[],latest:undefined};});
OnModUpdate(function(){
    var _q=global.TS; _q.frame++;
    if (_q.frame==24) {
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@"; _load.mainIslandName="@QA_WORLD_SLOT@";
        TS_Fn("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p) || !MINIMAP.initialized || _p.netRegion!=WORLD.currentRegion) return;
    _q.tick++;
    var _t=_q.tick;
    if (_t<50) return;
    TS_Record(_q);
    _p.inputAllowed=true;
    _p.canBeDamaged=false;
    if (_t==50) {
        TS_Fn("npc_set_amity")(global.TrailCompanion.index,60);
        var _bag=variable_global_get("__INVENTORY");
        Container.Clear(_bag);
        TS_Fn("container_item_add_position")(0,0,"TrailCompanion@bell",_bag,1);
        _p.x=1480; _p.y=1752; _p.phyX=_p.x; _p.phyY=_p.y;
    }
    if (_t==110 || _t==111 || _t==1010 || _t==1011 || _t==1105 || _t==1106 || _t==1200 || _t==1201 ||
        _t==1320 || _t==1321) TS_Ring(_t==110 || _t==1010 || _t==1105 || _t==1200 || _t==1320);
    if (_t==205) {
        if (!TS_Check(TS_Chat("白面鸮：")==1 && TS_Chat("数据维护员")==1,"one greeting after using the manual")) return;
        _q.shot="summon";
    }
    if (_t==255) {
        _q.toad=TS_Fn("create_mob")(_p.x+80,_p.y,1);
        _q.toad.canMove=false;
        _q.toad.aiUpdateEnabled=false;
        _q.toad.despawnEnabled=false;
        _q.toad.hpMax=500; _q.toad.hp=500;
        _q.lastHP=500;
    }
    if (_t>255 && _t<=548) {
        if (_q.toad.hp<_q.lastHP) _q.hits++;
        _q.lastHP=_q.toad.hp;
        if (_t==548) {
            if (!TS_Check(_q.hits>=3 && TS_Chat("右侧")==1 && TS_Chat("白面鸮：")==2,
                "one combat line across "+string(_q.hits)+" hits")) return;
            instance_destroy(_q.toad);
            _p.hp=16; _p.mp=2;
        }
    }
    if (_t>=548 && _t<=990) method(_p,asset_get_index("entity_regen_stop_all"))();
    if (_t==580) _q.shot="first-aid";
    if (_t==981) {
        if (!TS_Check(_p.hp==28 && _p.mp==6 && TS_Chat("医疗进程开始")==1 && TS_Chat("白面鸮：")==3,
            "one treatment line across all twelve notes")) return;
        _p.hp=_p.hpMax; _p.mp=_p.mpMax;
    }
    if (_t==1044) _q.shot="departure";
    if (_t==1090 && !TS_Check(TS_Count("系统进入睡眠模式")==1 && TS_Chat("白面鸮：")==3 && !instance_exists(global.TrailCompanion.actor),
        "dismissal message and no actor")) return;
    if (_t==1175 && !TS_Check((TS_Count("术思染")==1 || TS_Aside()==1) && TS_Count("数据维护员")==1,"return greeting varies")) return;
    if (_t==1285) {
        if (!TS_Check(!instance_exists(global.TrailCompanion.actor) && TS_Count("白面鸮：")==5,
            "a second quick dismissal does not flood the chat")) return;
        TS_Fn("change_language")(0);
    }
    if (_t==1410) {
        if (!TS_Check(TS_Chat("Ptilopsis: ")==3 && TS_Chat("白面鸮：")==0,"old chat lines translated in place")) return;
        if (!TS_Check(instance_exists(global.TrailCompanion.actor) && global.TrailCompanion.actor.name=="Ptilopsis",
            "live companion follows English setting")) return;
        _p.hp=17;_p.mp=3;
    }
    if (_t>=1410 && _t<=2810) method(_p,asset_get_index("entity_regen_stop_all"))();
    if (_t==2790) {
        if (!TS_Check(TS_Count("Ptilopsis: ")==1 && TS_Chat("Healing Mode enabled")==1 && TS_Chat("白面鸮：")==0,"new treatment in English after language change")) return;
        _q.shot="english";
        _p.hp=_p.hpMax; _p.mp=_p.mpMax;
    }
    if (_t==2850) TS_Fn("change_language")(7);
    if (_t==2910) {
        _q.toad=TS_Fn("create_mob")(_p.x+80,_p.y,1);
        _q.toad.canMove=false;_q.toad.aiUpdateEnabled=false;
    }
    if (_t==3020) {
        if (!TS_Check(TS_Chat("法术单元启动")==1 && TS_Count("白面鸮：")==6 && TS_Chat("白面鸮：")<=3 && TS_Chat("Ptilopsis: ")==0,
            "Traditional Chinese uses a new Simplified Chinese combat line")) return;
        _q.shot="traditional";
        instance_destroy(_q.toad);
    }
    if (_t==5620) {
        if (!TS_Check(TS_Chat("检测到术思染经过")+TS_Aside()==1 && TS_Chat("白面鸮：")==1,"stationary and undisturbed triggers a single idle remark")) return;
        _q.before=array_length(_q.messages);
        _q.shot="idle";
    }
    if (_t==5700) {
        if (!TS_Check(array_length(_q.messages)==_q.before,"no idle repeat while stationary")) return;
        show_debug_message("QOLPROBE_DONE");game_end();
    }
});
OnModDrawGUIEnd(function(){
    var _q=global.TS;
    if (_q.shot!="") {
        var _hud=instance_find(asset_get_index("objGUIIngameController"),0);
        var _rows=_hud.chat.data;
        for (var _i=0;_i<array_length(_rows);_i++) {
            var _text=_rows[_i].text;
            if (string_pos("白面鸮：",_text)==1 || string_pos("Ptilopsis: ",_text)==1)
                show_debug_message("CHAT "+_q.shot+" "+_text);
        }
        screen_save("@QA_GAME@"+_q.shot+".png");_q.shot="";
    }
});
