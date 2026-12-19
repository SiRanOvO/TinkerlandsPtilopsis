// The NPC and the HUD share one introduction. Localize only on registration.
function TrailCompanion_Lines(_zh) {
    var _data=json_parse(_zh ? @LINES_ZH@ : @LINES_EN@);
    _data.chat.prefix=_zh ? "白面鸮：" : "Ptilopsis: ";
    return _data;
}

function TrailCompanion_TalkTo(_s) {
    if (!instance_exists(_s.actor) || !_s.active) return noone;
    var _d=instance_find(_s.npcUI,0);
    if (!instance_exists(_d) || _d.npc!=_s.actor || _d.exitPressed || _d.afterFrame<2) return noone;
    return _d;
}

function TrailCompanion_Topic(_s) {
    var _p=MY_PLAYER;
    // With chat turned off the first spoken introduction belongs here instead.
    if (!_s.met) {
        _s.replyPending=TrailCompanion_SaveOrders(_s,true,_s.quiet,_s.readyAt,true);
        return "onboard";
    }
    if (_s.quiet && _s.visits==1) return "quiet";
    if (_s.pulses>0) return "care";
    if (_p.hp*2<=_p.hpMax) return _s.nextCast>get_timer() ? "charging" : "care";
    if (_p.netRegion==1) return "sea";
    if (_p.netRegion==2) return "cave";
    if (_s.nextCast>get_timer()) return "recovered";
    if (get_timer()/1000000-_s.lastBolt<6) return "battle";
    if (WORLD.isRandomIsland) return "shore";
    if (_s.replyPending) {
        _s.replyPending=false;
        return _s.personal ? "ownerHello" : "hello";
    }
    var _aside=TrailCompanion_Aside(_s);
    if (_aside!="") return _aside;
    var _topics=["nap","sleep","lab","joke","optimize",_s.personal ? "ownerHello" : "hello"];
    if (_s.level>0) array_push(_topics,"speech");
    if (_s.full) array_push(_topics,_s.personal ? "ownerTrust" : "trust");
    var _key=_topics[_s.talks mod array_length(_topics)];
    _s.talks++;
    return _key;
}

// NPC actions are laid out right-to-left, with the icon after the text.
// Keep the stock gift widget and its callback on the far right.
function TrailCompanion_Actions(_s) {
    var _z=GUI_SCALE, _x=display_get_gui_width()/2, _y=display_get_gui_height()/2;
    var _cn=TrailCompanion_Chinese();
    var _right=_x+142.5*_z, _top=_y-1.5*_z;
    var _layout=[], _cost=TrailCompanion_Offering(_s);
    if (!is_undefined(_cost)) {
        var _w=(_cn?56.5:61)*_z;
        _layout[2]=[round(_right-_w),round(_top),round(_w),round(12*_z)];
        _right-=_w+3*_z;
    } else {
        _layout[2]=undefined;
        if (!_s.full) _right-=(_cn?42.5:40)*_z;
    }
    var _widths=_cn ? [56.5,56.5,0,39.5] : [54,60,0,47];
    var _indices=[3,1,0];
    for (var _i=0;_i<3;_i++) {
        var _k=_indices[_i], _w=_widths[_k]*_z;
        _layout[_k]=[round(_right-_w),round(_top),round(_w),round(12*_z)];
        _right-=_w+3*_z;
    }
    return _layout;
}

