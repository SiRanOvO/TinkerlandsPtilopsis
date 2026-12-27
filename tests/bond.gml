// Public UI, native NPC records and real inventory counts. Seed only the save
// position, the points before each boundary and the day between gifts.
function TB_Fn(_name) {return method(undefined,asset_get_index(_name));}
function TB_Check(_ok,_label) {
    show_debug_message((_ok?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+_label);
    if (!_ok) game_end();
    return _ok;
}
function TB_Count(_id){return TB_Fn("container_count_item")(variable_global_get("__INVENTORY"),_id);}
function TB_Stock(_expected) {
    var _keys=[1624,2779,1228,1945,1327,1232,1233,1234], _actual=[], _ok=true;
    for(var _i=0;_i<array_length(_keys);_i++) {
        var _qty=TB_Count(_keys[_i]);
        array_push(_actual,_qty);
        if (_qty!=_expected[_i]) _ok=false;
    }
    show_debug_message("BOND stock "+string(_actual));
    return _ok;
}
function TB_Click(_t,_at,_x,_y,_drag=false) {
    if (_t<_at-3 || _t>_at+6) return;
    variable_global_set("__MOUSE_WINDOW_X__",(_drag && _t>=_at+2)?476:_x);
    variable_global_set("__MOUSE_WINDOW_Y__",_y);
    variable_global_set("__K_MENU_LEFT_CLICK_PRESSED",_t==_at);
    variable_global_set("__K_MENU_LEFT_CLICK",_t>=_at&&_t<_at+4);
    variable_global_set("__K_MENU_LEFT_CLICK_RELEASED",_t==_at+4);
    variable_global_set("__K_INVENTORY_PICKUP_ITEM_PRESSED",_t==_at);
    variable_global_set("__K_INVENTORY_PICKUP_ITEM_RELEASED",_t==_at+4);
}
function TB_Input(_q){
    var _t=_q.tick;
    if (_q.reload) {
        TB_Click(_t,151,635,274);
        TB_Click(_t,183,635,274);
        if (_t==215||_t==216||_t==244||_t==245)
            variable_global_set("__K_CANCEL_PRESSED",_t==215||_t==244);
        return;
    }
    TB_Click(_t,232,674,276);
    TB_Click(_t,276,362,329);
    TB_Click(_t,294,510,176);
    TB_Click(_t,318,510,222);
    TB_Click(_t,440,240,276);
    TB_Click(_t,465,425,195);
    TB_Click(_t,590,674,276);
    TB_Click(_t,645,510,222);
    TB_Click(_t,686,636,274);
    TB_Click(_t,712,636,274);
    if (_t>=693 && _t<=720) {
        variable_global_set("__MOUSE_WINDOW_X__",636);
        variable_global_set("__MOUSE_WINDOW_Y__",274);
    }
    TB_Click(_t,728,637,275,true);
    TB_Click(_t,757,636,274);
    TB_Click(_t,800,636,274);
    if (_t==360 || _t==361 || _t==501 || _t==502 || _t==838 || _t==839)
        variable_global_set("__K_CANCEL_PRESSED",_t==360||_t==501||_t==838);
    if (_t==398 || _t==399) variable_global_set("__K_CODEX_PRESSED",_t==398);
}
function TB_Talk(_p,_n) {
    _p.x=_n.x+13;_p.y=_n.y+6;_p.phyX=_p.x;_p.phyY=_p.y;
    _n.interact(_p);
}
OnModLoad(function(){
    global.TB={frame:0,tick:0,shot:"",reload:file_exists("@QA_GAME@second-run"),five:environment_get_variable("TC_FIVE_GIFTS")=="1"};
});
OnModDraw(function(){TB_Input(global.TB);});
OnModUpdate(function(){
    var _q=global.TB; _q.frame++;
    if (_q.frame==25) {
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@";_load.mainIslandName="@QA_WORLD_SLOT@";TB_Fn("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p)||!MINIMAP.initialized||_p.netRegion!=WORLD.currentRegion)return;
    _q.tick++;
    var _t=_q.tick;
    if (_t<50)return;
    _p.inputAllowed=true; _p.canBeDamaged=false;
    var _bag=variable_global_get("__INVENTORY"), _add=TB_Fn("container_item_add_position");
    var _n=global.TrailCompanion.actor,_id=global.TrailCompanion.index;
    var _amity=TB_Fn("npc_get_amity"),_unlocked=TB_Fn("npc_is_unlocked");
    var _dialog=instance_find(asset_get_index("objGUINPCController"),0);
    var _gift=instance_find(asset_get_index("objGUINPCGiftController"),0);
    var _book=instance_find(asset_get_index("objGUICodexController"),0);
    TB_Input(_q);
    if (_q.reload) {
        if (_t==95) {
            show_debug_message("BOND restored "+string([_amity(_id),_unlocked(_id)]));
            if (!TB_Check(instance_exists(_n)&&_amity(_id)==100&&_unlocked(_id),"discovery and 100 amity persist on disk")) return;
            if (!TB_Check(TB_Stock([1,1,1,1,2,2,2,2]),"previous offerings consumed exactly once after reload")) return;
            TB_Talk(_p,_n);
        }
        if (_t==129) _q.shot="mastery-2-loaded";
        if (_t==150) _q.shot="training-3";
        if (_t==171) {
            if (!TB_Check(instance_exists(_dialog)&&string_pos("系统更新已完成",_dialog.text)>0&&TB_Stock([1,1,1,1,1,1,1,1]),"third rank takes a music box and one of each boss gem")) return;
            _q.shot="mastery-3";
        }
        // The native-style right-aligned row now ends with Skills. A second
        // click here opens the learned ranks instead of spending anything.
        if (_t==208) {
            if (!TB_Check(!instance_exists(_gift)&&instance_exists(_dialog)&&!_dialog.visible&&TB_Stock([1,1,1,1,1,1,1,1]),
                "Skills replaces training without a fourth expense or gift window")) return;
            _q.shot="skill-list-3";
        }
        if (_t==237 && !TB_Check(instance_exists(_dialog)&&_dialog.visible,"return from mastered list"))return;
        if (_t==275) {
            if(!TB_Check(!instance_exists(_dialog),"dialogue closed before checking healing")) return;
            _p.hp=1;_p.mp=2;_q.first=0;_q.notes=0;_q.last=1;_q.ticks=0;_q.elapsed=0;
        }
        if (_t>=275) {
            method(_p,asset_get_index("entity_regen_stop_all"))();
            _q.ticks+=variable_global_get("__DT");
            _q.elapsed+=delta_time;
            if (_p.hp!=_q.last) {
                if (!_q.notes) _q.first=get_timer();
                _q.notes++; _q.last=_p.hp;_q.lastNote=get_timer();
                show_debug_message("BOND note "+string([_q.notes,_t,_q.ticks,_q.elapsed/1000000,(_q.lastNote-_q.first)/1000000]));
            }
            if (_t==346) _q.shot="mastery-playing";
        }
        if (_t==810) {
            if (!_q.notes){TB_Check(false,"no healing after closing the conversation");return;}
            var _duration=(_q.lastNote-_q.first)/1000000;
            show_debug_message("BOND M3 "+string([_p.hp,_p.mp,_q.notes,_duration]));
            if (!TB_Check(_q.notes==20&&_p.hp==40&&_p.mp==20&&_duration>=4.3&&_duration<5.3,"mastery III reaches the HP and MP caps over twenty notes"))return;
            show_debug_message("QOLPROBE_DONE");game_end();
        }
        return;
    }
    if (_t==50) {
        var _db=variable_global_get("__DB_NPC"),_fields=variable_global_get("__STR_E_NPC_DATA"),_row=_db[_id];
        if (!TB_Check(_row[1]=="TrailCompanion@partner"&&array_length(_row[_fields.likes])==5&&array_length(_row[_fields.dislikes])==4,
            "five likes and four dislikes on the actual NPC"))return;
        if (!TB_Check(!_unlocked(_id)&&_amity(_id)==0,"unmet companion is locked at zero amity"))return;
        _q.town=array_length(variable_global_get("WORLD_NPCS"));
        Container.Clear(_bag);
        _add(0,0,"TrailCompanion@bell",_bag,1);
        _add(1,0,203,_bag,1);
        _p.x=1560;_p.y=1752;_p.phyX=_p.x;_p.phyY=_p.y;
        TB_Fn("npc_set_amity")(_id,_q.five?40:53);
    }
    if (_t==110||_t==111) {
        variable_global_set("__MOUSE_WINDOW_X__",566);variable_global_set("__MOUSE_WINDOW_Y__",270);
        variable_global_set("__K_USE_ITEM_PRESSED",_t==110);variable_global_set("__K_USE_ITEM",_t==110);variable_global_set("__K_USE_ITEM_RELEASED",_t==111);
    }
    if (_t==186) {
        if (!TB_Check(instance_exists(_n)&&_unlocked(_id)&&_q.town==array_length(variable_global_get("WORLD_NPCS")),"summon unlocks the Codex without moving anyone into town"))return;
        TB_Talk(_p,_n);
    }
    if (_t==219)_q.shot="before-60";
    if (_t==264) {
        if (!TB_Check(instance_exists(_gift)&&_gift.npcID==_id,"native Gift action opens for Ptilopsis"))return;
        _q.shot="gift";
    }
    if (_t==309) {
        var _placed=TB_Fn("container_count_item")(_gift.container,203);
        show_debug_message("BOND transfer "+string([TB_Count(203),_placed]));
        _q.shot="flower";
    }
    if (_t==345) {
        show_debug_message("BOND receipt "+string([_amity(_id),TB_Count(203),instance_exists(_dialog)?_dialog.text:"closed"]));
        if (!TB_Check(_amity(_id)==60 && TB_Count(203)==0,"one life flower gets to exactly 60 via the stock inventory and gift button"))return;
        if (!TB_Check(instance_exists(_dialog)&&string_pos("系统权限已更新",_dialog.text)>0,"promotion line appears immediately at 60 amity"))return;
        _q.shot="unlocked";
    }
    if (_t==431) {
        if (!TB_Check(instance_exists(_book),"Codex key opens the native book"))return;
        _q.shot="book";
    }
    if (_t==457) {
        if (!TB_Check(_book.selectedTab==4,"clicked the actual NPC tab"))return;
        _q.shot="list";
    }
    if (_t==489) {
        show_debug_message("BOND codex "+string([_book.selectedItem,_id]));
        if (!TB_Check(_book.selectedItem==_id&&_book.selectedItemData[1]=="TrailCompanion@partner",
                "native list tile selects the companion, not another NPC"))return;
        _q.shot="codex";
    }
    if (_t==540) {
        if (!TB_Check(!instance_exists(_book),"Codex closed"))return;
        var _rec=TB_Fn("npc_find_player_data_struct")(_id);
        if (!TB_Check(_rec.giftDay>=0,"ordinary gift recorded on today's native day"))return;
        _rec.giftDay=-1;
        TB_Fn("npc_set_amity")(_id,_q.five?80:94);
    }
    if (_t==554)TB_Talk(_p,_n);
    if (_t==623){
        if (!TB_Check(instance_exists(_gift),"can give another ordinary gift on a fresh day"))return;
        _add(0,0,521,_gift.container,1,0);
    }
    if (_t==670){
        if (!TB_Check(_amity(_id)==100&&instance_exists(_dialog)&&string_pos("满值",_dialog.text)>0,"the cap-reaching gift opens the first offering without buying a rank"))return;
        _add(1,0,1624,_bag,7);_add(2,0,2779,_bag,2);
        _q.stock=Container.Export(_bag);
        _q.shot="full";
    }
    if (_t==685) _q.shot="training-tooltip";
    if (_t==705) {
        if (!TB_Check(instance_exists(_dialog)&&string_pos("满值",_dialog.text)>0&&!instance_exists(_gift)&&
            _q.stock==Container.Export(_bag),"one missing potion leaves all slots and the original dialogue intact"))return;
        _q.shot="missing";
    }
    if (_t==706) {
        _add(3,0,2779,_bag,2,0,undefined,true);
        _q.protectedStock=Container.Export(_bag);
    }
    if (_t==709) _q.shot="protected";
    if (_t==717) {
        if (!TB_Check(Container.Export(_bag)==_q.protectedStock,"protected potion prevents the entire payment")) return;
        _q.shot="blocked";
    }
    if (_t==718) {
        TB_Fn("container_item_delete_position")(3,0,_bag);
        _add(3,0,2779,_bag,2);_add(4,0,1228,_bag,9);_add(5,0,1945,_bag,7);
        _add(6,0,1327,_bag,2);_add(7,0,1232,_bag,2);_add(8,0,1233,_bag,2);_add(9,0,1234,_bag,2);
    }
    if (_t==720) _q.shot="restocked";
    if (_t==745 && !TB_Check(TB_Stock([7,4,9,7,2,2,2,2]),"dragging away before release consumes no gift"))return;
    if (_t==782) {
        if (!TB_Check(TB_Stock([1,1,9,7,2,2,2,2]) && string_pos("新数据",_dialog.text)>0,"mastery I takes six circuitry pieces and three potions across two stacks"))return;
        _q.shot="mastery-1";
    }
    if (_t==799) _q.shot="training-2";
    if (_t==825) {
        if (!TB_Check(TB_Stock([1,1,1,1,2,2,2,2])&&string_pos("申请完成",_dialog.text)>0,"mastery II takes eight tricolor crystals and six spiritual residue"))return;
        _q.shot="mastery-2";
    }
    if (_t==880) {TB_Fn("player_save")();TB_Fn("world_save")();}
    if (_t==1000) {show_debug_message("QOLPROBE_DONE");game_end();}
});
OnModDrawGUIEnd(function(){
    var _q=global.TB;
    if (_q.shot!=""){screen_save("@QA_GAME@"+_q.shot+".png");_q.shot="";}
});
