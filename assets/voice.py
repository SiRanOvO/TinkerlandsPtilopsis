"""Read the seven supplied recordings at their original sample rates."""
import wave


def clips(directory):
    for key, name in (('onboard', '干员报到'), ('hello', '任命助理'), ('nap', '交谈1'),
                      ('greeting', '问候'), ('care', '作战中1'), ('quiet', '作战中3'),
                      ('battle', '作战中4')):
        path = directory / (name + '.wav')
        with wave.open(str(path), 'rb') as recording:
            if (recording.getsampwidth(), recording.getnchannels(), recording.getcomptype()) != (2, 1, 'NONE'):
                raise ValueError(f'{path.name} must be 16-bit mono PCM')
            frames = recording.getnframes()
            pcm = recording.readframes(frames)
            if not frames or len(pcm) != 2 * frames:
                raise ValueError(f'{path.name} is empty or truncated')
            yield key, recording.getframerate(), pcm
