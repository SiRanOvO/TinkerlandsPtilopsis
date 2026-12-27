function TCR_Call(_name) { return method(undefined,asset_get_index(_name)); }
function TCR_Require(_ok,_message) {
    show_debug_message((_ok?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+_message);
    if (!_ok) game_end();
    return _ok;
}
function TCR_Controls(_t) {
    if (_t==245 || _t==246 || _t==247 || _t==248) {
        variable_global_set("__MOUSE_WINDOW_X__",522);
        variable_global_set("__MOUSE_WINDOW_Y__",274);
        variable_global_set("__K_MENU_LEFT_CLICK_PRESSED",_t==245);
        variable_global_set("__K_MENU_LEFT_CLICK",_t<248);
        variable_global_set("__K_MENU_LEFT_CLICK_RELEASED",_t==248);
    }
    if (_t==275 || _t==276) variable_global_set("__K_CANCEL_PRESSED",_t==275);
}
OnModDraw(function() {TCR_Controls(global.TCR.tick);});
OnModLoad(function(){global.TCR={frame:0,tick:0,pulses:0};});
OnModUpdate(function() {
    var _q=global.TCR; _q.frame++;
    if (_q.frame==24) {
        var _info=variable_global_get("__LOAD_INFORMATION");
        _info.player="@QA_PLAYER@"; _info.mainIslandName="@QA_WORLD_SLOT@";
        TCR_Call("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p)||!MINIMAP.initialized||_p.netRegion!=WORLD.currentRegion) return;
    _q.tick++;
    var _t=_q.tick, _bag=variable_global_get("__INVENTORY");
    if (_t<60) return;
    _p.inputAllowed=true;
    _p.canBeDamaged=false;
    if (_t==60) {
        TCR_Call("npc_set_amity")(global.TrailCompanion.index,60);
        Container.Clear(_bag);
        TCR_Call("container_item_add_position")(0,0,"TrailCompanion@bell",_bag,1);
        _p.x=1560; _p.y=1752; _p.phyX=_p.x; _p.phyY=_p.y;
    }
    if (_t==115 || _t==116) {
        variable_global_set("__MOUSE_WINDOW_X__",566); variable_global_set("__MOUSE_WINDOW_Y__",270);
        variable_global_set("__K_USE_ITEM_PRESSED",_t==115);
        variable_global_set("__K_USE_ITEM",_t==115);
        variable_global_set("__K_USE_ITEM_RELEASED",_t==116);
    }
    var _n=global.TrailCompanion.actor;
    if (_t==180) {
        if (!TCR_Require(instance_exists(_n),"companion active before choosing Enkephalin")) return;
        _p.x=_n.x+13; _p.y=_n.y+6; _p.phyX=_p.x; _p.phyY=_p.y;
    }
    if (_t==202) _n.interact(_p);
    TCR_Controls(_t);
    if (_t==269) {
        var _dialogue=instance_find(asset_get_index("objGUINPCController"),0);
        if (!TCR_Require(instance_exists(_dialogue) && string_pos("治疗模式",_dialogue.text)>0,"heal-only selection confirmed on screen")) return;
    }
    if (_t==300) {
        _p.hp=4;
        _p.mp=_p.mpMax-0.5;
        _q.lastHP=_p.hp;
        _q.start=get_timer();
    }
    if (_t<300) return;
    method(_p,asset_get_index("entity_regen_stop_all"))();
    var _elapsed=(get_timer()-_q.start)/1000000;
    if (_p.hp!=_q.lastHP) {
        _q.pulses++;
        show_debug_message("ENKEPHALIN "+string([_q.pulses,_elapsed,_q.lastHP,_p.hp,_p.mp]));

        var _mpExpected=_q.pulses<3 ? _p.mpMax-.5 : _p.mpMax;
        var _expected=[11,13,15,17,19,21,22,24,26,28,30,32];
        if (!TCR_Require(_p.hp==_expected[(_q.pulses-1) mod 12] && _p.mp==_mpExpected,"quiet healing and MP cap "+string(_q.pulses))) return;
        _q.lastHP=_p.hp;
        if (_q.pulses==1) _q.first=_elapsed;
        if (_q.pulses==12) {
            if (!TCR_Require(_p.hp==32 && _elapsed-_q.first>3 && _elapsed-_q.first<3.9,"twelve notes spaced 0.3 seconds apart")) return;
            _p.hp=4;_q.lastHP=4;
        }
        if (_q.pulses==13 && !TCR_Require(_elapsed-_q.first>=15.98 && _elapsed-_q.first<16.6,"16-second recharge between casts")) return;
        if (_q.pulses==24) {
            if (!TCR_Require(_p.hp==32,"two complete phrases, each from 4 to 32 HP")) return;
            show_debug_message("QOLPROBE_DONE"); game_end();
        }
    }
    if (_elapsed>41) TCR_Require(false,"second rescue missing");
});
