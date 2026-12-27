function TrailCompanion_Native(_name) {
    return method(undefined, asset_get_index(_name));
}

OnModLoad(function() {
    global.TrailCompanion = {
        actor:noone, player:noone, active:false, locale:-1, index:-1, cooldown:0, orderIssue:"",
        region:-1, island:"", recover:0, attack:0, art:undefined,
        settingsReady:false, voiceBank:{}, voiceFile:undefined, voiceTable:json_parse(@VOICE_TABLE@),
        channel:-1, voiceAt:0, releasePending:false, music:undefined, nextMix:0,
        treatments:TrailCompanion_Treatments(), mastery:0,
        amity:TrailCompanion_Native("npc_get_amity"), giftIcon:asset_get_index("sprGUIIngameIconGiftNPC"),
        isDay:TrailCompanion_Native("world_is_day"), recentTopic:"", afterDeath:false,
        quiet:false, readyAt:0, ritual:undefined, chime:0, pluck:0, pulses:0, triage:0,
        dialogue:noone, printed:"", printScale:0, dialogueLanguage:-1, visits:0, pressed:-1, hover:-1, npcUI:asset_get_index("objGUINPCController"),
        azure:make_color_rgb(84,211,255), ice:make_color_rgb(233,255,255),
        gold:make_color_rgb(255,199,98), mint:make_color_rgb(89,255,193),
        ink:make_color_rgb(49,38,98), voiceColor:make_color_rgb(160,237,255),
        hud:asset_get_index("objGUIIngameController"),
        button:asset_get_index("sprGUIIngameNPCButtonGeneral"), check:asset_get_index("sprGUIIngameIconCheck"),
        tunes:asset_get_index("sprGUIIngameIconBardMusic"), bookOpen:false, returningToTalk:false,
        lookup:undefined, materialHover:-1, materialPress:-1,
        frame:asset_get_index("sprGUI9SliceWoodPaper"), card:asset_get_index("sprGUI9SliceSmallWood"),
        titleBar:asset_get_index("sprGUIIngameContainer9Slice"), measure:TrailCompanion_Native("scribble"),
        textScale:TrailCompanion_Native("draw_get_text_scale"),
        create:TrailCompanion_Native("create_npc"),
        dismiss:TrailCompanion_Native("npc_despawn"),
        online:TrailCompanion_Native("net_is_connected")
    };
    TrailCompanion_Listen("mob.death","victory",TrailCompanion_FirstWin);
    TrailCompanion_Listen("player.death","reunion",function(_player) {
        var _s=global.TrailCompanion;
        _s.afterDeath=_s.active && _s.player==_player;
    });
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
    var _desc=_zh ? "召唤白面鸮或让她离队。" : "Summon or dismiss Ptilopsis.";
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

// A later update callback can change language and clear the item dictionary
// before the native tooltip draws. Rebind the key in that same frame.
OnModDrawGUIEnd(function() {
    var _content=variable_global_get("__TrailCompanion_Content");
    if (_content.status!="ok" || _content.locale==variable_global_get("__LANG_ENUM")) return;
    _content.status=TrailCompanion_ContentLanguage(_content);
    if (_content.status!="ok") show_debug_message("SIRAN_CONTENT_FAIL TrailCompanion "+_content.status);
});

// Inventory instances copy the item row on creation. A save can load before
// ModList finishes and the tooltip can already show the updated database row.
function TrailCompanion_RefreshTokens(_entry) {
    var _bag=variable_global_get("__INVENTORY");
    var _row=variable_global_get("__DB_ITEM")[_entry.id];
    var _width=Container.GetWidth(_bag), _height=Container.GetHeight(_bag);
    var _fields=[E_ITEM_DATA.name,E_ITEM_DATA.description,E_ITEM_DATA.icon,E_ITEM_DATA.ingame_sprite];
    for (var _x=0; _x<_width; _x++) {
        for (var _y=0; _y<_height; _y++) {
            var _item=Container.GetItem(_bag,_x,_y);
            if (is_undefined(_item) || Item.GetProperty(_item,E_ITEM_DATA.id)!=_entry.key) continue;
            for (var _i=0; _i<array_length(_fields); _i++) {
                var _field=_fields[_i];
                if (Item.GetProperty(_item,_field)!=_row[_field]) Item.SetProperty(_item,_field,_row[_field]);
            }
        }
    }
}

function TrailCompanion_Leave(_s) {
    // Despawn immediately, but keep the PCM alive through the last syllable.
    if (TrailCompanion_LineBusy(_s)) _s.releasePending=true;
    else TrailCompanion_ReleaseVoice(_s);
    if (instance_exists(_s.actor)) _s.dismiss(_s.index);
    _s.actor=noone;
    _s.cover=[];
    _s.walk=undefined;
    _s.stop=undefined;
    _s.chime=0;
    _s.pluck=0;
    _s.pulses=0;
    _s.dialogue=noone;
    _s.lookup=undefined;
    _s.bookOpen=false;
    _s.returningToTalk=false;
}

function TrailCompanion_Arrive(_s,_p) {
    var _at=TrailCompanion_Landing(_p);
    var _n=_s.create(_at[0],_at[1],_s.index,_p.netRegion);
    if (!instance_exists(_n)) return false;
    _n.despawnEnabled=false;
    // Native visitor HP persists across encounters. Only the summoned
    // companion is exempt from enemy hits, never the player or other NPCs.
    _n.canBeDamaged=false;
    _n.sndDoesStepSound=false;
    _n.draw="TrailCompanion_DrawActor";
    _s.facing=(_n.x>_p.x ? -1 : 1);
    _s.playTime=0;
    _s.breath=0;
    _s.walking=false;
    _s.stride=0;
    _s.prevX=_n.x;
    _s.prevY=_n.y;
    _s.actor=_n;
    _s.daylight=_s.isDay();
    _s.releasePending=false;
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

OnModUpdate(function() {
    var _s=global.TrailCompanion;
    if (_s.channel!=-1) TrailCompanion_UpdateVoice(_s);
    if (!_s.settingsReady) TrailCompanion_RegisterSettings(_s);
    var _content=variable_global_get("__TrailCompanion_Content");
    if (_content.status!="ok" || is_undefined(_s.art)) return;
    var _languageChanged=_s.locale!=_content.locale;
    if (_languageChanged) TrailCompanion_Register(_s,_content);
    var _p=MY_PLAYER;
    if (!instance_exists(_p) || !MINIMAP.initialized || WORLD.currentRegion!=_p.netRegion) return;
    var _newPlayer=_s.player!=_p;
    if (_newPlayer || _languageChanged) {
        // Do not cache an unavailable record as a new character during respawn.
        if (_p.isDead || _s.online()) return;
        TrailCompanion_RefreshTokens(_content.items[0]);
    }
    if (_newPlayer) {
        TrailCompanion_Leave(_s);
        _s.player=_p;
        _s.visits=0;
        _s.talks=0;
        _s.lastAside="";
        _s.replyPending=false;
        _s.recentTopic="";
        _s.afterDeath=false;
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
            }
            _s.ritual=undefined;
        }
        else if (_r.enter && _r.age<36) return;
    }
    if (!_s.active) return;
    var _changedArea=_s.region!=_p.netRegion || _s.island!=WORLD.name;
    if (_p.isDead || _changedArea) _s.pulses=0;
    if (_p.isDead) return;
    if (_changedArea && instance_exists(_s.actor)) {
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
    if (_s.afterDeath && _p.hp>0) {
        _s.afterDeath=false;
        TrailCompanion_Moment(_s,"revived");
    }
    _s.triage-=_s.pulses>0 ? _musicStep : _dt;
    if (_s.triage<=0) {
        TrailCompanion_Care(_s,_n,_p);
        TrailCompanion_TimeGreeting(_s,_p);
        if (_s.present.item!="") TrailCompanion_DeliverPresent(_s,_p,_n);
    }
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
