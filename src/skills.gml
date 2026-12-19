// Keep complete clauses together at the largest scale the actual font allows.
function TrailCompanion_FitLine(_s,_line,_size,_width) {
    var _font=variable_global_get("__FONTS").normalString;
    var _run=_s.measure("["+_font+"]"+_line);
    _run.starting_format(_font,c_white);
    return _size*min(1,_width/max(1,_run.get_width()*_s.textScale(_size)));
}

function TrailCompanion_PrintTalk(_s,_text,_cx,_cy,_z) {
    if (_s.printed!=_text || _s.printScale!=_z) {
        _s.printed=_text;
        _s.printScale=_z;
        _s.paragraph=string_split(_text,chr(10));
        _s.typeSize=_z;
        for (var _i=0;_i<array_length(_s.paragraph);_i++) {
            _s.typeSize=min(_s.typeSize,TrailCompanion_FitLine(_s,_s.paragraph[_i],_z,201*_z));
        }
    }
    var _left=round(_cx-61*_z), _top=_cy-61*_z;
    for (var _i=0;_i<array_length(_s.paragraph);_i++) {
        var _y=round(_top+13*_i*_z), _line=_s.paragraph[_i];
        GUI.DrawText(_left,_y,_line,4,c_white,1,_s.typeSize);
    }
}

function TrailCompanion_Number(_number) {
    return string_format(_number,0,frac(_number)==0?0:1);
}

function TrailCompanion_StudyFrame() {
    var _z=min(GUI_SCALE,display_get_gui_height()/286,display_get_gui_width()/640);
    var _x=round(display_get_gui_width()/2-118*_z), _y=round(display_get_gui_height()/2-130*_z);
    return {x:_x,y:_y,z:_z,back:[_x+173*_z,_y+233*_z,72*_z,17*_z]};
}

// Closing the book consumes the whole gesture, including the release.
// The native dialogue becomes visible on the first following clean frame.
function TrailCompanion_StudyInput(_s,_d) {
    var _f=TrailCompanion_StudyFrame();
    var _mx=variable_global_get("__MOUSE_WINDOW_X__"), _my=variable_global_get("__MOUSE_WINDOW_Y__");
    var _press=variable_global_get("__K_MENU_LEFT_CLICK_PRESSED"), _held=variable_global_get("__K_MENU_LEFT_CLICK");
    var _up=variable_global_get("__K_MENU_LEFT_CLICK_RELEASED"), _cancel=variable_global_get("__K_CANCEL_PRESSED");
    _s.hover=TrailCompanion_Hit(_mx,_my,_f.back) ? 5 : -1;
    for (var _i=0;_i<5;_i++) {
        if (TrailCompanion_Hit(_mx,_my,[_f.x+13*_f.z,_f.y+(51+36*_i)*_f.z,232*_f.z,33*_f.z])) _s.hover=_i;
    }
    if (_s.returningToTalk && !_press && !_up && !_held && !_cancel) {
        _s.bookOpen=false;
        _s.returningToTalk=false;
        _s.hover=-1;
        _s.pressed=-1;
        _d.visible=true;
        return;
    }
    if (_press) _s.pressed=_s.hover;
    if (_cancel || (_up && _s.pressed==5 && _s.hover==5)) _s.returningToTalk=true;
    if (_up) _s.pressed=-1;
    TrailCompanion_ClearActions(["__K_MENU_LEFT_CLICK_PRESSED","__K_MENU_LEFT_CLICK","__K_MENU_LEFT_CLICK_RELEASED",
        "__K_CANCEL_PRESSED","__K_INVENTORY_PICKUP_ITEM_PRESSED","__K_INVENTORY_PICKUP_ITEM_RELEASED"]);
}

