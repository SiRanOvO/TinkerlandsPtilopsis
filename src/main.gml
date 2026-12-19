function TrailCompanion_Native(_name) {
    return method(undefined, asset_get_index(_name));
}

OnModLoad(function() {
    global.TrailCompanion = {
        actor:noone, player:noone, active:false, locale:-1, index:-1, cooldown:0,
        region:-1, island:"", recover:0, attack:0, art:undefined,
        settingsReady:false, voiceBank:undefined, channel:-1, voiceAt:0,
        treatments:TrailCompanion_Treatments(), mastery:0,
        amity:TrailCompanion_Native("npc_get_amity"), giftIcon:asset_get_index("sprGUIIngameIconGiftNPC"),
        quiet:false, readyAt:0, ritual:undefined, chime:0, pluck:0, pulses:0, triage:0,
        dialogue:noone, printed:"", printScale:0, dialogueLanguage:-1, visits:0, pressed:-1, hover:-1, npcUI:asset_get_index("objGUINPCController"),
        azure:make_color_rgb(84,211,255), ice:make_color_rgb(233,255,255),
        gold:make_color_rgb(255,199,98), mint:make_color_rgb(89,255,193),
        ink:make_color_rgb(49,38,98), voiceColor:make_color_rgb(160,237,255),
        hud:asset_get_index("objGUIIngameController"),
        codex:asset_get_index("objGUICodexController"),
        button:asset_get_index("sprGUIIngameNPCButtonGeneral"), check:asset_get_index("sprGUIIngameIconCheck"),
        tunes:asset_get_index("sprGUIIngameIconBardMusic"), bookOpen:false, returningToTalk:false,
        frame:asset_get_index("sprGUI9SliceWoodPaper"), card:asset_get_index("sprGUI9SliceSmallWood"),
        titleBar:asset_get_index("sprGUIIngameContainer9Slice"), measure:TrailCompanion_Native("scribble"),
        textScale:TrailCompanion_Native("draw_get_text_scale"),
        create:TrailCompanion_Native("create_npc"),
        dismiss:TrailCompanion_Native("npc_despawn"),
        online:TrailCompanion_Native("net_is_connected")
    };
});

function TrailCompanion_Register(_s,_content) {
    var _catalog=variable_global_get("__DB_NPC"), _f=variable_global_get("__STR_E_NPC_DATA");
    var _index=TrailCompanion_IndexRows(_catalog);
    var _base=_catalog[_index.scientist];
    var _row=array_create(array_length(_base));
    array_copy(_row,0,_base,0,array_length(_base));
    _row=TrailCompanion_ApplyModel(_row,_f,_s.art);
    var _zh=TrailCompanion_Chinese(), _key="TrailCompanion@partner";
    var _id=variable_struct_get(_index,_key) ?? array_length(_catalog);
    var _name=_zh ? "白面鸮" : "Ptilopsis";
    var _data=TrailCompanion_Lines(_zh);
    _s.words=_data.talk;
    _s.lines=_data.chat;
    TrailCompanion_RefreshChat(_s);
    _row[_f.id]=_id;
    _row[_f.key]=_key;
    _row[_f.name]=_name;
    _row[_f.names]=[[_name]];
    _row[_f.first_dialogue]=_s.words.onboard;
    _row[_f.texts]=[[_s.words.hello],[_s.words.lab]];
    _row=TrailCompanion_GiftProfile(_s,_row,_f,_catalog[_index.librarian]);
    _catalog[_id]=_row;
    // The native NPC tab scans up to the slot before the end of the table.
    // Keep a trailing empty slot, including when we register before loading a save.
    if (_id==array_length(_catalog)-1) array_push(_catalog,undefined);
    variable_global_set("__DB_NPC",_catalog);
    var _map=variable_global_get("__DICTIONARY_DB_NPC__");
    if (!ds_map_exists(_map,_key)) ds_map_add(_map,_key,_id);
    var _items=variable_global_get("__DB_ITEM"), _bell=_content.items[0].id;
    var _desc=_zh ? "翻开这本源石技艺工具书召唤白面鸮。再次使用使她离队。与她对话可切换战术。" :
        "Open this Arts manual to call Ptilopsis. Use again to dismiss her. Talk to her to change tactics.";
    var _sounds=TrailCompanion_IndexRows(variable_global_get("__DB_SOUND"));
    _items[_bell][E_ITEM_DATA.use_sound]=_sounds.instrument_harp;
    _items[_bell][E_ITEM_DATA.icon]=_s.art.manual;
    _items[_bell][E_ITEM_DATA.ingame_sprite]=_s.art.manual;
    _items[_bell][E_ITEM_DATA.description]=_desc;
    variable_global_set("__DB_ITEM",_items);
    if (_zh) {
        var _ensure=TrailCompanion_Native("font_ttf_ensure");
        _ensure(_name+_desc+_row[_f.lore]+string(_s.words)+string(_s.lines),variable_global_get("__FONTS").normalString);
    }
    _s.index=_id;
    _s.locale=_content.locale;
    if (instance_exists(_s.actor)) _s.actor.name=_name;
}

