// Fault injection is limited to the mod's own following field on a disposable copy.
// Exercise a normal on/off sequence before simulating a missing latest record.
function PF_Call(_name) { return method(undefined,asset_get_index(_name)); }
function PF_Check(_ok,_message) {
    show_debug_message((_ok?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+_message);
    if (!_ok) game_end();
    return _ok;
}
function PF_Orders() {
    var _info=variable_global_get("__PLAYER_INFO");
    var _fields=variable_struct_get_names(_info);
    for(var _i=0; _i<array_length(_fields); _i++) {
        var _field=_fields[_i];
        if(string_pos("TrailCompanion@sl1_",_field)==1) return variable_struct_get(_info,_field);
    }
    return undefined;
}
function PF_Use(_pressed) {
    variable_global_set("__MOUSE_WINDOW_X__",566);variable_global_set("__MOUSE_WINDOW_Y__",270);
    variable_global_set("__K_USE_ITEM_PRESSED",_pressed);
    variable_global_set("__K_USE_ITEM",_pressed);
    variable_global_set("__K_USE_ITEM_RELEASED",!_pressed);
}
OnModLoad(function(){
    global.PFC={frame:0,tick:0,reload:file_exists("@QA_GAME@second-run")};
});
OnModUpdate(function(){
    var _q=global.PFC;
    _q.frame++;
    if(_q.frame==24) {
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@"; _load.mainIslandName="@QA_WORLD_SLOT@";
        PF_Call("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p)||!MINIMAP.initialized||_p.netRegion!=WORLD.currentRegion)return;
    _p.canBeDamaged=false; _p.inputAllowed=true;
    _q.tick++;
    var _t=_q.tick,_s=global.TrailCompanion,_bag=variable_global_get("__INVENTORY");
    if (_t==50) {
        _p.x=1480;_p.phyX=_p.x;_p.y=1752;_p.phyY=_p.y;
        if (!_q.reload) {
            Container.Clear(_bag);
            PF_Call("container_item_add_position")(0,0,"TrailCompanion@bell",_bag,1);
        }
        if (!PF_Check(PF_Call("container_count_item")(_bag,"TrailCompanion@bell")==1,"one token in copied player inventory"))return;
    }
    if(!_q.reload) {
        if(_t==110||_t==210)PF_Use(true);
        if(_t==111||_t==211)PF_Use(false);
        if(_t==188 && !PF_Check(instance_exists(_s.actor),"hotbar use summoned under healthy record"))return;
        if(_t==283) {
            var _pair=PF_Orders();
            if(!PF_Check(!instance_exists(_s.actor) && is_struct(_pair) && is_struct(_pair.previous),"dismissal left an earlier record"))return;
            if(!PF_Check(json_parse(_pair.previous.body).data.active && !json_parse(_pair.current.body).data.active,"earlier record follows, latest has dismissed"))return;
            variable_struct_remove(_pair,"current");
            PF_Call("player_save")(); PF_Call("world_save")();
        }
        if (_t==448){show_debug_message("QOLPROBE_DONE");game_end();}
        return;
    }
    if (_t==75) {
        var _pair=PF_Orders();
        if (!PF_Check(is_struct(_pair) && is_struct(_pair.previous) && json_parse(_pair.previous.body).data.active,
            "prior active record survives restart"))return;
        // Object property order is not part of the saved record.
        var _old=json_parse(_pair.previous.body), _restored=json_parse(_pair.current.body);
        show_debug_message("PF restored records "+string([_pair.previous.body,_pair.current.body,_s.active,instance_exists(_s.actor)]));
        var _a=_old.data, _b=_restored.data;
        if (!PF_Check(_s.active && instance_exists(_s.actor) && _restored.version==_old.version &&
            _a.active==_b.active && _a.met==_b.met && _a.quiet==_b.quiet && _a.mastery==_b.mastery && _a.readyAt==_b.readyAt,
            "missing current record restores the previous companion automatically"))return;
    }
    if(_t==110||_t==310||_t==565||_t==710)PF_Use(true);
    if(_t==111||_t==311||_t==566||_t==711)PF_Use(false);
    if(_t==200 && !PF_Check(!_s.active && !instance_exists(_s.actor) && !json_parse(PF_Orders().current.body).data.active,
        "first use after recovery dismisses and persists the order"))return;
    if(_t==405) {
        var _pair=PF_Orders();
        if(!PF_Check(_s.active && instance_exists(_s.actor) && json_parse(_pair.current.body).data.active,
            "second use summons and updates the current record"))return;
        // Simulate another load without touching the player's original files.
        _q.deadline=date_current_datetime()+60/86400;
        var _data={active:true,quiet:true,mastery:2,met:true,readyAt:_q.deadline};
        var _body=json_stringify({version:1,data:_data});
        _pair.previous={body:_body,hash:sha1_string_utf8(_body)};
        _pair.current={};
        _s.player=noone;
    }
    if(_t==480) {
        if(!PF_Check(_s.active && instance_exists(_s.actor) && _s.quiet && _s.mastery==2 && _s.met &&
            _s.readyAt==_q.deadline && _s.nextCast>get_timer(),"restored orders retain tactics, rank, introduction and cooldown"))return;
        var _pair=PF_Orders();
        _pair.current={}; _pair.previous={};
        _q.bad=json_stringify(_pair);
        _s.player=noone;
    }
    if(_t==630) {
        if(!PF_Check(!_s.active && !instance_exists(_s.actor) && json_stringify(PF_Orders())==_q.bad,
            "unreadable pair remains unchanged after using the token"))return;
        if(!PF_Notice("无法恢复"))return;
        var _pair=PF_Orders(), _body=json_stringify({version:2,data:{active:true}});
        _pair.previous={body:_body,hash:sha1_string_utf8(_body)};
        _q.future=json_stringify(_pair);
        _s.player=noone;
    }
    if(_t==785) {
        if(!PF_Check(!_s.active && !instance_exists(_s.actor) && json_stringify(PF_Orders())==_q.future,
            "a later backup format is not downgraded or overwritten"))return;
        if(!PF_Notice("版本不兼容"))return;
        show_debug_message("QOLPROBE_DONE");game_end();
    }
});

function PF_Notice(_expected) {
    var _rows=instance_find(asset_get_index("objGUIIngameController"),0).chat.data;
    var _found=array_length(_rows)>0 && string_pos(_expected,_rows[array_length(_rows)-1].text)>0;
    return PF_Check(_found,"player receives a localized record warning "+_expected);
}
