// With JEI installed, a craftable and usable token must also be discoverable without developer mode.
function TJB_Fn(_name) {return method(undefined,asset_get_index(_name));}
function TJB_Check(_ok,_text) {
    show_debug_message((_ok?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+_text);
    if(!_ok) game_end();
    return _ok;
}
OnModLoad(function(){global.TJB={tick:0,frame:0,search:false,shot:0};});
OnModUpdate(function(){
    var _q=global.TJB;
    _q.frame++;
    if(_q.frame==24) {
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@";_load.mainIslandName="@QA_WORLD_SLOT@";
        TJB_Fn("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p)||!MINIMAP.initialized||_p.netRegion!=WORLD.currentRegion)return;
    _p.canBeDamaged=false; _p.inputAllowed=true;
    _q.tick++; var _t=_q.tick,_bag=variable_global_get("__INVENTORY");
    if (_t==50) {
        Container.Clear(_bag);
        _p.x=1480;_p.phyX=_p.x;_p.y=1752;_p.phyY=_p.y;
        TJB_Fn("container_item_add_position")(0,0,"TrailCompanion@bell",_bag,1);
        var _items=variable_global_get("__DB_ITEM");
        for(var _i=1;_i<array_length(_items);_i++)
            if (is_array(_items[_i]) && _items[_i][1]=="TrailCompanion@bell") _q.index=_i;
        if (!TJB_Check(variable_struct_exists(_q,"index"),"loaded token record"))return;
    }
    if (_t==110 || _t==111 || _t==201 || _t==202) {
        variable_global_set("__MOUSE_WINDOW_X__",566);variable_global_set("__MOUSE_WINDOW_Y__",270);
        variable_global_set("__K_USE_ITEM_PRESSED",_t==110||_t==201);
        variable_global_set("__K_USE_ITEM",_t==110||_t==201);
        variable_global_set("__K_USE_ITEM_RELEASED",_t==111||_t==202);
    }
    if (_t==188 && !TJB_Check(instance_exists(global.TrailCompanion.actor),"using hotbar token summoned the companion")) return;
    if (_t==278) {
        if (!TJB_Check(!instance_exists(global.TrailCompanion.actor),"second use dismissed the companion"))return;
        TJB_Fn("container_open")(_bag);
    }
    var _s=ModInstance.Find("jei");
    if (_t>5000) {TJB_Check(false,"query did not finish");return;}
    if (_t<290||!_s.open||!_s.catalogReady)return;
    var _api=variable_global_get("__JEI_API");
    if (!_q.search) {
        if (!TJB_Check(!_s.developer && array_get_index(_s.normalItems,_q.index)>=0,"token in normal JEI catalog")) return;
        var _go=_api.setSearchQuery;
        _q.search=_go("白面鸮"); return;
    }
    if (_s.filterQuery!="白面鸮")return;
    if (!_q.shot) {
        var _make=_api.getRecipes, _r=_make(_q.index);
        if (!TJB_Check(array_get_index(_s.filtered,_q.index)>=0 && array_length(_r)==1 && array_length(_r[0].groups)==6,"name search and six-group recipe")) return;
        var _uses=_api.getUses, _keys=["top_book02","mineral_silk","gold_ingot","rune_shard","potion_hp_50","potion_mp_50"];
        var _rows=variable_global_get("__DB_ITEM");
        for (var _i=0;_i<array_length(_keys);_i++) {
            var _matches=0, _group=_r[0].groups[_i], _id=_group.ids[0], _paths=_uses(_id);
            for (var _j=0;_j<array_length(_paths);_j++) if (_paths[_j].item==_q.index) _matches++;
            if (!TJB_Check(_rows[_id][1]==_keys[_i] && _matches==1,"one reverse use for "+_keys[_i])) return;
        }
        _q.shot=1;
    }
    if (_q.shot==12) {
        var _l=JEI_Layout(_s,display_get_gui_width(),display_get_gui_height());
        var _pos=JEI_CatalogSlotPosition(_l,array_get_index(_s.filtered,_q.index));
        var _input={x:_l.grid[0]+_pos[0]+_l.slot/2,y:_l.grid[1]+_pos[1]+_l.slot/2,
            focused:true,leftPressed:true,leftDown:true,rightPressed:false,rightDown:false,
            wheel:0,ctrl:false,shift:false,alt:false,pressed:[]};
        JEI_UpdatePointer(_s,_input,_l.gw,_l.gh,_l);
    }
    if (_q.shot==18 && !TJB_Check(_s.detailOpen && _s.selected==_q.index,"opening the result shows token details"))return;
});
OnModDrawGUIEnd(function(){
    var _q=global.TJB;
    if (_q.shot>0) _q.shot++;
    if (_q.shot==10) screen_save("@QA_GAME@token-search.png");
    if (_q.shot==22) {
        screen_save("@QA_GAME@token-detail.png");
        show_debug_message("QOLPROBE_DONE");game_end();
    }
});