function TrailCompanion_Leave(_s) {
    TrailCompanion_ReleaseVoice(_s);
    if (instance_exists(_s.actor)) _s.dismiss(_s.index);
    _s.actor=noone;
    _s.cover=[];
    _s.walk=undefined;
    _s.stop=undefined;
    _s.chime=0;
    _s.pluck=0;
    _s.pulses=0;
    _s.dialogue=noone;
    _s.bookOpen=false;
    _s.returningToTalk=false;
}

function TrailCompanion_Arrive(_s,_p) {
    var _at=TrailCompanion_Landing(_p);
    var _n=_s.create(_at[0],_at[1],_s.index,_p.netRegion);
    if (!instance_exists(_n)) return false;
    _n.despawnEnabled=false;
    _n.draw="TrailCompanion_DrawActor";
    _s.facing=(_n.x>_p.x ? -1 : 1);
    _s.playTime=0;
    _s.breath=0;
    _s.walking=false;
    _s.stride=0;
    _s.prevX=_n.x;
    _s.prevY=_n.y;
    _s.actor=_n;
    _s.walk=method(_n,asset_get_index("entity_goto"));
    _s.stop=method(_n,asset_get_index("entity_goto_stop"));
    _s.region=_p.netRegion;
    _s.island=WORLD.name;
    _s.recover=0;
    _s.attack=0;
    _s.cover=[];
    _s.trail=[];
    _s.lastX=_n.x;
    _s.lastY=_n.y;
    _s.stuck=0;
    _s.rest=0;
    _s.standBy=0;
    _s.trackedX=_p.x;
    _s.trackedY=_p.y;
    return true;
}

function TrailCompanion_Ring(_player,_item) {
    var _s=global.TrailCompanion;
    if (_player!=MY_PLAYER || !TrailCompanion_SessionReady() || _s.cooldown>0) return false;
    var _enable=!_s.active;
    if (_enable && !TrailCompanion_Arrive(_s,_player)) return false;
    var _report=_enable && !_s.met && _s.chatEnabled;
    if (!TrailCompanion_SaveOrders(_s,_enable,_s.quiet,_s.readyAt,_report)) {
        if (_enable) TrailCompanion_Leave(_s);
        return false;
    }
    _s.cooldown=50;
    TrailCompanion_PageTurn(_s,_enable);
    if (_enable) {
        TrailCompanion_Discover(_s);
        var _duet=_s.personal && !_s.welcomed;
        _s.welcomed=true;
        _s.ritual.duet=_duet;
        if (_report) _s.replyPending=true;
        TrailCompanion_Say(_s,_report ? "onboard" : (_s.personal ? "ownerJoin" : "join"),10);
    } else {
        TrailCompanion_Say(_s,"leave",10);
        TrailCompanion_Leave(_s);
    }
    return true;
}

