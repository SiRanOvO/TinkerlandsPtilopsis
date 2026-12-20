// Open the study from a real conversation. Drive the back button, Escape
// and a later independent gift click at the same positions as normal play.
function TSQ_Fn(_key){return method(undefined,asset_get_index(_key));}
function TSQ_Check(_ok,_label){
    show_debug_message((_ok?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+_label);
    if(!_ok)game_end();
    return _ok;
}
function TSQ_Mouse(_t,_at,_x,_y){
    if (_t<_at-3 || _t>_at+6)return;
    variable_global_set("__MOUSE_WINDOW_X__",_x);
    variable_global_set("__MOUSE_WINDOW_Y__",_y);
    variable_global_set("__K_MENU_LEFT_CLICK_PRESSED",_t==_at);
    variable_global_set("__K_MENU_LEFT_CLICK",_t>=_at&&_t<_at+4);
    variable_global_set("__K_MENU_LEFT_CLICK_RELEASED",_t==_at+4);
}
function TSQ_Input(_t){
    TSQ_Mouse(_t,252,602,275);
    TSQ_Mouse(_t,393,618,374);
    TSQ_Mouse(_t,447,602,275);
    TSQ_Mouse(_t,524,661,275);
    // Close while pressing the exact spot of the hidden native Gift action.
    // Keep the button held through Escape and release it several frames later.
    if (_t>=476 && _t<=488) {
        variable_global_set("__MOUSE_WINDOW_X__",661);
        variable_global_set("__MOUSE_WINDOW_Y__",275);
        variable_global_set("__K_MENU_LEFT_CLICK_PRESSED",_t==476);
        variable_global_set("__K_MENU_LEFT_CLICK",_t<486);
        variable_global_set("__K_MENU_LEFT_CLICK_RELEASED",_t==486);
        variable_global_set("__K_CANCEL_PRESSED",_t==478);
    }
    if(_t>=294&&_t<=363) {
        variable_global_set("__MOUSE_WINDOW_X__",display_get_gui_width()/2+13);
        variable_global_set("__MOUSE_WINDOW_Y__",display_get_gui_height()/2+59);
    }
}
OnModLoad(function(){
    global.TSQ={frame:0,tick:0,shot:""};
    ini_open("Ptilopsis.ini");ini_write_real("companion","chat",0);ini_close();
});
OnModDraw(function(){TSQ_Input(global.TSQ.tick);});
OnModUpdate(function(){
    var _q=global.TSQ; _q.frame++;
    if(_q.frame==25){
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@";_load.mainIslandName="@QA_WORLD_SLOT@";TSQ_Fn("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if(!instance_exists(_p)||!MINIMAP.initialized||_p.netRegion!=WORLD.currentRegion)return;
    _q.tick++;var _t=_q.tick;
    if(_t<50)return;
    _p.inputAllowed=true;_p.canBeDamaged=false;
    var _bag=variable_global_get("__INVENTORY"),_d=instance_find(asset_get_index("objGUINPCController"),0);
    if(_t==50){
        Container.Clear(_bag);
        TSQ_Fn("container_item_add_position")(0,0,"TrailCompanion@bell",_bag,1);
        _p.x=1560;_p.y=1752;_p.phyX=_p.x;_p.phyY=_p.y;
    }
    if(_t==110||_t==111){
        variable_global_set("__MOUSE_WINDOW_X__",566);variable_global_set("__MOUSE_WINDOW_Y__",270);
        variable_global_set("__K_USE_ITEM_PRESSED",_t==110);variable_global_set("__K_USE_ITEM",_t==110);
        variable_global_set("__K_USE_ITEM_RELEASED",_t==111);
    }
    if(_t==190){
        var _n=global.TrailCompanion.actor;
        _p.x=_n.x+13;_p.y=_n.y+6;_p.phyX=_p.x;_p.phyY=_p.y;_n.interact(_p);
    }
    TSQ_Input(_t);
    if(_t==221) {
        if(!TSQ_Check(instance_exists(_d)&&string_pos("请使用命令行完成您所需的操作",_d.text)>0,"introduction keeps the instruction together"))return;
        _q.line=_d.text;_q.shot="talk";
    }
    if(_t==251)_q.shot="skills-hover";
    if(_t==280){
        if(!TSQ_Check(instance_exists(_d)&&!_d.visible,"open skill list without closing the conversation"))return;
        _q.shot="skills";
    }
    if(_t==309)_q.shot="materials";
    if(_t==311)window_set_size(1280,720);
    if(_t==320)TSQ_Fn("change_language")(0);
    if(_t==346)_q.shot="english";
    if(_t==350)window_set_size(960,540);
    if(_t==363)TSQ_Fn("change_language")(7);
    if(_t==382)_q.shot="traditional";
    if(_t==420){
        if(!TSQ_Check(instance_exists(_d)&&_d.visible&&_d.text==_q.line,"return restores the same dialogue after language changes")) return;
        _q.shot="back";
    }
    if(_t==470&&!TSQ_Check(instance_exists(_d)&&!_d.visible,"second independent click reopens skills"))return;
    if (_t>=477&&_t<=487) {
        if (!instance_exists(_d)||_d.visible||instance_exists(asset_get_index("objGUINPCGiftController"))) {
            TSQ_Check(false,"gesture escaped to native gift at "+string(_t));return;
        }
    }
    if(_t==507&&!TSQ_Check(instance_exists(_d)&&_d.visible&&_d.text==_q.line,"Escape closes only the skill list"))return;
    if(_t==552){
        var _gift=instance_find(asset_get_index("objGUINPCGiftController"),0);
        if(!TSQ_Check(instance_exists(_gift)&&_gift.npcID==global.TrailCompanion.index,"next separate click opens native gift window"))return;
        show_debug_message("QOLPROBE_DONE");game_end();
    }
});
OnModDrawGUIEnd(function(){var _q=global.TSQ;if(_q.shot!=""){screen_save("@QA_GAME@"+_q.shot+".png");_q.shot="";}});
