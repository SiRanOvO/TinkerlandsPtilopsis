function TAC_Fn(_key) { return method(undefined,asset_get_index(_key)); }

function TAC_Pass(_ok,_text) {
    show_debug_message((_ok?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+_text);
    if (!_ok) game_end();
    return _ok;
}
OnModLoad(function(){ global.TAC={frame:0,tick:0,shot:"",stage:0}; });
OnModUpdate(function(){
    var _q=global.TAC;
    _q.frame++;
    if (_q.frame==25) {
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@"; _load.mainIslandName="@QA_WORLD_SLOT@";
        TAC_Fn("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p)||!MINIMAP.initialized||WORLD.currentRegion!=_p.netRegion) return;
    _q.tick++;
    var _t=_q.tick, _s=global.TrailCompanion;
    if (_t<50) return;
    _p.inputAllowed=true;
    if (_t==50) {
        WORLD.daytimeTime=0.5;
        WORLD.daytimeTimeTo=0.5;
        var _bag=variable_global_get("__INVENTORY");
        Container.Clear(_bag);
        TAC_Fn("container_item_add_position")(0,0,"TrailCompanion@bell",_bag,1);
        _p.x=1560; _p.y=1752; _p.phyX=_p.x; _p.phyY=_p.y;
        var _art=_s.art;
        if (!TAC_Pass(sprite_get_number(_art.idle)==3 && sprite_get_number(_art.walk)==6
            && sprite_get_number(_art.play)==4 && sprite_get_width(_art.portrait)==43,"model frames available in renderer")) return;
        var _db=variable_global_get("__DB_NPC"), _fields=variable_global_get("__STR_E_NPC_DATA");
        var _row=_db[_s.index];
        if (!TAC_Pass(_row[_fields.name]=="白面鸮" && _row[_fields.portrait]==_art.portrait && _row[_fields.sprhead]==_art.head
            && is_undefined(_row[_fields.equipped_helmet]) && is_undefined(_row[_fields.hair]),"native portrait and head bindings, no costume overlay")) return;
    }
    if (_t==114 || _t==115) {
        variable_global_set("__MOUSE_WINDOW_X__",550);
        variable_global_set("__MOUSE_WINDOW_Y__",270);
        variable_global_set("__K_USE_ITEM_PRESSED",_t==114);
        variable_global_set("__K_USE_ITEM",_t==114);
        variable_global_set("__K_USE_ITEM_RELEASED",_t==115);
    }
    if (_t==183) {
        if (!TAC_Pass(instance_exists(_s.actor) && _s.actor.name=="白面鸮","summoned Ptilopsis")) return;
        _q.shot="standing";
    }
    if (_t==205) method(_p,asset_get_index("entity_goto"))(_p.x-146,_p.y);
    if (_t>234 && _t<354 && _s.facing<0 && _s.walking && _q.stage==0 && floor(_s.stride)==4) {
        _q.shot="walking-left";
        _q.stage=1;
    }
    if (_t==390) {
        if (!TAC_Pass(_q.stage==1 && _s.facing<0,"turned left along actual walk")) return;
        method(_p,asset_get_index("entity_goto_stop"))();
        _q.shot="resting-left";
    }
    if (_t==415) {
        _p.canBeDamaged=false;
        var _enemy=TAC_Fn("create_mob")(_p.x-85,_p.y,1);
        _enemy.aiUpdateEnabled=false;
        _enemy.canMove=false;
        _q.foe=_enemy;
        _q.hp=_enemy.hp;
    }
    if (_t>418 && _t<535 && _s.playTime>0 && _s.facing<0 && !_s.walking && _q.stage==1) {
        _q.shot="playing-left"; _q.stage=2;
    }
    if (_t==535) {
        if (!TAC_Pass(_q.stage==2 && _q.foe.hp<_q.hp,"fired left and damaged enemy while seated")) return;
        instance_destroy(_q.foe);
    }
    if (_t==630) {
        if (!TAC_Pass(_s.playTime==0,"stood up after combat")) return;
        _q.shot="after";
    }
    if (_t==670) {show_debug_message("QOLPROBE_DONE"); game_end();}
});
OnModDrawGUIEnd(function(){
    var _q=global.TAC;
    if (_q.tick==648) {
        var _art=global.TrailCompanion.art;
        var _color=draw_get_color();
        draw_set_color(make_color_rgb(45,50,69));
        draw_rectangle(0,0,960,540,false);
        draw_set_color(_color);
        for (var _k=0;_k<6;_k++) draw_sprite_ext(_art.walk,_k,80+_k*160,328,5,5,0,c_white,1);
        for (var _k=0;_k<3;_k++) draw_sprite_ext(_art.idle,_k,78+_k*127,165,5,5,0,c_white,1);
        for (var _k=0;_k<4;_k++) draw_sprite_ext(_art.play,_k,100+_k*235,498,5,5,0,c_white,1);
        draw_sprite_ext(_art.portrait,0,526,98,4,4,0,c_white,1);
        draw_sprite_ext(_art.manual,0,720,98,8,8,0,c_white,1);
        draw_sprite_ext(_art.openBook,0,874,106,6,6,0,c_white,1);
        _q.shot="sprites";
    }
    if (_q.shot!="") {
        screen_save("@QA_GAME@"+_q.shot+".png");
        _q.shot="";
    }
});