OnModUpdate(function() {
    var _s=global.TrailCompanion;
    if (!_s.settingsReady) TrailCompanion_RegisterSettings(_s);
    var _content=variable_global_get("__TrailCompanion_Content");
    if (_content.status!="ok" || is_undefined(_s.art)) return;
    if (_s.locale!=_content.locale) TrailCompanion_Register(_s,_content);
    var _p=MY_PLAYER;
    if (!instance_exists(_p) || !MINIMAP.initialized || WORLD.currentRegion!=_p.netRegion) return;
    if (_s.player!=_p) {
        TrailCompanion_Leave(_s);
        _s.player=_p;
        _s.visits=0;
        _s.talks=0;
        _s.lastAside="";
        _s.replyPending=false;
        _s.cooldown=0;
        _s.recover=0;
        _s.ritual=undefined;
        _s.spoken={};
        _s.nextAmbient=0;
        _s.lastBolt=-100;
        _s.welcomed=false;
        _s.fromRegion=-1;
        TrailCompanion_LoadOrders(_s);
        if (_s.met || _s.active) TrailCompanion_Discover(_s);
        _s.personal=TrailCompanion_Personal();
    }
    if (!_s.active && _s.cooldown<=0) return;
    if (_s.online() || variable_global_get("__PAUSE_ENTITIES") || _p.in_cutscene) return;
    var _dt=variable_global_get("__DT");
    _s.cooldown=max(0,_s.cooldown-_dt);
    _s.pluck=max(0,_s.pluck-_dt);
    // Use elapsed unpaused time for the musical interval. The engine's
    // movement step can be shorter than the frame during a slowdown.
    var _musicStep=delta_time*60/1000000;
    _s.chime=max(0,_s.chime-_musicStep);
    var _r=_s.ritual;
    if (!is_undefined(_r)) {
        _r.age+=_dt;
        if (_r.region!=_p.netRegion || _r.island!=WORLD.name || _p.isDead) _s.ritual=undefined;
        else if (_r.age>=50) {
            if (_r.enter && _r.duet && instance_exists(_s.actor) && !_s.walking && _s.playTime<=0) {
                _s.facing=_p.x<_s.actor.x ? -1 : 1;
                _s.playTime=68;
                _s.pluck=18;
                TrailCompanion_Voice(_s,3);
            }
            _s.ritual=undefined;
        }
        else if (_r.enter && _r.age<36) return;
    }
    if (!_s.active || _p.isDead) return;
    if (instance_exists(_s.actor) && (_s.region!=_p.netRegion || _s.island!=WORLD.name)) {
        _s.fromRegion=_s.region;
        _s.returning=_s.island!=WORLD.name && !WORLD.isRandomIsland;
        TrailCompanion_Leave(_s);
        // A region change first moves the player to the old coordinates, then
        // resolves walls. Pick the new landing after this movement pass.
        return;
    }
    if (!instance_exists(_s.actor)) {
        if (_s.recover>0) { _s.recover-=_dt; return; }
        if (TrailCompanion_Blocked(_p.x,_p.y)) return;
        if (!TrailCompanion_Arrive(_s,_p)) _s.recover=60;
        else if (_s.fromRegion>=0) {
            TrailCompanion_TravelLine(_s,_s.fromRegion);
            _s.fromRegion=-1;
        }
        return;
    }
    var _n=_s.actor;
    if (_n.isDead || _n.hp<=0) {
        TrailCompanion_Leave(_s);
        _s.recover=600;
        return;
    }
    // Closing a native dialogue re-enables the visitor AI. Keep this NPC's
    // independent one-second attack scan from overriding the player's order.
    _n.aiFindNearestMobTimer=_n.aiFindNearestMobTimerMax;
    // Only stationary, settled pairs may skip a path check. Movement or
    // knockback wakes the follower immediately. Check new walls every 6 ticks.
    var _moved=_p.x!=_s.trackedX || _p.y!=_s.trackedY;
    _s.standBy-=_dt;
    if (_s.standBy<=0 || _moved || _n.gotoMoving || _n.x!=_s.prevX || _n.y!=_s.prevY) {
        TrailCompanion_Follow(_s,_n,_p,_dt);
        _s.trackedX=_p.x;
        _s.trackedY=_p.y;
    }
    TrailCompanion_MovePose(_s,_n,_dt);
    _s.triage-=_s.pulses>0 ? _musicStep : _dt;
    if (_s.triage<=0) TrailCompanion_Care(_s,_n,_p);
    if (!_s.quiet && _s.chime<=0 && _s.pulses==0) {
        _s.attack-=_dt;
        if (_s.attack<=0) TrailCompanion_Assist(_s,_n,_p);
    }
    if (_s.walking || _s.playTime>0 || _moved) _s.rest=0;
    else if (_s.rest<2400) {
        _s.rest+=_dt;
        if (_s.rest>=2400 && _s.dialogue==noone) TrailCompanion_Say(_s,"idle",180,true);
    }
});
