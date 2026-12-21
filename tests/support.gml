function GQA_Fn(_key) {return method(undefined,asset_get_index(_key));}
function GQA_Check(_ok,_label) {
    show_debug_message((_ok?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+_label);
    if (!_ok) game_end();
    return _ok;
}
function GQA_Use(_down) {
    variable_global_set("__MOUSE_WINDOW_X__",590);
    variable_global_set("__MOUSE_WINDOW_Y__",271);
    variable_global_set("__K_USE_ITEM_PRESSED",_down);
    variable_global_set("__K_USE_ITEM",_down);
    variable_global_set("__K_USE_ITEM_RELEASED",!_down);
}
function GQA_Input(_t) {
    // Mouse positions measured from the 960 x 540 dialogue screenshot.
    if (_t==740 || _t==741) variable_global_set("__K_CANCEL_PRESSED",_t==740);
    if (_t<681 || _t>730) return;
    var _x=(_t>=687 && _t<=698) ? 432 : 522;
    variable_global_set("__MOUSE_WINDOW_X__",_x);
    variable_global_set("__MOUSE_WINDOW_Y__",274);
    variable_global_set("__K_MENU_LEFT_CLICK_PRESSED",_t==683 || _t==704);
    variable_global_set("__K_MENU_LEFT_CLICK",(_t>=683 && _t<689) || (_t>=704 && _t<710));
    variable_global_set("__K_MENU_LEFT_CLICK_RELEASED",_t==689 || _t==710);
}
function GQA_Companion() {
    var _db=variable_global_get("__DB_NPC"),_obj=asset_get_index("objNPC"),_actor=noone;
    for (var _i=0;_i<instance_number(_obj);_i++) {
        var _n=instance_find(_obj,_i);
        if (_db[_n.npcID][1]!="TrailCompanion@partner") continue;
        if (instance_exists(_actor)) GQA_Check(false,"duplicate Ptilopsis");
        _actor=_n;
    }
    return _actor;
}
OnModLoad(function(){
    global.GuideQA={frame:0,tick:0,shot:"",heals:0,lastHP:0,lastMP:0,loaded:file_exists("@QA_GAME@second-run")};
});
OnModDraw(function() {GQA_Input(global.GuideQA.tick);});
OnModUpdate(function() {
    var _q=global.GuideQA;
    _q.frame++;
    if (_q.frame==24) {
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@";_load.mainIslandName="@QA_WORLD_SLOT@";
        GQA_Fn("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p) || !MINIMAP.initialized || _p.netRegion!=WORLD.currentRegion) return;
    _q.tick++;
    var _t=_q.tick, _bag=variable_global_get("__INVENTORY");
    if (_t<55) return;
    _p.inputAllowed=true;
    _p.canBeDamaged=false;
    var _n=GQA_Companion(), _controller=asset_get_index("objGUINPCController");
    if (_q.loaded) {
        if (_t==100) {
            if (!GQA_Check(instance_exists(_n) && _n.name=="白面鸮","active companion reloaded")) return;
            _p.x=_n.x; _p.y=_n.y+16; _p.phyX=_p.x; _p.phyY=_p.y;
            _n.interact(_p);
        }
        if (_t==130) {
            var _hud=instance_find(asset_get_index("objGUIIngameController"),0);
            if (!GQA_Check(string_pos("莱茵生命",string(_hud.chat.data))==0,"no onboarding message on reloading an active follower")) return;
            var _gui=instance_find(_controller,0);
            if (!GQA_Check(instance_exists(_gui) && string_pos("治疗模式",_gui.text)>0,"heal-only order restored after restarting")) return;
            _q.shot="orders-restored";
        }
        if (_t==150) {show_debug_message("QOLPROBE_DONE"); game_end();}
        return;
    }
    if (_t==55) {
        GQA_Fn("npc_set_amity")(global.TrailCompanion.index,60);
        Container.Clear(_bag);
        GQA_Fn("container_item_add_position")(0,0,"TrailCompanion@bell",_bag,1);
        _p.x=1560; _p.y=1752; _p.phyX=_p.x; _p.phyY=_p.y;
        _p.hp=_p.hpMax; _p.mp=_p.mpMax;
    }
    if (_t==109) {
        var _item=_p.equippedItem;
        if (!GQA_Check(Item.GetProperty(_item,E_ITEM_DATA.name)=="白面鸮的信物" &&
            sprite_get_width(Item.GetProperty(_item,E_ITEM_DATA.icon))==16,"manual in the original hotbar slot")) return;
        _q.shot="book";
    }
    if (_t==125 || _t==126 || _t==860 || _t==861 || _t==960 || _t==961) GQA_Use(_t==125 || _t==860 || _t==960);
    if (_t==137 || _t==145 || _t==154 || _t==165 || _t==182 || _t==872 || _t==886 || _t==898 || _t==921) _q.shot="ritual-"+string(_t);
    if (_t==191) {
        if (!GQA_Check(instance_exists(_n) && _p.hp==_p.hpMax,"entry completed at full health")) return;
        _p.hp=21; _p.mp=5;
    }
    if (_t>=191 && _t<=635) method(_p,asset_get_index("entity_regen_stop_all"))();
    if (_t==215) {
        show_debug_message("GUIDE baseline "+string([_p.hp,_p.mp,_p.hpMax,_p.mpMax]));
        if (!GQA_Check(_p.hp==21 && _p.hpMax==40,"no automatic aid above half HP")) return;
        _p.hp=12; _p.mp=5;
        _q.lastHP=_p.hp; _q.lastMP=_p.mp;
    }
    if (_t>215 && _t<=635) {
        if (_p.hp!=_q.lastHP || _p.mp!=_q.lastMP) {
            show_debug_message("GUIDE pulse "+string([_t,_q.lastHP,_p.hp,_q.lastMP,_p.mp]));
            if (_p.hp-_q.lastHP>=.99) _q.heals++;
            _q.lastHP=_p.hp;_q.lastMP=_p.mp;
        }
        if (_t==236 || _t==275 || _t==321) _q.shot="care-"+string(_t);
    }
    if (_t==635) {
        if (!GQA_Check(_q.heals==12 && _p.hp==40 && _p.mp==16,"twelve notes restore 28 HP and 11 MP")) return;
        _p.x=_n.x+14; _p.y=_n.y+8; _p.phyX=_p.x; _p.phyY=_p.y;
    }
    if (_t==650) _n.interact(_p);
    GQA_Input(_t);
    if (_t==672 || _t==696 || _t==707 || _t==727) {
        var _d=instance_find(_controller,0);
        if (!GQA_Check(instance_exists(_d) && _d.npc==_n,"orders open "+string(_t))) return;
        _q.shot="orders-"+string(_t);
        if (_t==672 && !GQA_Check(string_pos("系统已从严重错误中恢复",_d.text)>0,"post-treatment conversation")) return;
        show_debug_message("GUIDE order "+string([_t,_d.text]));
        if (!GQA_Check((string_pos("治疗模式",_d.text)>0)==(_t==727),"only a complete click changes order "+string(_t))) return;
    }
    if (_t==764) {
        if (!GQA_Check(!instance_exists(_controller),"escape closes dialogue")) return;
        _q.target=GQA_Fn("create_mob")(_p.x+84,_p.y,1);
        _q.target.canMove=false;
        _q.target.aiUpdateEnabled=false;
        _q.targetHP=_q.target.hp;
    }
    if (_t>=765 && _t<=1054 && instance_exists(_q.target) && _q.target.hp<_q.targetHP) {
        GQA_Check(false,"attack leaked through heal-only order");
        return;
    }
    if (_t==859 && !GQA_Check(instance_exists(_q.target) && _q.target.hp==_q.targetHP,"heal-only mode spares a visible enemy")) return;
    if (_t==932) {
        if (!GQA_Check(!instance_exists(_n) && GQA_Fn("container_count_item")(_bag,"TrailCompanion@bell")==1,"exit keeps manual and removes actor")) return;
    }
    if (_t==945) {
        _p.hp=14;
        _p.mp=_p.mpMax;
    }
    if (_t>=945) method(_p,asset_get_index("entity_regen_stop_all"))();
    if (_t==1054) {
        show_debug_message("GUIDE rematerialized "+string([_p.hp,_p.mp,_q.target.hp]));
        if (!GQA_Check(instance_exists(_n) && _p.hp==14 && _q.target.hp==_q.targetHP,"manual reuse preserves the order and remaining cooldown")) return;
        _p.hp=_p.hpMax;
        GQA_Fn("player_save")(); GQA_Fn("world_save")();
    }
    if (_t==1220) {show_debug_message("QOLPROBE_DONE");game_end();}
});
OnModDrawGUIEnd(function(){
    var _q=global.GuideQA;
    if (_q.shot!="") { screen_save("@QA_GAME@"+_q.shot+".png"); _q.shot=""; }
});
