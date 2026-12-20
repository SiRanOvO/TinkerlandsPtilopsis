function TCW_Call(_key) {return method(undefined,asset_get_index(_key));}
function TCW_Check(_ok,_message) {
    show_debug_message((_ok?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+_message);
    if (!_ok) game_end();
    return _ok;
}
OnModLoad(function(){
    global.TCW={frame:0,tick:0,shot:""};
    // An earlier ZIP in ModList's history makes it compact the spare rows.
    if (variable_global_exists("__ML_UPDATE__")) {
        ini_open("modlist.ini");
        if (!ini_key_exists("items","_list")) {
            ini_write_string("items","_list","OldWorkshop");
            ini_write_string("items","OldWorkshop","OldWorkshop@removed");
        }
        ini_close();
    }
});
function TCW_Input() {
    var _t=global.TCW.tick;
    if (_t<166 || (_t>189 && _t<211)) return;
    var _hover=_t>=211, _z=GUI_SCALE/1.5;
    variable_global_set("__MOUSE_WINDOW_X__",round(display_get_gui_width()/2+(_hover?-150:169)*_z));
    variable_global_set("__MOUSE_WINDOW_Y__",round(display_get_gui_height()/2+(_hover?59:-26)*_z));
    if (_hover) return;
    variable_global_set("__K_MENU_LEFT_CLICK_PRESSED",_t==177);
    variable_global_set("__K_MENU_LEFT_CLICK",_t>=177 && _t<180);
    variable_global_set("__K_MENU_LEFT_CLICK_RELEASED",_t==180);
}
OnModDraw(function() { TCW_Input(); });
OnModUpdate(function(){
    var _q=global.TCW;
    _q.frame++;
    if (_q.frame==23) {
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@"; _load.mainIslandName="@QA_WORLD_SLOT@";
        TCW_Call("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p) || !MINIMAP.initialized || WORLD.currentRegion!=_p.netRegion) return;
    _q.tick++;
    TCW_Input();
    var _bag=variable_global_get("__INVENTORY");
    if (_q.tick==80) {
        Container.Clear(_bag);
        var _add=TCW_Call("container_item_add_position");
        _add(1,0,1322,_bag,1); _add(2,0,962,_bag,4);
        _add(3,0,36,_bag,2);   _add(4,0,1788,_bag,3);
        _add(5,0,153,_bag,3);  _add(6,0,154,_bag,3);
        var _world=TCW_Call("world_get_interactable_id_ij");
        var _instance=TCW_Call("world_get_interactable_instance_ij");
        for (var _dy=-20;_dy<=20;_dy++) {
            for (var _dx=-22;_dx<=22;_dx++) {
                var _i=floor(_p.x/16)+_dx, _j=floor(_p.y/16)+_dy;
                if (_world(_i,_j)!=E_INTERACTABLES.working_table) continue;
                var _bench=_instance(_i,_j);
                if (!instance_exists(_bench)) continue;
                _p.x=_bench.x; _p.y=_bench.y+19; _p.phyX=_p.x; _p.phyY=_p.y;
                _q.bench=_bench;
                show_debug_message("BENCH position "+string([_i,_j,_bench.x,_bench.y]));
                return;
            }
        }
        TCW_Check(false,"no ordinary working table near player");
    }
    if (_q.tick==125) _q.bench.interact(_p);
    if (_q.tick==146) {
        var _gui=instance_find(asset_get_index("objGUICraftingController"),0);
        if (!TCW_Check(instance_exists(_gui),"ordinary workbench interaction opens the native crafting menu")) return;
        var _rows=variable_global_get("__DB_RECIPE");
        for (var _i=0;_i<array_length(_gui.recipes);_i++) {
            var _r=_gui.recipes[_i];
            if (_rows[_r][1]!="TrailCompanion@make_bell") continue;
            var _name=TCW_Call("db_item")(_rows[_r][2],E_ITEM_DATA.name);
            show_debug_message("BENCH product "+string([_rows[_r][2],_name,display_get_gui_width(),display_get_gui_height(),GUI_SCALE]));
            if (!TCW_Check(_name=="白面鸮的信物","workbench preview resolves to the named token")) return;
            _gui.selectedItem=_i;
            show_debug_message("BENCH selected "+string([_i,_r,TCW_Call("recipe_is_unlocked")(_r),TCW_Call("craft_can_craft_item")(_r)]));
            var _available=_rows[_r][6] || TCW_Call("recipe_is_unlocked")(_r);
            TCW_Check(_available && TCW_Call("craft_can_craft_item")(_r),"manual selectable and craftable with the stated materials");
            return;
        }
        TCW_Check(false,"missing manual in workbench list");
    }
    if (_q.tick==173) _q.shot="recipe";
    if (_q.tick==206) {
        _q.shot="crafted";
        var _count=TCW_Call("container_count_item")(_bag,"TrailCompanion@bell");
        if (!TCW_Check(_count==1,"native craft button delivers one manual")) return;
    }
    if (_q.tick==262) {
        // The native tooltip draws after OnModDrawGUIEnd. Capture the finished frame.
        screen_save("@QA_GAME@hover.png");
        var _item=Container.GetItem(_bag,0,0);
        if (!TCW_Check(Item.GetProperty(_item,E_ITEM_DATA.id)=="TrailCompanion@bell" &&
            Item.GetProperty(_item,E_ITEM_DATA.name)=="白面鸮的信物" &&
            Item.GetProperty(_item,E_ITEM_DATA.description)=="召唤白面鸮或让她离队。",
            "hovering the crafted token for 50 frames preserves its name and description")) return;
        show_debug_message("QOLPROBE_DONE");game_end();
    }
});
OnModDrawGUIEnd(function(){
    var _q=global.TCW;
    if (_q.shot!="") {
        screen_save("@QA_GAME@"+_q.shot+".png");
        _q.shot="";
    }
});