function TrailCompanion_OrdersInput(_s,_d) {
    var _mx=variable_global_get("__MOUSE_WINDOW_X__"), _my=variable_global_get("__MOUSE_WINDOW_Y__");
    _s.hover=-1;
    for (var _i=0;_i<4;_i++) {
        var _rect=_s.actions[_i];
        if (!is_undefined(_rect) && TrailCompanion_Hit(_mx,_my,_rect)) _s.hover=_i;
    }
    if (variable_global_get("__K_MENU_LEFT_CLICK_PRESSED")) _s.pressed=_s.hover;
    if (!variable_global_get("__K_MENU_LEFT_CLICK_RELEASED")) return;
    var _choice=_s.pressed;
    _s.pressed=-1;
    if (_choice<0 || _choice!=_s.hover) return;
    if (_choice==3) {
        _s.bookOpen=true;
        _s.hover=-1;
        _d.visible=false;
        return;
    }
    if (_choice==2) {
        var _result=TrailCompanion_GiveOffering(_s);
        if (_result=="ok") {
            _s.topic="mastery"+string(_s.mastery);
            _s.noticeUntil=0;
            _s.actions=TrailCompanion_Actions(_s);
            _s.hover=-1;
        } else {
            _s.notice=_result;
            _s.noticeUntil=get_timer()+2400000;
        }
        return;
    }
    if (_s.quiet==(_choice==1)) return;
    if (TrailCompanion_SaveOrders(_s,true,_choice==1,_s.readyAt)) {
        _s.topic=_s.quiet ? "quiet" : "cover";
        TrailCompanion_Say(_s,_s.quiet ? "hold" : "guard",5);
        TrailCompanion_Voice(_s,1);
        _s.pluck=0;
        if (_s.chime<=0) _s.playTime=0;
    }
}

OnModDrawEnd(function() {
    var _s=global.TrailCompanion;
    if (!_s.active || (_s.dialogue==noone && !instance_exists(_s.npcUI))) return;
    var _d=TrailCompanion_TalkTo(_s);
    if (_s.dialogue!=_d || _s.dialogueLanguage!=_s.locale) {
        if (_s.dialogue!=_d) {
            _s.bookOpen=false;
            _s.returningToTalk=false;
            _s.noticeUntil=0;
            if (instance_exists(_d)) {
                _s.topic=TrailCompanion_BondDialogue(_s,_d);
                TrailCompanion_Voice(_s,(_s.topic=="nap" || _s.topic=="asideNap") ? 2 : 0);
            }
        }
        _s.dialogue=_d;
        _s.dialogueLanguage=_s.locale;
        _s.pressed=-1;
        if (instance_exists(_d)) {
            TrailCompanion_GiftAction(_s,_d);
            _s.actions=TrailCompanion_Actions(_s);
        }
    }
    if (!instance_exists(_d)) return;
    if (_s.bookOpen) TrailCompanion_StudyInput(_s,_d);
    else TrailCompanion_OrdersInput(_s,_d);
    // Draw complete lines once, with their measured scale. Restore the text
    // after the native draw so the controller still exposes its dialogue.
    if (!_s.bookOpen) _d.text="";
});

function TrailCompanion_OrderButton(_s,_index,_label,_icon) {
    var _z=GUI_SCALE, _r=_s.actions[_index];
    var _hot=_s.hover==_index, _down=_hot && _s.pressed==_index;
    var _mid=round(_r[1]+_r[3]/2)+(_down?1:0);
    draw_sprite_stretched(_s.button,_down?2:(_hot?1:0),_r[0],_r[1],_r[2],_r[3]);
    GUI.DrawText(_r[0]+3*_z,_mid,_label,4,_hot?_s.gold:c_white,1,_z);
    draw_sprite_ext(_icon,0,round(_r[0]+_r[2]-8*_z),_mid,_z,_z,0,c_white,1);
}

function TrailCompanion_SkillLine(_s,_wait,_playing,_gift) {
    var _w=_s.words;
    if (get_timer()<_s.noticeUntil) return variable_struct_get(_w,_s.notice);
    if (_s.hover==2 && !is_undefined(_gift)) {
        var _next=_s.treatments[_s.level+1];
        return _w.enkephalin+_w.mastery+string(_s.mastery+1)+"   "+TrailCompanion_Number(_next.health*100)+"%"+_w.restore+"   "+_w.cooldown+string(_next.cooldown)+_w.seconds;
    }
    var _skill=_playing ? _s.phrase : _s.skill;
    var _name=_skill==_s.treatments[0] ? _w.basic : _w.enkephalin;
    if (_s.mastery>0 && _skill==_s.skill) _name+=_w.mastery+string(_s.mastery);
    if (_playing) return _name+"   "+string(_skill.notes-_s.pulses)+" / "+string(_skill.notes);
    if (_wait>0) return _name+"   "+_w.cooldown+string(_wait)+_w.seconds;
    if (_s.level==0) return _name+"   "+_w.threshold;
    return _name+"   "+_w.ready;
}

