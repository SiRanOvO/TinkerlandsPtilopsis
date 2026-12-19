// Exercise the base game's gift evaluator with the intended item IDs.
// Every sample starts at 40 points on a fresh gift day in the copied save.
function TT_Fn(_name) {return method(undefined,asset_get_index(_name));}
function TT_Check(_ok,_what) {
    show_debug_message((_ok?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+_what);
    if (!_ok)game_end();
    return _ok;
}
function TT_Pointer(_q) {
    if (_q.tick<200)return;
    var _step=(_q.tick-200) mod 132, _case=(_q.tick-200) div 132;
    if (_step<26||_step>85)return;
    var _offer=_case==10,_confirm=_step>58;
    var _at=_confirm?75:34;
    variable_global_set("__MOUSE_WINDOW_X__",_confirm?510:(_offer?630:675));
    variable_global_set("__MOUSE_WINDOW_Y__",_confirm?222:274);
    variable_global_set("__K_MENU_LEFT_CLICK_PRESSED",_step==_at);
    variable_global_set("__K_MENU_LEFT_CLICK",_step>=_at&&_step<_at+4);
    variable_global_set("__K_MENU_LEFT_CLICK_RELEASED",_step==_at+4);
}
OnModDraw(function(){TT_Pointer(global.TT);});
OnModLoad(function(){
    global.TT={frame:0,tick:0,shot:"",examples:[
        [203,"life_flower",7],[1322,"top_book02",7],[1624,"circuitry_piece",7],[521,"cake",7],[2038,"golden_crab",7],
        [170,"bomb",-7],[894,"poison_stem",-7],[686,"cursed_cloth",-7],[520,"dubious_food",-7],[40,"copper_ingot",3]
    ]};
});
OnModUpdate(function(){
    var _q=global.TT;_q.frame++;
    if (_q.frame==25) {
        var _info=variable_global_get("__LOAD_INFORMATION");
        _info.player="@QA_PLAYER@";_info.mainIslandName="@QA_WORLD_SLOT@";TT_Fn("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p)||!MINIMAP.initialized||_p.netRegion!=WORLD.currentRegion)return;
    _q.tick++;
    var _t=_q.tick;
    if (_t<50)return;
    _p.inputAllowed=true;_p.canBeDamaged=false;
    var _bag=variable_global_get("__INVENTORY"),_add=TT_Fn("container_item_add_position");
    if (_t==50) {
        Container.Clear(_bag);
        _add(0,0,"TrailCompanion@bell",_bag,1);
        _p.x=1560; _p.y=1752; _p.phyX=_p.x; _p.phyY=_p.y;
    }
    if (_t==110||_t==111) {
        variable_global_set("__MOUSE_WINDOW_X__",566);variable_global_set("__MOUSE_WINDOW_Y__",270);
        variable_global_set("__K_USE_ITEM_PRESSED",_t==110);variable_global_set("__K_USE_ITEM",_t==110);variable_global_set("__K_USE_ITEM_RELEASED",_t==111);
    }
    if (_t<200)return;
    var _step=(_t-200) mod 132, _case=(_t-200) div 132,_protected=_case==10;
    var _id=global.TrailCompanion.index, _actor=global.TrailCompanion.actor;
    var _data=TT_Fn("npc_find_player_data_struct")(_id);
    if (_step==0) {
        _data.giftDay=-1;
        TT_Fn("npc_set_amity")(_id,_protected?100:40);
        if (_protected) {
            _add(2,0,1624,_bag,6);
            _add(3,0,2779,_bag,3,0,undefined,true);
            _q.inventory=Container.Export(_bag);
        }
        _p.x=_actor.x+13; _p.y=_actor.y+6; _p.phyX=_p.x;_p.phyY=_p.y;
        _actor.interact(_p);
    }
    TT_Pointer(_q);
    if (_protected) {
        if (_step==55) {
            if (!TT_Check(_q.inventory==Container.Export(_bag),"favorite music potion prevents any change to either ingredient or its slot"))return;
            _q.shot="protected";
        }
        if (_step==61){show_debug_message("QOLPROBE_DONE");game_end();}
        return;
    }
    var _sample=_q.examples[_case];
    if (_step==62) {
        var _gift=instance_find(asset_get_index("objGUINPCGiftController"),0);
        if (!instance_exists(_gift)||_gift.npcID!=_id){TT_Check(false,"gift screen missing "+_sample[1]);return;}
        _add(0,0,_sample[0],_gift.container,1,0);
    }
    if (_step==99) {
        var _d=instance_find(asset_get_index("objGUINPCController"),0);
        var _key=variable_global_get("__DB_ITEM")[_sample[0]][1];
        var _delta=TT_Fn("npc_get_amity")(_id)-40;
        var _line=_delta>3?"好感度上升":(_delta<0?"错误":"装载完毕");
        show_debug_message("GIFT "+string([_key,_delta,_data.giftDay,instance_exists(_d)?_d.text:"closed"]));
        if (!TT_Check(_key==_sample[1] && _delta==_sample[2] && _data.giftDay>=0 &&
            instance_exists(_d)&&string_pos(_line,_d.text)>0,"actual gift and reply "+_key+" "+string(_delta)))return;
        if (_case==0||_case==5||_case==9)_q.shot=_key;
    }
    if (_step==104||_step==105)variable_global_set("__K_CANCEL_PRESSED",_step==104);
});
OnModDrawGUIEnd(function(){var _q=global.TT;if(_q.shot!=""){screen_save("@QA_GAME@"+_q.shot+".png");_q.shot="";}});