function TrailCompanion_StudyRow(_s,_f,_i) {
    var _w=_s.words,_z=_f.z,_x=_f.x+13*_z,_y=_f.y+(51+36*_i)*_z;
    var _skill=_s.treatments[_i], _rank=_i-1;
    var _name=_i==0 ? _w.basic : _w.enkephalin;
    if (_rank>0) _name+=_w.mastery+string(_rank);
    var _current=_i==_s.level, _have=_i<=_s.level, _hover=_s.hover==_i;
    var _state=_w.learned;
    if (_current) _state=_w.current;
    else if (_i==1 && !_have) _state=_w.unlocks+"60%";
    else if (!_have && _rank>_s.mastery+1) _state=_w.requires+string(_rank-1);
    else if (!_have) _state=_s.full ? _w.open : _w.unlocks+"100%";
    draw_sprite_stretched(_s.card,0,_x,_y,232*_z,33*_z);
    if (_current || _hover) {
        TrailCompanion_UIFill([_x+2*_z,_y+2*_z,228*_z,29*_z],
            _current?make_color_rgb(34,69,74):make_color_rgb(78,52,71));
    }
    var _icon=_i==0 ? _s.art.cross : _s.tunes;
    draw_sprite_ext(_icon,max(0,_rank),_x+12*_z,_y+10*_z,_z,_z,0,c_white,1);
    var _title=_current ? _s.mint : (_have?_s.gold:c_white);
    GUI.DrawText(_x+23*_z,_y+10*_z,_name,4,_title,1,1.04*_z);
    GUI.DrawText(_x+166*_z,_y+10*_z,_state,6,_current?_s.mint:_s.gold,1,.87*_z);
    var _cd=_w.cooldown+string(_skill.cooldown)+_w.seconds;
    GUI.DrawText(_x+224*_z,_y+10*_z,_cd,6,_s.ice,1,.87*_z);
    var _hp=_w.health+" +"+TrailCompanion_Number(_skill.health*100)+"%";
    var _mp=_w.mana+" 5% x"+string(_skill.notes div _skill.manaEvery);
    var _tempo=string(_skill.notes)+_w.notes+string_format(_skill.beat/60,0,_i==0?2:1)+_w.seconds;
    var _reach=TrailCompanion_Number(_skill.range/16)+_w.tiles;
    var _detail=_hp+"   "+_mp+"   "+_tempo+"   "+_reach;
    var _size=TrailCompanion_FitLine(_s,_detail,.87*_z,214*_z);
    GUI.DrawText(_x+9*_z,_y+23*_z,_detail,4,_s.ice,1,_size);
}

function TrailCompanion_DrawStudy(_s) {
    var _f=TrailCompanion_StudyFrame(), _z=_f.z, _x=_f.x, _y=_f.y, _w=_s.words;
    draw_sprite_stretched(_s.titleBar,0,_x+8*_z,_y+7*_z,242*_z,43*_z);
    draw_sprite_stretched(_s.frame,0,_x,_y+40*_z,258*_z,220*_z);
    draw_sprite_stretched(_s.art.portrait,0,_x+8*_z,_y,43*_z,43*_z);
    TrailCompanion_Portrait(_s,_x+9*_z,_y+_z,_z,41);
    GUI.DrawText(_x+58*_z,_y+18*_z,_s.actor.name+"   /   "+_w.skills,4,_s.gold,1,1.1*_z);
    var _amity=_w.unlocks+string(_s.amity(_s.index))+"%";
    GUI.DrawText(_x+241*_z,_y+18*_z,_amity,6,_s.mint,1,.9*_z);
    GUI.DrawText(_x+58*_z,_y+32*_z,_w.trigger,4,c_white,1,.94*_z);
    for (var _i=0;_i<5;_i++) TrailCompanion_StudyRow(_s,_f,_i);
    GUI.DrawText(_x+15*_z,_y+242*_z,_w.hoverCosts,4,c_white,1,.9*_z);
    var _btn=_f.back;
    draw_sprite_stretched(_s.button,_s.hover==5?1:0,_btn[0],_btn[1],_btn[2],_btn[3]);
    GUI.DrawText(_btn[0]+_btn[2]/2,_btn[1]+_btn[3]/2,_w.back,5,c_white,1,_z);
    if (_s.hover>=2 && _s.hover<=4) {
        var _materials=_s.gifts[_s.hover-2];
        TrailCompanion_MaterialList(_s,_materials,_x+260*_z,_y+178*_z,174*_z,_z);
    }
}
