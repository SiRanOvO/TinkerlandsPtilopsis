// First member of the shipped ZIP is stored PCM. Match the header, not
// only the file name: players may rename an otherwise unchanged ZIP.
function TrailCompanion_VoiceArchive() {
    var _names=array_concat(["@ZIP_NAME@"],variable_global_get("__MOD_LIST__"));
    var _name="@VOICE_MEMBER@", _len=string_length(_name);
    var _header=buffer_create(_len+1,buffer_fixed,1);
    var _path="";
    for(var _i=0;_i<array_length(_names);_i++) {
        var _file="mods/"+_names[_i];
        if (!file_exists(_file)) continue;
        buffer_load_partial(_header,_file,30,_len,0);
        if (buffer_peek(_header,0,buffer_string)==_name) {_path=_file;break;}
    }
    buffer_delete(_header);
    if (_path=="") show_debug_message("Ptilopsis: original ZIP required for voice playback");
    return _path;
}

function TrailCompanion_LoadVoice(_s,_key) {
    if (is_undefined(_s.voiceFile)) _s.voiceFile=TrailCompanion_VoiceArchive();
    if (_s.voiceFile=="") return -1;
    var _row=variable_struct_get(_s.voiceTable,_key);
    var _pcm=buffer_create(_row[1],buffer_fixed,1);
    buffer_load_partial(_pcm,_s.voiceFile,_row[0],_row[1],0);
    var _sound=audio_create_buffer_sound(_pcm,buffer_s16,_row[2],0,_row[1],audio_mono);
    if (_sound==-1) {
        buffer_delete(_pcm);
        show_debug_message("Ptilopsis: cannot create voice "+_key);
        return -1;
    }
    variable_struct_set(_s.voiceBank,_key,[_sound,_pcm]);
    return _sound;
}

function TrailCompanion_StopVoice(_s) {
    if (_s.channel!=-1 && audio_is_playing(_s.channel)) audio_stop_sound(_s.channel);
    _s.channel=-1;
    _s.speaking=false;
}

function TrailCompanion_ReleaseVoice(_s) {
    TrailCompanion_StopVoice(_s);
    var _names=variable_struct_get_names(_s.voiceBank);
    for(var _i=0;_i<array_length(_names);_i++) {
        var _pair=variable_struct_get(_s.voiceBank,_names[_i]);
        audio_free_buffer_sound(_pair[0]);
        buffer_delete(_pair[1]);
    }
    _s.voiceBank={};
    _s.voiceAt=0;
    _s.releasePending=false;
}

function TrailCompanion_VoiceGain(_s) {
    return variable_global_get("__USER_OPTIONS").volumeSFX*_s.volume/100;
}

function TrailCompanion_LineBusy(_s) {
    return _s.speaking && (get_timer()<_s.voiceAt || audio_is_playing(_s.channel));
}

function TrailCompanion_Voice(_s,_key,_manual=false) {
    if (!audio_system_is_available()) return;
    // A new interaction may replace a short cue. Never replace a recording
    // or queue a response that would play after its context has gone.
    if (_s.speaking) {
        if (TrailCompanion_LineBusy(_s)) return;
    } else if (_manual) TrailCompanion_StopVoice(_s);
    else if (get_timer()<_s.voiceAt || (_s.channel!=-1 && audio_is_playing(_s.channel))) return;
    var _gain=TrailCompanion_VoiceGain(_s);
    if (_gain<=0) return;
    var _clip=variable_struct_get(_s.voiceBank,_key);
    var _sound=is_undefined(_clip) ? TrailCompanion_LoadVoice(_s,_key) : _clip[0];
    if (_sound==-1) return;
    _s.channel=audio_play_sound(_sound,1,false,_gain);
    _s.speaking=_s.channel!=-1 && variable_struct_get(_s.voiceTable,_key)[3];
    // Give every recorded line its full duration and one second of silence.
    var _seconds=_s.speaking ? audio_sound_length(_s.channel) : 0;
    _s.voiceAt=get_timer()+ceil((_seconds+1)*1000000);
}

function TrailCompanion_TalkVoice(_s,_topic) {
    if (_topic=="ownerHello") _topic="hello";
    if (_topic=="asideNap") _topic="doze";
    if (!variable_struct_exists(_s.voiceTable,_topic)) _topic="hum";
    TrailCompanion_Voice(_s,_topic,true);
}
