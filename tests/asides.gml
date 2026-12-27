// Fast-forward only the idle wait and posting interval. Each actual line
// goes through the normal eligibility check, localization and native HUD.
function TA_Fn(_key){return method(undefined,asset_get_index(_key));}
function TA_Check(_ok,_label){
    show_debug_message((_ok?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+_label);
    if(!_ok)game_end();
    return _ok;
}
OnModLoad(function(){global.TA={frame:0,tick:0,hits:[0,0,0,0],last:-1,shot:"",low:0,high:0};});
OnModUpdate(function(){
    var _q=global.TA;_q.frame++;
    if(_q.frame==25){
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@";_load.mainIslandName="@QA_WORLD_SLOT@";
        TA_Fn("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if(!instance_exists(_p)||!MINIMAP.initialized||_p.netRegion!=WORLD.currentRegion)return;
    _q.tick++;var _t=_q.tick,_s=global.TrailCompanion;
    if(_t<50)return;
    _p.inputAllowed=true;_p.canBeDamaged=false;
    if(_t==50){
        var _bag=variable_global_get("__INVENTORY");
        Container.Clear(_bag);
        TA_Fn("container_item_add_position")(0,0,"TrailCompanion@bell",_bag,1);
        _p.x=1560;_p.y=1752;_p.phyX=_p.x;_p.phyY=_p.y;
        TA_Fn("npc_set_amity")(_s.index,59);
    }
    if(_t==110||_t==111){
        variable_global_set("__MOUSE_WINDOW_X__",566);variable_global_set("__MOUSE_WINDOW_Y__",270);
        variable_global_set("__K_USE_ITEM_PRESSED",_t==110);variable_global_set("__K_USE_ITEM",_t==110);
        variable_global_set("__K_USE_ITEM_RELEASED",_t==111);
    }
    if(_t<315)return;
    var _round=(_t-315) div 5,_phase=(_t-315) mod 5;
    var _hud=instance_find(asset_get_index("objGUIIngameController"),0);
    if(_phase==0){
        if(_round==50)TA_Fn("npc_set_amity")(_s.index,60);
        if(_round==170){
            show_debug_message("TALK chat "+string([_q.low,_q.high,_q.hits]));
            if(!TA_Check(_q.low==50 && _q.high==120,"all simulated idle events reached the HUD"))return;
            if(!TA_Check(_q.last>=0,"original lines and public chat asides at 60 amity"))return;
            show_debug_message("QOLPROBE_DONE");game_end();return;
        }
        _hud.chat.data=[];
        _s.nextAmbient=0;
        variable_struct_remove(_s.spoken,"idle");
        _s.rest=2399.99;
    }
    if(_phase!=3)return;
    var _data=_hud.chat.data;
    if(array_length(_data)!=1){TA_Check(false,"expected one idle line "+string([_round,array_length(_data),_s.rest]));return;}
    var _text=_data[0].text, _markers=["如何叫醒","接着说","三局棋","天气很好"],_found=-1;
    for(var _i=0;_i<array_length(_markers);_i++)if(string_pos(_markers[_i],_text)>0)_found=_i;
    if(_round<50){
        if(_found>=0 || string_pos("检测到术思染经过",_text)==0){TA_Check(false,"non-stock chat at 59 "+_text);return;}
        _q.low++;
        if(_round==49){TA_Check(true,"all 50 idle lines at 59 amity stay in the original pool");_q.shot="low";}
        return;
    }
    _q.high++;
    if(_found>=0){
        if(string_pos("术思染",_text)>0 || _q.last==_found){TA_Check(false,"personalized or repeated rare line "+_text);return;}
        _q.last=_found;
        _q.hits[_found]++;
        if(_q.hits[_found]==1){show_debug_message("TALK chat event "+_text);_q.shot="chat-"+string(_found);}
    }else if(string_pos("检测到术思染经过",_text)==0) {TA_Check(false,"unexpected ordinary chat "+_text);return;}
});
OnModDrawGUIEnd(function(){var _q=global.TA;if(_q.shot!=""){screen_save("@QA_GAME@"+_q.shot+".png");_q.shot="";}});
