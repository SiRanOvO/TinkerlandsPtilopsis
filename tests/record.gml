function Recording_Call(_name) {return method(undefined,asset_get_index(_name));}
OnModLoad(function() {global.Recording={frame:0,tick:0};});
OnModUpdate(function(){
    var _q=global.Recording;
    _q.frame++;
    if (_q.frame==24) {
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@";
        _load.mainIslandName="@QA_WORLD_SLOT@";
        Recording_Call("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p) || !MINIMAP.initialized || _p.netRegion!=WORLD.currentRegion) return;
    _q.tick++;
    var _t=_q.tick;
    if (_t<60) return;
    _p.inputAllowed=true;
    _p.canBeDamaged=false;
    if (_t==60) {
        var _bag=variable_global_get("__INVENTORY");
        Container.Clear(_bag);
        Recording_Call("container_item_add_position")(0,0,"TrailCompanion@bell",_bag,1);
        _p.x=1480;_p.y=1752;_p.phyX=_p.x;_p.phyY=_p.y;
        _p.hp=_p.hpMax;_p.mp=_p.mpMax;
    }
    if (_t==156 || _t==157 || _t==415 || _t==416) {
        var _pressed=(_t==156 || _t==415);
        variable_global_set("__MOUSE_WINDOW_X__",566);
        variable_global_set("__MOUSE_WINDOW_Y__",270);
        variable_global_set("__K_USE_ITEM_PRESSED",_pressed);
        variable_global_set("__K_USE_ITEM",_pressed);
        variable_global_set("__K_USE_ITEM_RELEASED",!_pressed);
    }
    if (_t==251) { _p.hp=16; _p.mp=6; }
    if (_t>=251) method(_p,asset_get_index("entity_regen_stop_all"))();
    if (_t==390) show_debug_message("MOVIE healed "+string([_p.hp,_p.mp]));
    if (_t==515) {show_debug_message("QOLPROBE_DONE");game_end();}
});
OnModDrawGUIEnd(function(){
    var _t=global.Recording.tick;
    if (_t<120 || _t>495 || _t mod 2!=0) return;
    screen_save_part("@QA_GAME@frame-"+string(_t)+".png",316,190,282,168);
});
