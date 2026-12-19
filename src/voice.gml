// One PCM bank per active visit. A silent game instance never decompresses it.
function TrailCompanion_LoadVoice(_s) {
    var _encoded=buffer_base64_decode("@VOICE_BANK@");
    var _raw=buffer_decompress(_encoded);
    buffer_delete(_encoded);
    // The audio API rejects the growable buffer returned by buffer_decompress.
    var _bytes=buffer_get_size(_raw);
    var _pcm=buffer_create(_bytes,buffer_fixed,1);
    buffer_copy(_raw,0,_bytes,_pcm,0);
    buffer_delete(_raw);
    var _sizes=@VOICE_SIZES@, _offset=0;
    var _sounds=[];
    for (var _i=0;_i<array_length(_sizes);_i++) {
        var _clip=audio_create_buffer_sound(_pcm,buffer_s16,@VOICE_RATE@,_offset,_sizes[_i],audio_mono);
        if (_clip==-1) {
            for (var _j=0;_j<array_length(_sounds);_j++) audio_free_buffer_sound(_sounds[_j]);
            buffer_delete(_pcm);
            show_debug_message("Ptilopsis: could not create sound "+string(_i));
            return false;
        }
        array_push(_sounds,_clip);
        _offset+=_sizes[_i];
    }
    _s.voiceBank={pcm:_pcm,sounds:_sounds};
    return true;
}

function TrailCompanion_StopVoice(_s) {
    if (_s.channel!=-1 && audio_is_playing(_s.channel)) audio_stop_sound(_s.channel);
    _s.channel=-1;
}

function TrailCompanion_ReleaseVoice(_s) {
    var _bank=_s.voiceBank;
    if (is_undefined(_bank)) return;
    TrailCompanion_StopVoice(_s);
    for (var _i=0;_i<array_length(_bank.sounds);_i++) audio_free_buffer_sound(_bank.sounds[_i]);
    buffer_delete(_bank.pcm);
    _s.voiceBank=undefined;
}

function TrailCompanion_Voice(_s,_index,_preview=false) {
    if (!audio_system_is_available()) return;
    if (_preview) TrailCompanion_StopVoice(_s);
    else if (get_timer()<_s.voiceAt) return;
    var _gain=variable_global_get("__USER_OPTIONS").volumeSFX*_s.volume/100;
    if (_gain<=0) return;
    if (is_undefined(_s.voiceBank) && !TrailCompanion_LoadVoice(_s)) return;
    _s.channel=audio_play_sound(_s.voiceBank.sounds[_index],1,false,_gain);
    _s.voiceAt=get_timer()+1000000;
}
