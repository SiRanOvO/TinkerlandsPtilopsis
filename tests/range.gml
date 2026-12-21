// Measure the actual effect at fixed distances, including adding and removing a wall mid-phrase.
function TR_Fn(_key){return method(undefined,asset_get_index(_key));}
function TR_Check(_ok,_label) {
    show_debug_message((_ok?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+_label);
    if (!_ok) game_end();
    return _ok;
}
function TR_Wall(_value) {
    var _place=TR_Fn("world_set_block_ij");
    for (var _j=106;_j<=112;_j++) _place(97,_j,_value,true,MY_PLAYER.netRegion);
}
OnModLoad(function(){global.TR={frame:0,tick:0,shot:""};});
OnModUpdate(function(){
    var _q=global.TR;
    _q.frame++;
    if (_q.frame==25) {
        var _info=variable_global_get("__LOAD_INFORMATION");
        _info.player="@QA_PLAYER@"; _info.mainIslandName="@QA_WORLD_SLOT@";
        TR_Fn("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p) || !MINIMAP.initialized || _p.netRegion!=WORLD.currentRegion) return;
    _q.tick++;
    var _t=_q.tick;
    if (_t<50) return;
    _p.inputAllowed=true; _p.canBeDamaged=false;
    if (_t==50) {
        TR_Fn("npc_set_amity")(global.TrailCompanion.index,60);
        var _bag=variable_global_get("__INVENTORY");
        Container.Clear(_bag);
        TR_Fn("container_item_add_position")(0,0,"TrailCompanion@bell",_bag,1);
        _p.x=1480; _p.y=1752;_p.phyX=_p.x;_p.phyY=_p.y;
    }
    if (_t==110 || _t==111) {
        variable_global_set("__MOUSE_WINDOW_X__",566); variable_global_set("__MOUSE_WINDOW_Y__",270);
        variable_global_set("__K_USE_ITEM_PRESSED",_t==110);
        variable_global_set("__K_USE_ITEM",_t==110);
        variable_global_set("__K_USE_ITEM_RELEASED",_t==111);
    }
    if (_t<190) return;
    var _n=global.TrailCompanion.actor;
    if (_t==190) {
        _p.hp=16; _p.mp=4;
        _n.canMove=false;
        TR_Wall(1);
    }
    method(_p,asset_get_index("entity_regen_stop_all"))();
    var _dx=_t<216 ? 144 : (_t<240 ? 161 : 160);
    if (_t>=215 && _t<=250)
        show_debug_message("TREAT_RANGE "+string([_t,_p.hp,_p.x,_p.y,_n.x,_n.y,point_distance(_p.x,_p.y,_n.x,_n.y),_n.hSpeed,_n.vSpeed]));
    method(_n,asset_get_index("entity_goto_stop"))();
    _n.hSpeed=0; _n.vSpeed=0;
    Entity.SetPosition(_n,_p.x+_dx,_p.y);
    if (_t==216) {
        if (!TR_Check(_p.hp==16 && TR_Fn("world_get_solid_ij")(97,109),"no treatment through a wall at nine tiles")) return;
        TR_Wall(0);
    }
    if (_t==239 && !TR_Check(_p.hp==16,"no treatment one pixel beyond ten tiles")) return;
    if (_t==250) {
        if (!TR_Check(_p.hp==18 && point_distance(_p.x,_p.y,_n.x,_n.y)==160,"first note exactly ten tiles away")) return;
        _q.shot="ten-tiles";
    }
    if (_t==255) TR_Wall(1);
    if (_t==287) {
        if (!TR_Check(_p.hp>18,"a new wall does not interrupt an acquired treatment")) return;
        TR_Wall(0);
    }
    if (_t==500) {
        if (!TR_Check(_p.hp==40 && _p.mp==15,"complete treatment after passing behind cover")) return;
        show_debug_message("QOLPROBE_DONE");game_end();
    }
});
OnModDrawGUIEnd(function(){
    var _q=global.TR;
    if (_q.shot!="") {screen_save("@QA_GAME@"+_q.shot+".png");_q.shot="";}
});
