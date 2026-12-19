// The NPC and the HUD share one introduction. Localize only on registration.
function TrailCompanion_Lines(_zh) {
    var _data=json_parse(_zh ? @LINES_ZH@ : @LINES_EN@);
    _data.chat.prefix=_zh ? "白面鸮：" : "Ptilopsis: ";
    _data.chat.onboard=[_data.talk.onboard];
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
    // One roll per ordinary conversation. Every account draws from the same
    // four asides, without advancing the normal transcript or repeating a draw.
    if (irandom(9)==0) {
        var _pool=["asideBook","asideNap","asideChess","asideRecord"];
        var _previous=array_get_index(_pool,_s.lastAside);
        if (_previous>=0) array_delete(_pool,_previous,1);
        _s.lastAside=_pool[irandom(array_length(_pool)-1)];
        return _s.lastAside;
    }
    var _topics=["nap","sleep","lab","joke","optimize",_s.personal ? "ownerHello" : "hello"];
    if (_s.level>0) array_push(_topics,"speech");
    if (_s.full) array_push(_topics,_s.personal ? "ownerTrust" : "trust");
    var _key=_topics[_s.talks mod array_length(_topics)];
    _s.talks++;
    return _key;
}

// Leave the native gift action at the right of the lower strip.
function TrailCompanion_OrdersRect(_index) {
    var _z=GUI_SCALE;
    return [round(display_get_gui_width()/2+(-108+86*_index)*_z),
        round(display_get_gui_height()/2-7*_z),round((_index==2 ? 78 : 82)*_z),round(18*_z)];
}

function TrailCompanion_OrdersInput(_s,_d) {
    var _mx=variable_global_get("__MOUSE_WINDOW_X__"), _my=variable_global_get("__MOUSE_WINDOW_Y__");
    _s.hover=-1;
    var _count=is_undefined(TrailCompanion_Offering(_s)) ? 2 : 3;
    for (var _i=0;_i<_count;_i++) {
        if (TrailCompanion_Hit(_mx,_my,TrailCompanion_OrdersRect(_i))) _s.hover=_i;
    }
    if (variable_global_get("__K_MENU_LEFT_CLICK_PRESSED")) _s.pressed=_s.hover;
    if (variable_global_get("__K_MENU_LEFT_CLICK_RELEASED")) {
        if (_s.pressed==2 && _s.hover==2) {
            var _result=TrailCompanion_GiveOffering(_s);
            if (_result=="ok") {
                _s.topic="mastery"+string(_s.mastery);
                _d.text=variable_struct_get(_s.words,_s.topic);
                _s.noticeUntil=0;
            } else {
                _s.notice=_result;
                _s.noticeUntil=get_timer()+2400000;
            }
        } else if (_s.pressed>=0 && _s.hover==_s.pressed && _s.quiet!=(_s.hover==1)) {
            if (TrailCompanion_SaveOrders(_s,true,_s.hover==1,_s.readyAt)) {
                _s.topic=_s.quiet ? "quiet" : "cover";
                _d.text=variable_struct_get(_s.words,_s.topic);
                TrailCompanion_Say(_s,_s.quiet ? "hold" : "guard",5);
                TrailCompanion_Voice(_s,1);
                _s.pluck=0;
                if (_s.chime<=0) _s.playTime=0;
            }
        }
        _s.pressed=-1;
    }
}

OnModDrawEnd(function() {
    var _s=global.TrailCompanion;
    if (!_s.active || (_s.dialogue==noone && !instance_exists(_s.npcUI))) return;
    var _d=TrailCompanion_TalkTo(_s);
    if (_s.dialogue!=_d || _s.dialogueLanguage!=_s.locale) {
        if (_s.dialogue!=_d && instance_exists(_d)) {
            _s.noticeUntil=0;
            _s.topic=TrailCompanion_BondDialogue(_s,_d);
            TrailCompanion_Voice(_s,(_s.topic=="nap" || _s.topic=="asideNap") ? 2 : 0);
        }
        _s.dialogue=_d;
        _s.dialogueLanguage=_s.locale;
        _s.pressed=-1;
        if (instance_exists(_d)) {
            TrailCompanion_GiftAction(_s,_d);
            _d.text=variable_struct_get(_s.words,_s.topic);
        }
    }
    if (instance_exists(_d)) TrailCompanion_OrdersInput(_s,_d);
});

