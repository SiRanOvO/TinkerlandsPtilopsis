function TrailCompanion_Sprite(_w,_h,_ox,_oy,_frames,_encoded) {
    var _packed=buffer_base64_decode(_encoded);
    var _buffer=buffer_decompress(_packed);
    buffer_delete(_packed);
    var _surface=surface_create(_w,_h);
    var _sprite=-1;
    for (var _i=0;_i<_frames;_i++) {
        buffer_set_surface(_buffer,_surface,_i*_w*_h*4);
        if (_i==0) _sprite=sprite_create_from_surface(_surface,0,0,_w,_h,false,false,_ox,_oy);
        else sprite_add_from_surface(_sprite,_surface,0,0,_w,_h,false,false);
    }
    surface_free(_surface);
    buffer_delete(_buffer);
    return _sprite;
}

// Create dynamic sprites once, with the game renderer ready. Language
// changes rebuild the database but do not invalidate the textures.
OnModDrawGUIEnd(function() {
    var _s=global.TrailCompanion;
    if (is_undefined(_s.art)) _s.art=@TRAIL_SPRITES@;
    if (_s.index<0 || !instance_exists(_s.codex)) return;
    var _c=instance_find(_s.codex,0);
    if (_c.selectedTab!=4 || _c.selectedItem!=_s.index || !variable_global_get("__WORLD_FLAGS").npcUnlocks[_s.index]) return;
    var _z=_c._guiScale;
    TrailCompanion_Portrait(_s,_c._baseX+37.5*_z,_c._baseY-139*_z,_z,41);
});

// Filter only the original face inside the game's frame. Its bottom two
// rows are covered by the amity strip in a conversation.
function TrailCompanion_Portrait(_s,_x,_y,_z,_rows) {
    var _filter=gpu_get_texfilter();
    gpu_set_texfilter(true);
    draw_sprite_part_ext(_s.art.portraitDetail,0,0,0,164,4*_rows,ceil(_x),ceil(_y),_z/4,_z/4,c_white,1);
    gpu_set_texfilter(_filter);
}

function TrailCompanion_ApplyModel(_row,_f,_art) {
    // This is a full-body model, like the game's unarmoured island visitors.
    _row[_f.equipped_helmet]=undefined;
    _row[_f.equipped_armor]=undefined;
    _row[_f.equipped_legs]=undefined;
    _row[_f.hair]=undefined;
    _row[_f.spridle]=_art.idle;
    _row[_f.sprwalk]=_art.walk;
    _row[_f.sprattack]=_art.play;
    _row[_f.sprattackwalk]=_art.walk;
    _row[_f.spritemidle]=_art.idle;
    _row[_f.spritemwalk]=_art.walk;
    _row[_f.sprhand]=undefined;
    _row[_f.sprhead]=_art.head;
    _row[_f.portrait]=_art.portrait;
    return _row;
}

function TrailCompanion_MovePose(_s,_n,_dt) {
    var _dx=_n.x-_s.prevX;
    var _distance=point_distance(_n.x,_n.y,_s.prevX,_s.prevY);
    _s.prevX=_n.x;
    _s.prevY=_n.y;
    _s.playTime=max(0,_s.playTime-_dt);
    _s.breath=(_s.breath+_dt) mod 192;
    _s.walking=_distance>0.12 && _distance<32 && _n.gotoMoving;
    if (_s.walking) {
        _s.stride=(_s.stride+_distance/5) mod 6;
        if (abs(_dx)>0.1) _s.facing=sign(_dx);
    }
}

// The NPC's own draw event handles depth, camera, lighting and interaction.
function TrailCompanion_DrawActor() {
    var _s=global.TrailCompanion, _n=_s.actor;
    if (!instance_exists(_n)) return;
    if (!is_undefined(_s.ritual) && _s.ritual.enter) return;
    var _art=_s.art;
    var _sprite=_art.idle, _frame=floor(_s.breath/48) mod 2;
    if (_s.breath>=122 && _s.breath<129) _frame=2;
    if (_s.walking) {
        _sprite=_art.walk;
        _frame=floor(_s.stride);
    } else if (_s.playTime>0) {
        _sprite=_art.play;
        _frame=floor((68-_s.playTime)/5) mod 4;
    }
    var _x=round(_n.x), _y=round(_n.y);
    if (_n.onWater) {
        // The normal NPC draw routine clips the lower body while swimming.
        var _cut=7;
        var _left=_x-_s.facing*sprite_get_xoffset(_sprite);
        var _top=_y-sprite_get_yoffset(_sprite)+_cut;
        draw_sprite_part_ext(_sprite,_frame,0,0,sprite_get_width(_sprite),sprite_get_height(_sprite)-_cut,
            _left,_top,_s.facing,1,_n.image_blend,_n.image_alpha);
        return;
    }
    draw_sprite_ext(_sprite,_frame,_x,_y,_s.facing,1,0,_n.image_blend,_n.image_alpha);
}
