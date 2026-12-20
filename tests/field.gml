function TCQ_Call(_name) { return method(undefined,asset_get_index(_name)); }
function TCQ_Check(_ok,_label) {
    show_debug_message((_ok?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+_label);
    if (!_ok) game_end();
    return _ok;
}
function TCQ_Partner() {
    var _obj=asset_get_index("objNPC"), _db=variable_global_get("__DB_NPC"),_found=noone;
    for (var _i=0;_i<instance_number(_obj);_i++) {
        var _n=instance_find(_obj,_i);
        if (_db[_n.npcID][1]!="TrailCompanion@partner") continue;
        if (instance_exists(_found)) TCQ_Check(false,"duplicate companions in world");
        _found=_n;
    }
    return _found;
}
function TCQ_Edge(_down) {
    variable_global_set("__K_USE_ITEM_PRESSED",_down);
    variable_global_set("__K_USE_ITEM",_down);
    variable_global_set("__K_USE_ITEM_RELEASED",!_down);
    variable_global_set("__MOUSE_X__",MY_PLAYER.x+64);
    variable_global_set("__MOUSE_Y__",MY_PLAYER.y);
    variable_global_set("__MOUSE_WINDOW_X__",566);
    variable_global_set("__MOUSE_WINDOW_Y__",270);
}
function TCQ_ItemCount(_key) { return TCQ_Call("container_count_item")(variable_global_get("__INVENTORY"),_key); }
function TCQ_Place(_p,_x,_y) {
    _p.x=_x; _p.phyX=_x;
    _p.y=_y; _p.phyY=_y;
}
OnModLoad(function() {
    global.TCQ={frame:0,tick:0,shot:"",victim:noone,hit:false,died:false,steps:0,
        reload:file_exists("@QA_GAME@second-run"),oldOrders:file_exists("@QA_GAME@old-orders")||file_exists("@QA_GAME@orders-120"),
        orderY:file_exists("@QA_GAME@orders-120")?274:242,
        maxStep:0,maxPerTick:0,previousDt:1};
});
// The 1.1.0 "heal only" button was one line higher than in 1.2.0.
function TCQ_OldOrder(_t) {
    if (_t<1095 || _t>1100) return;
    variable_global_set("__MOUSE_WINDOW_X__",615);
    variable_global_set("__MOUSE_WINDOW_Y__",global.TCQ.orderY);
    variable_global_set("__K_MENU_LEFT_CLICK_PRESSED",_t==1095);
    variable_global_set("__K_MENU_LEFT_CLICK",_t<1100);
    variable_global_set("__K_MENU_LEFT_CLICK_RELEASED",_t==1100);
}
OnModDraw(function() {
    var _q=global.TCQ;
    if (_q.oldOrders && !_q.reload) TCQ_OldOrder(_q.tick);
});
OnMobDeath(function(_mob) {
    if (_mob==global.TCQ.victim) {
        global.TCQ.died=true;
        show_debug_message("FIELD death "+string([global.TCQ.tick,_mob.mobID]));
    }
});
OnModUpdate(function() {
    var _q=global.TCQ;
    _q.frame++;
    if (_q.frame==24) {
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@"; _load.mainIslandName="@QA_WORLD_SLOT@";
        TCQ_Call("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p) || !MINIMAP.initialized || WORLD.currentRegion!=_p.netRegion) return;
    _q.tick++;
    var _t=_q.tick, _bag=variable_global_get("__INVENTORY"), _bell="TrailCompanion@bell";
    var _n=TCQ_Partner();
    if (_t<50) return;
    _p.inputAllowed=true;
    if (_q.reload) {
        if (_t==90) {
            if (!TCQ_Check(TCQ_ItemCount(_bell)==1 && Item.GetProperty(_p.equippedItem,E_ITEM_DATA.id)==_bell,"reloaded manual in original hotbar slot")) return;
            if (!TCQ_Check(Item.GetProperty(_p.equippedItem,E_ITEM_DATA.name)=="白面鸮的信物"
                && sprite_get_width(Item.GetProperty(_p.equippedItem,E_ITEM_DATA.icon))==16,"saved item now uses the book name and icon")) return;
            if (!TCQ_Check(instance_exists(_n) && _n.netRegion==_p.netRegion && _n.name=="白面鸮","reloaded a single active Ptilopsis")) return;
            _q.shot="reloaded";
        }
        if (_q.oldOrders) {
            if (_t==100) {
                TCQ_Place(_p,_n.x+12,_n.y+6);
                _n.interact(_p);
            }
            if (_t==132) {
                var _d=instance_find(asset_get_index("objGUINPCController"),0);
                if (!TCQ_Check(instance_exists(_d) && _d.npc==_n && string_pos("治疗模式",_d.text)>0,
                    "first conversation remembers the old heal-only order instead of onboarding")) return;
                _q.shot="upgraded-orders";
            }
            if (_t==140 || _t==141) variable_global_set("__K_CANCEL_PRESSED",_t==140);
        }
        var _dismiss=_q.oldOrders ? 192 : 122;
        if (_t==_dismiss-7) { _p.hp=30; _p.mp=9; }
        if (_t==_dismiss || _t==_dismiss+1) TCQ_Edge(_t==_dismiss);
        if (_t==_dismiss+52) {
            if (!TCQ_Check(!instance_exists(_n) && TCQ_ItemCount(_bell)==1,"restored manual dismisses the companion")) return;
            if (!_q.oldOrders) {show_debug_message("QOLPROBE_DONE"); game_end();}
        }
        if (_t==281 || _t==282) TCQ_Edge(_t==281);
        if (_t==350) {
            var _hud=instance_find(asset_get_index("objGUIIngameController"),0);
            var _chat=string(_hud.chat.data);
            if (!TCQ_Check(instance_exists(_n) && TCQ_ItemCount(_bell)==1 && string_pos("白面鸮",_chat)>0 &&
                string_pos("莱茵生命",_chat)==0,"reusing a saved manual summons once without a new introduction")) return;
            _q.shot="rejoined";
        }
        if (_t==356) {
            show_debug_message("QOLPROBE_DONE"); game_end();
        }
        return;
    }
    if (_t==50) {
        if (!TCQ_Check(!instance_exists(_n),"old save starts with no companion")) return;
        _q.town=array_length(variable_global_get("WORLD_NPCS"));
        TCQ_Place(_p,1472,1744);
        Container.Clear(_bag);
        var _add=TCQ_Call("container_item_add_position");
        var _recipes=variable_global_get("__DB_RECIPE");
        var _station=variable_global_get("__DB_INTERACTABLE")[E_INTERACTABLES.working_table][E_INTERACTABLE_DATA.crafting_table];
        var _menu=variable_global_get("__DB_CRAFT_TABLE")[_station][2], _recipe=-1;
        for (var _k=0;_k<array_length(_menu);_k++) {
            var _rid=_menu[_k][0];
            if (_recipes[_rid][1]=="TrailCompanion@make_bell") _recipe=_rid;
        }
        if (!TCQ_Check(_recipe>=0,"ordinary workbench has the token recipe")) return;
        var _can=TCQ_Call("craft_can_craft_item");
        _add(4,1,40,_bag,2); _add(5,1,57,_bag,1);
        var _ingredients=[40,57];
        if (!file_exists("@QA_GAME@legacy-recipe")) {
            if (!TCQ_Check(!_can(_recipe),"two copper ingots and string no longer make the token"))return;
            Container.Clear(_bag);
            _ingredients=[1322,962,36,1788,153,154];
            _add(1,1,1322,_bag,1); _add(2,1,962,_bag,4);
            _add(3,1,36,_bag,2); _add(4,1,1788,_bag,3);
            _add(5,1,153,_bag,3); _add(6,1,154,_bag,2);
            if (!TCQ_Check(!_can(_recipe),"one missing mana potion prevents crafting"))return;
            _add(7,1,154,_bag,1);
        }
        if (!TCQ_Check(_can(_recipe),"complete materials allow crafting")) return;
        TCQ_Call("craft_item")(_recipe);
        var _spent=true;
        for (var _i=0;_i<array_length(_ingredients);_i++) if (TCQ_ItemCount(_ingredients[_i])!=0) _spent=false;
        if (!TCQ_Check(TCQ_ItemCount(_bell)==1 && _spent,"one manual, exact materials consumed")) return;
    }
    if (_t==110) {
        if (!TCQ_Check(Item.GetProperty(_p.equippedItem,E_ITEM_DATA.id)==_bell,"crafted manual equipped")) return;
        var _sound=Item.GetProperty(_p.equippedItem,E_ITEM_DATA.use_sound);
        var _soundKey=file_exists("@QA_GAME@old-bell") ? "instrument_jingle_bells" : "instrument_harp";
        if (!TCQ_Check(variable_global_get("__DB_SOUND")[_sound][1]==_soundKey,"expected native use sound "+_soundKey)) return;
        TCQ_Edge(true);
    }
    if (_t>110 && _t<149) variable_global_set("__K_USE_ITEM",true);
    if (_t==149) TCQ_Edge(false);
    if (_t==172) {
        if (!TCQ_Check(instance_exists(_n) && _n.team==_p.team && _n.netRegion==_p.netRegion && TCQ_ItemCount(_bell)==1,
            "held use summons one friendly native NPC and keeps manual")) return;
        show_debug_message("FIELD npc "+string([_n.npcID,_n.name,_n.x,_n.y,_n.hp,_n.maxHSpeed,_p.x,_p.y,_p.netRegion]));
        _q.shot="called";
        _q.first=_n;
        _q.lastX=_n.x; _q.lastY=_n.y;
    }
    if (_t==195) method(_p,asset_get_index("entity_goto"))(_p.x+160,_p.y);
    if (_t>=195 && _t<375) {
        if (!instance_exists(_n)) { TCQ_Check(false,"actor lost while walking");return; }
        var _step=point_distance(_n.x,_n.y,_q.lastX,_q.lastY);
        _q.maxStep=max(_q.maxStep,_step);
        // Native movement is integrated with __DT. A frame can span several
        // physics ticks while another region finishes loading.
        var _dt=variable_global_get("__DT");
        _q.maxPerTick=max(_q.maxPerTick,_step/max(1,_dt,_q.previousDt));
        _q.previousDt=_dt;
        if (_step>0.2) _q.steps++;
        _q.lastX=_n.x; _q.lastY=_n.y;
        if (_t==302) _q.shot="walking";
        if (_t mod 25==0) show_debug_message("FIELD travel "+string([_t,_p.x,_p.y,_n.x,_n.y,_n.gotoMoving,_n.hp,_q.maxStep]));
    }
    if (_t==375) {
        var _distance=point_distance(_p.x,_p.y,_n.x,_n.y);
        show_debug_message("FIELD walk "+string([_p.x,_p.y,_n.x,_n.y,_distance,_q.steps,_q.maxStep,_q.maxPerTick]));
        if (!TCQ_Check(_n==_q.first && _q.steps>=40 && _p.x>1580 && _distance<60 && _q.maxPerTick<5,"native walk follows player for at least 108 px without teleport")) return;
        method(_p,asset_get_index("entity_goto_stop"))();
        _p.canBeDamaged=false;
        _q.victim=TCQ_Call("create_mob")(_p.x+86,_p.y,1);
        var _m=_q.victim;
        _q.hp=_m.hp;
        show_debug_message("FIELD enemy "+string([_m,_m.mobID,_m.team,_m.isCritter,_m.canBeDamaged,_m.hp,_m.x,_m.y]));
    }
    if (_t>375 && _t<696 && instance_exists(_q.victim)) {
        var _m=_q.victim;
        if (_m.hp<_q.hp && !_q.hit) {
            _q.hit=true;
            _q.shot="hit";
            show_debug_message("FIELD first hit "+string([_t,_q.hp,_m.hp,_p.hp,_n.hp]));
        }
        if (_t==386) _q.shot="combat";
        if (_t mod 30==0) show_debug_message("FIELD health "+string([_t,_m.hp,_m.x,_m.y,_n.hp,_n.x,_n.y]));
    }
    if (_t==696) {
        if (!TCQ_Check(_q.hit || _q.died,"companion damages a hostile mob with player idle")) return;
        if (!TCQ_Check(_q.town==array_length(variable_global_get("WORLD_NPCS")),"no town slot taken")) return;
        TCQ_Edge(true);
    }
    if (_t==697 || _t==786) TCQ_Edge(false);
    if (_t==765 && !TCQ_Check(!instance_exists(_n) && TCQ_ItemCount(_bell)==1,"second use dismisses, manual reusable")) return;
    if (_t==785) TCQ_Edge(true);
    if (_t==845) {
        if (!TCQ_Check(instance_exists(_n) && _n!=_q.first,"same manual summons again")) return;
        if (!_q.oldOrders) {
            TCQ_Call("player_save")();
            TCQ_Call("world_save")();
        }
    }
    // An NPC can walk on after the last hit. Interact when the player
    // actually comes alongside, using the same proximity as ordinary play.
    if (_t>=990 && _t<1065 && !variable_struct_exists(_q,"spoke")) {
        var _reach=point_distance(_p.x,_p.y,_n.x,_n.y);
        if (_t mod 10==0) show_debug_message("FIELD approach "+string([_t,_p.x,_p.y,_n.x,_n.y,_reach]));
        if (_reach<20) {
            method(_p,asset_get_index("entity_goto_stop"))();
            show_debug_message("FIELD interaction distance "+string(_reach));
            _q.spoke=true;
            _n.interact(_p);
        } else if (!_p.gotoMoving || _t mod 15==0) {
            method(_p,asset_get_index("entity_goto"))(_n.x,_n.y);
        }
    }
    if (_t==1065 && !TCQ_Check(variable_struct_exists(_q,"spoke"),"player reached talking range")) return;
    if (_t==1088) {
        var _gui=instance_find(asset_get_index("objGUINPCController"),0);
        if (!TCQ_Check(instance_exists(_gui) && _gui.npc==_n && string_length(_gui.text)>0,"native NPC dialogue opens")) return;
        _q.shot="talk";
    }
    if (_q.oldOrders) {
        TCQ_OldOrder(_t);
        if (_t==1113) {
            var _d=instance_find(asset_get_index("objGUINPCController"),0);
            if (!TCQ_Check(instance_exists(_d) && string_pos("停火",_d.text)>0,"old-version dialogue confirms heal only")) return;
            _q.shot="old-orders";
        }
        if (_t==1120 || _t==1121) variable_global_set("__K_CANCEL_PRESSED",_t==1120);
        if (_t==1155) {
            TCQ_Call("player_save")();
            TCQ_Call("world_save")();
        }
    }
    if (_t==(_q.oldOrders ? 1300 : 1098)) {show_debug_message("QOLPROBE_DONE"); game_end();}
});
OnModDrawGUIEnd(function() {
    var _q=global.TCQ;
    if (_q.shot!="") {
        screen_save("@QA_GAME@"+_q.shot+".png");
        _q.shot="";
    }
});
