// Use a copy of a pre-gift character already travelling with Ptilopsis at full amity.
function TPG_Call(_key) { return method(undefined,asset_get_index(_key)); }
function TPG_Check(_ok,_label) {
    show_debug_message((_ok ? "QOLPROBE_PASS " : "QOLPROBE_FAIL ")+_label);
    if (!_ok) game_end();
    return _ok;
}
function TPG_Return(_region) {
    TPG_Call("world_change_region")(_region,true,undefined,undefined,undefined,undefined);
}
// Loading may recreate an empty favorite slot (id 0) in the exported bag.
function TPG_Gifts(_inventory) {
    var _items=json_parse(_inventory).items,_gifts=[];
    for (var _i=0;_i<array_length(_items);_i++) {
        var _id=_items[_i][0];
        if (_id!=0 && _id!="TrailCompanion@bell") array_push(_gifts,_items[_i]);
    }
    return _gifts;
}
function TPG_Lines() {
    var _rows=instance_find(asset_get_index("objGUIIngameController"),0).chat.data;
    var _count=0;
    for (var _i=0;_i<array_length(_rows);_i++) {
        if (string_pos("博士，这份给您。",_rows[_i].text)>0) _count++;
    }
    return _count;
}
OnModLoad(function() {
    global.TPG={frame:0,tick:0,received:0,reload:file_exists("@QA_GAME@second-run"),shot:""};
});
OnModUpdate(function() {
    var _q=global.TPG;
    _q.frame++;
    if (_q.frame==25) {
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@";
        _load.mainIslandName="@QA_WORLD_SLOT@";
        TPG_Call("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p) || !MINIMAP.initialized || _p.netRegion!=WORLD.currentRegion) return;
    _q.tick++;
    var _t=_q.tick, _s=global.TrailCompanion, _bag=variable_global_get("__INVENTORY");
    if (_t<60) return;
    _p.canBeDamaged=false;
    if (_t==60) {
        if (!TPG_Check(instance_exists(_s.actor) && TPG_Call("npc_get_amity")(_s.index)==100 && _s.mastery==3,
            "existing full-amity companion at mastery III")) return;
        Entity.SetPosition(_p,1480,1752);
        _p.hp=_p.hpMax;
        if (!_q.reload) {
            Container.Clear(_bag);
            TPG_Call("container_item_add_position")(0,0,"TrailCompanion@bell",_bag,1);
        }
        _q.day=TPG_Call("npc_find_player_data_struct")(_s.index).giftDay;
    }
    if (_t==120) {
        _q.initial=Container.Export(_bag);
        var _gifts=TPG_Gifts(_q.initial);
        if (!TPG_Check(array_length(_gifts)==(_q.reload?1:0) && TPG_Lines()==0 &&
            TPG_Call("container_count_item")(_bag,"TrailCompanion@bell")==1,"loading alone gives nothing")) return;
        if (_q.reload) {
            var _gift=_gifts[0];
            var _key=variable_global_get("__DB_ITEM")[_gift[0]][1];
            show_debug_message("GIFT_RELOADED "+string([_key,_gift[3]]));
            if (!TPG_Check(_gift[3]==1 && array_length(_s.present.recent)==1 && _s.present.recent[0]==_key,
                "the delivered item and its exclusion survive restart")) return;
        }
        TPG_Return(2);
    }
    if (_t==265) {
        if (!TPG_Check(_p.netRegion==2 && instance_exists(_s.actor) && _s.actor.netRegion==2 &&
            Container.Export(_bag)==_q.initial,"no gift on the way into the cave")) return;
        TPG_Return(0);
    }
    if (_t<266) return;
    if (_q.reload) {
        if (_t==620) {
            if (!TPG_Check(_p.netRegion==0 && _s.actor.netRegion==0 && Container.Export(_bag)==_q.initial &&
                TPG_Lines()==0,"second trip after restarting cannot claim another present")) return;
            show_debug_message("QOLPROBE_DONE"); game_end();
        }
        return;
    }
    if (!_q.received && TPG_Lines()>0) {
        var _fx=instance_find(asset_get_index("objFXItemNotification"),0);
        _q.after=Container.Export(_bag);
        if (!TPG_Check(_p.netRegion==0 && instance_exists(_fx) && _fx.quantity==1 &&
            array_length(TPG_Gifts(_q.after))==1 && TPG_Call("container_count_item")(_bag,_fx.itemID)==1,
            "one item in the bag and a matching native pickup")) return;
        var _row=variable_global_get("__DB_ITEM")[_fx.itemID];
        show_debug_message("GIFT_RECEIVED "+string([_row[1],_row[2],_fx.quantity]));
        if (!TPG_Check(_row[1]!="top_book02" && _row[6]>1,"stackable gift before completing the bookmark")) return;
        if (!TPG_Check(TPG_Lines()==1 && !instance_exists(asset_get_index("objGUINPCController")),
            "one companion line without opening a conversation")) return;
        _q.received=_t;
    }
    if (!_q.received) {
        if (_t>800) TPG_Check(false,"missing return gift");
        return;
    }
    if (_t==_q.received+18) _q.shot="present";
    if (_t==_q.received+180) {
        if (!TPG_Check(Container.Export(_bag)==_q.after && TPG_Lines()==1 &&
            TPG_Call("npc_find_player_data_struct")(_s.index).giftDay==_q.day && TPG_Call("npc_get_amity")(_s.index)==100,
            "one gift, native gift day and amity preserved")) return;
        TPG_Call("player_save")(); TPG_Call("world_save")();
    }
    if (_t==_q.received+330) {show_debug_message("QOLPROBE_DONE"); game_end();}
});
OnModDrawGUIEnd(function() {
    var _q=global.TPG;
    if (_q.shot!="") {screen_save("@QA_GAME@"+_q.shot+".png");_q.shot="";}
});
