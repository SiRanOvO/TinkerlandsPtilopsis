"""Enable actual game playback in the isolated process, with silent master output."""
import json


def muted_audio(launch):
    def start(command, game, env):
        options, = (game.parent / 'localappdata').glob('*/useroptions.conf')
        data = json.loads(options.read_text(encoding='utf-8'))
        data.update(volumeMaster=0, volumeMusic=0, volumeAmbience=0, volumeSFX=1)
        options.write_text(json.dumps(data), encoding='utf-8')
        return launch([arg for arg in command if arg != '-noaudio'], game, env)
    return start
