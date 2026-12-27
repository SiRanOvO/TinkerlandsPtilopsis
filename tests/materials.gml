// Enter via the hotbar, NPC dialogue and both live material cards.
function TMJ_Check(_ok,_label) {
    show_debug_message((_ok?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+_label);
    if (!_ok) game_end();
    return _ok;
}
function TMJ_Point(_x,_y,_at=0) {
    var _t=global.TMJ.tick;
    variable_global_set("__MOUSE_WINDOW_X__",_x);
    variable_global_set("__MOUSE_WINDOW_Y__",_y);
    variable_global_set("__K_MENU_LEFT_CLICK_PRESSED",_t==_at);
    variable_global_set("__K_MENU_LEFT_CLICK",_t>=_at && _t<_at+4);
    variable_global_set("__K_MENU_LEFT_CLICK_RELEASED",_t==_at+4);
    variable_global_set("__K_INVENTORY_PICKUP_ITEM_PRESSED",_t==_at);
    variable_global_set("__K_INVENTORY_PICKUP_ITEM_RELEASED",_t==_at+4);
}
function TMJ_Input(_t) {
    if (_t<220) return;
    if (_t>=770 && _t<850) {
        if (_t<785) TMJ_Point(558,275,774);
        else if (_t<795) TMJ_Point(370,325);
        else if (_t<812) TMJ_Point(370+(_t-795)*23,325+(_t-795)*5);
        else if (_t<830) TMJ_Point(761,408,815);
        else TMJ_Point(618,374,838);
        variable_global_set("__K_CANCEL_PRESSED",_t==830);
        return;
    }
    if (_t>=850) {TMJ_Point(635,275,860);return;}
    if (_t>=530) {
        var _step=(_t-530) mod 40, _index=(_t-530) div 40;
        var _rows=[0,1,-1,0,1,2];
        var _row=_rows[_index];
        if (_row<0 || _step<6) TMJ_Point(635,275,_row<0?_t-_step+10:0);
        else if (_step<10) TMJ_Point(622,300);
        else if (_step<26) TMJ_Point(505,396+27*_row,_t-_step+13);
        else TMJ_Point(100,150,_t-_step+28);
        return;
    }
    if (_t<250) TMJ_Point(558,275,230);
    else if (_t<270) TMJ_Point(530,325);
    else if (_t<280) TMJ_Point(684,325);
    else if (_t<300) TMJ_Point(764,328,290);
    else if (_t<325) TMJ_Point(662,275,310);
    else if (_t<340) TMJ_Point(530,325);
    else if (_t<365) TMJ_Point(754,355,348);
    else if (_t<376) TMJ_Point(538,135,368);
    else if (_t<391) TMJ_Point(650,275);
    else if (_t<415) TMJ_Point(618,374,397);
    else if (_t<439) TMJ_Point(635,275);
    else if (_t<446) TMJ_Point(622,300);
    else if (_t<468) TMJ_Point(502,395,457);
    else if (_t<489) TMJ_Point(635,275,478);
    else if (_t<520) TMJ_Point(635,275,496);
    else TMJ_Point(550,420);
    variable_global_set("__K_CANCEL_PRESSED",_t==312 || _t==381 || _t==480);
}
OnModLoad(function(){global.TMJ={frame:0,tick:0,shot:"",linked:environment_get_variable("TC_EXPECT_JEI")=="1"};});
OnModDraw(function(){TMJ_Input(global.TMJ.tick);});
OnModUpdate(function(){
    var _q=global.TMJ, _s=global.TrailCompanion;
    _q.frame++;
    if (_q.frame==25) {
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@"; _load.mainIslandName="@QA_WORLD_SLOT@";
        method(undefined,asset_get_index("game_load_save"))("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p) || !MINIMAP.initialized || _p.netRegion!=WORLD.currentRegion) return;
    _p.inputAllowed=true; _p.canBeDamaged=false;
    var _bag=variable_global_get("__INVENTORY"), _jei=ModInstance.Find("jei");
    if (_q.frame>5100) {TMJ_Check(false,"timeout");return;}
    if (_q.tick==299 && _q.linked && !_jei.catalogReady) return;
    _q.tick++;
    var _t=_q.tick;
    if (_t==50) {
        Container.Clear(_bag);
        var _add=method(undefined,asset_get_index("container_item_add_position"));
        _add(0,0,"TrailCompanion@bell",_bag,1);
        _add(1,0,1624,_bag,6);
        _add(2,0,2779,_bag,3);
        _add(3,0,1228,_bag,8); _add(4,0,1945,_bag,6);
        _add(5,0,1327,_bag,1); _add(6,0,1232,_bag,1);
        _add(7,0,1233,_bag,1); _add(8,0,1234,_bag,1);
        method(undefined,asset_get_index("npc_set_amity"))(_s.index,100);
        Entity.SetPosition(_p,1560,1752);
        _q.stock=Container.Export(_bag);
    }
    if (_t==110 || _t==111) {
        variable_global_set("__MOUSE_WINDOW_X__",566);
        variable_global_set("__MOUSE_WINDOW_Y__",270);
        variable_global_set("__K_USE_ITEM_PRESSED",_t==110);
        variable_global_set("__K_USE_ITEM",_t==110);
        variable_global_set("__K_USE_ITEM_RELEASED",_t==111);
    }
    if (_t==190) {
        Entity.SetPosition(_p,_s.actor.x+13,_s.actor.y+6);
        _s.actor.interact(_p);
    }
    TMJ_Input(_t);
    if (_t<220) return;
    var _d=instance_find(asset_get_index("objGUINPCController"),0);
    if (_t==220) {
        if (!TMJ_Check(instance_exists(_d) && ModInstance.Exists(_jei)==_q.linked,"dialogue and expected mod selection")) return;
        _q.dialog=_d;
        _q.line=_d.text;
        if (_q.linked) {
            _q.search=_jei.search;
            _q.selected=_jei.selected;
        }
    }
    if (_t==287) _q.shot="material-hover";
    if (_t==299 && !_q.linked) {
        if (!TMJ_Check(_s.bookOpen && is_undefined(_s.lookup) && Container.Export(_bag)==_q.stock,"standalone skills and stock")) return;
        _q.tick=390;
        return;
    }
    if (_q.linked && (_t==305 || _t==365 || _t==473)) {
        var _id=(_t==365 ? 2779 : 1624);
        if (!TMJ_Check(_d==_q.dialog && !_d.visible && is_struct(_s.lookup) && _s.lookup.view.selected==_id &&
            !_jei.open && !_jei.detailOpen && Container.Export(_bag)==_q.stock,"material detail "+string(_id)+" without payment")) return;
        _q.shot=_t==305?"drop":(_t==365?"recipe":"training-drop");
    }
    if (_t==377) {
        var _id=_s.lookup.view.selected;
        var _recipe=variable_struct_get(_jei.byItem,"2779")[0];
        if (!TMJ_Check(_id!=2779 && _id==_recipe.groups[2].ids[0],"recipe ingredient opens in the same window")) return;
        _q.shot="ingredient";
    }
    if (_t==321 || _t==387) {
        if (!TMJ_Check(_d==_q.dialog && !_d.visible && _s.bookOpen && is_undefined(_s.lookup) &&
            !instance_exists(asset_get_index("objGUINPCGiftController")),"Escape returns only to skills")) return;
    }
    if (_t==431) _q.shot="training";
    if (_t==432 && !_q.linked) _q.tick=488;
    if (_t==492) {
        if (!TMJ_Check(_d==_q.dialog && _d.visible && _d.text==_q.line && Container.Export(_bag)==_q.stock,
            "held gesture over training cannot spend materials")) return;
        _q.shot="returned";
    }
    if (_t==525) {
        var _count=method(undefined,asset_get_index("container_count_item"));
        if (!TMJ_Check(_count(_bag,1624)==0 && _count(_bag,2779)==0 && string_pos("新数据",_d.text)>0,
            "next independent click pays exactly one rank")) return;
        if (!_q.linked) {show_debug_message("QOLPROBE_DONE");game_end();return;}
        _q.stock=Container.Export(_bag);
    }
    if (_t>=530 && _t<850) {
        var _step=(_t-530) mod 40, _index=(_t-530) div 40;
        if (_t>=770) {
            if (_t==814) _q.shot="diagonal";
            _step=_t-800;
            _index=6;
        }
        var _ids=[1228,1945,-1,1327,1232,1233,1234];
        var _source=["chest_tricolor_rainbow","living_secret","","carpenter","boss_tricroma_red","boss_tricroma_blue","boss_tricroma_yellow"];
        if (_step==23 && _ids[_index]>0) {
            if (!TMJ_Check(is_struct(_s.lookup) && _s.lookup.view.selected==_ids[_index] && Container.Export(_bag)==_q.stock,
                "query material "+string(_ids[_index])+" with original stock")) return;
            var _view=_s.lookup.view;
            var _l=JEI_Layout(_view,display_get_gui_width(),display_get_gui_height());
            var _found=false;
            for (var _i=0;_i<array_length(_l.sourceSlots);_i++) {
                if (_l.sourceSlots[_i].source.key==_source[_index]) _found=true;
            }
            if (!TMJ_Check(_found,"visible source "+_source[_index])) return;
            _q.shot="source-"+string(_ids[_index]);
        }
        if ((_step==37 && _index<6) || _t==849) {
            if (!TMJ_Check(_d==_q.dialog && _d.visible && is_undefined(_s.lookup),"dialogue restored")) return;
            if (_ids[_index]<0) _q.stock=Container.Export(_bag);
        }
    }
    if (_t==880) {
        if (!TMJ_Check(string_pos("系统更新已完成",_d.text)>0 && _jei.selected==_q.selected && _jei.search==_q.search,
            "third training complete and JEI search and selection preserved")) return;
        show_debug_message("QOLPROBE_DONE");game_end();
    }
});
OnModDrawGUIEnd(function(){
    var _q=global.TMJ;
    if (_q.shot!="") {screen_save("@QA_GAME@"+_q.shot+".png");_q.shot="";}
});