function TrailCompanion_OrderButton(_s,_index,_label,_icon) {
    var _z=GUI_SCALE, _r=TrailCompanion_OrdersRect(_index);
    var _x=_r[0], _y=_r[1], _w=_r[2], _h=_r[3];
    var _gift=_index==2, _active=!_gift && (_s.quiet==(_index==1)), _hot=(_s.hover==_index);
    var _selected=make_color_rgb(39,91,95), _paper=make_color_rgb(146,87,71);
    var _face=_gift ? make_color_rgb(88,58,107) : (_active ? _selected : _paper);
    if (_hot) _face=merge_color(_face,_s.gold,.22);
    var _rim=make_color_rgb(63,33,49), _glint=_active ? _s.mint : make_color_rgb(229,165,105);
    var _step=max(1,round(_z));
    TrailCompanion_UIFill([_x+_step,_y,_w-2*_step,_h],_rim);
    TrailCompanion_UIFill([_x,_y+_step,_w,_h-2*_step],_rim);
    TrailCompanion_UIFill([_x+_step,_y+_step,_w-2*_step,_h-3*_step],_face);
    TrailCompanion_UIFill([_x+2*_step,_y+_step,_w-4*_step,_step],_glint);
    var _mid=round(_y+_h/2)+(_hot && _s.pressed==_index ? _step : 0);
    draw_sprite_ext(_icon,0,round(_x+10*_z),_mid,_z,_z,0,c_white,1);
    var _ink=_active ? _s.ice : c_white;
    var _center=round(_x+_w/2+(_gift ? 8 : 0)*_z);
    GUI.DrawText(_center,_mid,_label,5,_ink,1,(_gift ? 1.05 : 1.14)*_z);
    if (_active) {
        var _cx=_x+_w-11*_z;
        draw_line_width(_cx-3*_z,_mid,_cx-_z,_mid+2*_z,_step);
        draw_line_width(_cx-_z,_mid+2*_z,_cx+3*_z,_mid-3*_z,_step);
    }
}

function TrailCompanion_SkillLine(_s,_wait,_playing,_gift) {
    var _w=_s.words;
    if (get_timer()<_s.noticeUntil) return variable_struct_get(_w,_s.notice);
    if (_s.hover==2 && !is_undefined(_gift)) {
        var _next=_s.treatments[_s.level+1];
        return _w.enkephalin+_w.mastery+string(_s.mastery+1)+"   "+string(_next.health*100)+"%"+_w.restore+"   "+_w.cooldown+string(_next.cooldown)+_w.seconds;
    }
    var _skill=_playing ? _s.phrase : _s.skill;
    var _name=_skill==_s.treatments[0] ? _w.basic : _w.enkephalin;
    if (_s.mastery>0 && _skill==_s.skill) _name+=_w.mastery+string(_s.mastery);
    if (_playing) return _name+"   "+string(_skill.notes-_s.pulses)+" / "+string(_skill.notes);
    if (_wait>0) return _name+"   "+_w.cooldown+string(_wait)+_w.seconds;
    if (_s.level==0) return _name+"   "+_w.threshold;
    return _name+"   "+_w.ready;
}

function TrailCompanion_TrainingTooltip(_s,_cost,_z) {
    var _left=TrailCompanion_OrdersRect(0), _right=TrailCompanion_OrdersRect(2);
    var _x=_left[0], _y=round(_left[1]+34*_z), _w=_right[0]+_right[2]-_x;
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
    var _words=_s.words, _z=GUI_SCALE;
    TrailCompanion_Portrait(_s,display_get_gui_width()/2-106*_z,display_get_gui_height()/2-65*_z,_z,39);
    var _wait=TrailCompanion_SecondsLeft(_s), _r=TrailCompanion_OrdersRect(0);
    var _gift=TrailCompanion_Offering(_s);
    var _active=_s.chime>0 || _s.pulses>0;
    var _status=TrailCompanion_SkillLine(_s,_wait,_active,_gift);
    var _old=draw_get_color(), _alpha=draw_get_alpha(), _filter=gpu_get_texfilter();
    gpu_set_texfilter(false);
    draw_set_alpha(1);
    GUI.DrawText(_r[0]+46*_z,_r[1]-13*_z,_status,4,_active ? _s.azure : (_wait>0 ? _s.gold : _s.mint),1,_z);
    draw_set_color(_s.gold);
    TrailCompanion_OrderButton(_s,0,_words.guard,_s.art.sword);
    TrailCompanion_OrderButton(_s,1,_words.heal,_s.art.cross);
    if (!is_undefined(_gift)) {
        TrailCompanion_OrderButton(_s,2,_words.training,_s.art.manual);
        if (_s.hover==2) TrailCompanion_TrainingTooltip(_s,_gift,_z);
    }
    draw_set_color(_old);
    draw_set_alpha(_alpha);
    gpu_set_texfilter(_filter);
});