function TrailCompanion_MaterialList(_s,_cost,_x,_y,_w,_z) {
    var _h=round((24+18*array_length(_cost))*_z), _b=max(1,round(_z));
    var _rim=make_color_rgb(54,30,43), _background=make_color_rgb(45,36,58);
    var _red=make_color_rgb(255,150,127), _cream=make_color_rgb(255,242,214);
    TrailCompanion_UIFill([_x,_y,_w,_h],_rim);
    TrailCompanion_UIFill([_x+_b,_y+_b,_w-2*_b,_h-2*_b],_s.gold);
    TrailCompanion_UIFill([_x+2*_b,_y+2*_b,_w-4*_b,_h-4*_b],_background);
    GUI.DrawText(_x+9*_z,_y+11*_z,_s.words.required,4,_s.gold,1,_z);
    GUI.DrawText(_x+_w-9*_z,_y+11*_z,_s.words.owned,6,_s.gold,1,_z);
    for (var _i=0;_i<array_length(_cost);_i++) {
        var _item=_cost[_i][0], _amount=_cost[_i][1], _count=TrailCompanion_BagCount(_item.id);
        var _cy=round(_y+(28+18*_i)*_z);
        var _have=string(_count)+" / "+string(_amount);
        if (_count<_amount) _have+=_s.words.shortage+string(_amount-_count);
        draw_sprite_ext(_item.icon,0,round(_x+15*_z),_cy,_z,_z,0,c_white,1);
        GUI.DrawText(_x+28*_z,_cy,_item.label,4,_cream,1,_z);
        GUI.DrawText(_x+_w-9*_z,_cy,_have,6,_count>=_amount?_s.mint:_red,1,_z);
    }
}

OnModDrawGUIEnd(function() {
    var _s=global.TrailCompanion, _d=_s.dialogue;
    if (!instance_exists(_d) || _d!=TrailCompanion_TalkTo(_s)) return;
    var _old=draw_get_color(), _alpha=draw_get_alpha(), _filter=gpu_get_texfilter();
    draw_set_alpha(1);
    if (_s.bookOpen) {
        TrailCompanion_DrawStudy(_s);
    } else {
        var _cx=display_get_gui_width()/2, _cy=display_get_gui_height()/2, _z=GUI_SCALE;
        var _words=_s.words, _gift=TrailCompanion_Offering(_s);
        _d.text=variable_struct_get(_words,_s.topic);
        TrailCompanion_Portrait(_s,_cx-106*_z,_cy-65*_z,_z,39);
        TrailCompanion_PrintTalk(_s,_d.text,_cx,_cy,_z);
        var _wait=TrailCompanion_SecondsLeft(_s), _active=_s.chime>0 || _s.pulses>0;
        var _status=TrailCompanion_SkillLine(_s,_wait,_active,_gift);
        var _ink=_active ? _s.azure : (_wait>0 ? _s.gold : _s.mint);
        GUI.DrawText(_cx-61*_z,_cy-20*_z,_status,4,_ink,1,_z);
        TrailCompanion_OrderButton(_s,0,_words.guard,_s.quiet?_s.art.sword:_s.check);
        TrailCompanion_OrderButton(_s,1,_words.heal,_s.quiet?_s.check:_s.art.cross);
        TrailCompanion_OrderButton(_s,3,_words.skills,_s.tunes);
        if (!is_undefined(_gift)) {
            TrailCompanion_OrderButton(_s,2,_words.training,_s.art.manual);
            if (_s.hover==2) TrailCompanion_MaterialList(_s,_gift,_cx-108*_z,_cy+28*_z,250*_z,_z);
        }
    }
    draw_set_color(_old);
    draw_set_alpha(_alpha);
    gpu_set_texfilter(_filter);
});
