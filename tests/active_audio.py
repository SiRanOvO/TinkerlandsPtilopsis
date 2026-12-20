"""Exercise native music and SFX, muting only the isolated process's final output."""
from contextlib import contextmanager
import json


@contextmanager
def muted_audio(native, enabled):
    if not enabled:
        yield
        return
    launch, package = native.launch_background_game, native.script_package

    def probe(path, key, ident, source):
        # Start muted, then enable the game's mixer with the listener muted.
        prelude = '''OnModLoad(function() {
    audio_master_gain(0);
    variable_global_get("__USER_OPTIONS").volumeMaster=1;
});
'''
        package(path, key, ident, prelude + source)

    def start(command, game, env):
        options, = (game.parent / 'localappdata').glob('*/useroptions.conf')
        data = json.loads(options.read_text(encoding='utf-8'))
        data.update(volumeMaster=0, volumeMusic=1, volumeAmbience=0, volumeSFX=1)
        options.write_text(json.dumps(data), encoding='utf-8')
        return launch([arg for arg in command if arg != '-noaudio'], game, env)
    native.launch_background_game, native.script_package = start, probe
    try:
        yield
    finally:
        native.launch_background_game, native.script_package = launch, package
