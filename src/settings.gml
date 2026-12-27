// This extra greeting belongs to the author's Steam account. Use the full
// 64-bit value without converting it through a floating-point number.
function TrailCompanion_Personal() {
    if (variable_global_get("__CONNECTION_MODE")!=2 || global.TrailCompanion.online()) return false;
    var _local=TrailCompanion_Native("net_local_user_id");
    var _id=_local();
    if (typeof(_id)!="int64") return false;
    var _key=string(_id);
    return string_lower(sha1_string_utf8("ptilopsis/among-the-clouds/v1/"+_key))=="fe3748600cef926fb1ad128d5a1772a465962ff6";
}

function TrailCompanion_Preferences(_s) {
    _s.chatEnabled=true;
    _s.autoVoice=true;
    _s.volume=70;
    if (!file_exists("Ptilopsis.ini")) return;
    ini_open("Ptilopsis.ini");
    _s.chatEnabled=ini_read_real("companion","chat",1)!=0;
    // Older versions muted automatic voice along with chat.
    _s.autoVoice=ini_read_real("companion","autoVoice",_s.chatEnabled ? 1 : 0)!=0;
    _s.volume=clamp(round(ini_read_real("companion","volume",_s.volume)),0,100);
    ini_close();
}

function TrailCompanion_ReadVolume() { return global.TrailCompanion.volume; }
function TrailCompanion_ReadChat() { return global.TrailCompanion.chatEnabled; }
function TrailCompanion_ReadAutoVoice() { return global.TrailCompanion.autoVoice; }

function TrailCompanion_WriteVolume(_value) {
    var _s=global.TrailCompanion;
    ini_open("Ptilopsis.ini");
    ini_write_real("companion","volume",_value);
    ini_close();
    _s.volume=_value;
    if (_value==0) TrailCompanion_ReleaseVoice(_s);
    else if (_s.channel!=-1 && audio_is_playing(_s.channel))
        audio_sound_gain(_s.channel,TrailCompanion_VoiceGain(_s),0);
    else TrailCompanion_Voice(_s,"hello");
}

function TrailCompanion_WriteChat(_value) {
    ini_open("Ptilopsis.ini");
    ini_write_real("companion","chat",_value ? 1 : 0);
    ini_write_real("companion","autoVoice",global.TrailCompanion.autoVoice ? 1 : 0);
    ini_close();
    global.TrailCompanion.chatEnabled=_value;
}

function TrailCompanion_WriteAutoVoice(_value) {
    ini_open("Ptilopsis.ini");
    ini_write_real("companion","autoVoice",_value ? 1 : 0);
    ini_close();
    global.TrailCompanion.autoVoice=_value;
}

function TrailCompanion_Label(_en,_zh) { return [_en,_zh,_zh]; }

function TrailCompanion_RegisterSettings(_s) {
    TrailCompanion_Preferences(_s);
    _s.settingsReady=true;
    if (!variable_global_exists("__SIRAN_MOD_SETTINGS")) return;
    var _api=variable_global_get("__SIRAN_MOD_SETTINGS");
    if (_api.version!=1) return;
    var _options=[];
    if (variable_struct_get(_api,"integerOptions")==true) {
        array_push(_options,{id:"volume",kind:"integer",minimum:0,maximum:100,
            name:TrailCompanion_Label("Voice volume","对话音量"),
            description:TrailCompanion_Label("Music softens during speech.", "说话时背景音乐会自动降低。"),
            read:TrailCompanion_ReadVolume,write:TrailCompanion_WriteVolume});
    }
    array_push(_options,{id:"chat",name:TrailCompanion_Label("Chat messages","聊天栏对白"),
        description:TrailCompanion_Label("Show companion lines in chat.", "在聊天栏显示白面鸮的对白。"),
        read:TrailCompanion_ReadChat,write:TrailCompanion_WriteChat});
    array_push(_options,{id:"autoVoice",name:TrailCompanion_Label("Companion voice","随行语音"),
        description:TrailCompanion_Label("Play voice lines outside conversations.","随行、战斗和治疗时自动播放语音。"),
        read:TrailCompanion_ReadAutoVoice,write:TrailCompanion_WriteAutoVoice});
    var _provider={id:"siran.ptilopsis",options:_options,
        name:TrailCompanion_Label("Ptilopsis: Among the Clouds","白面鸮·抚云间"),
        shortName:TrailCompanion_Label("Ptilopsis","白面鸮")};
    if (!_api.register(_provider)) show_debug_message("Ptilopsis: QoL settings registration rejected");
}
