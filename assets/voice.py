"""Read the supplied voice lines without resampling and synthesize the short cues."""
from array import array
from math import cos, exp, pi, sin
from pathlib import Path
from random import Random
import sys
import wave

RATE = 16000
# Seconds, pitch contour (Hz), articulation, breath and peak amplitude.
# Keep the brief cues near the zither's loudness, just below spoken lines.
CUES = (
    (.415, (209, 222, 213, 219, 279, 304, 280), .48, .095, .34),  # looking up
    (.355, (231, 257, 266, 239, 202, 185), .42, .082, .38),       # acknowledgment
    (.64, (189, 205, 203, 178, 170, 163), .78, .28, .37),          # drifting off
)


def contour(points, t):
    x = t * (len(points)-1)
    i = min(int(x), len(points)-2)
    return points[i] + (points[i+1]-points[i]) * (.5 - .5*cos(pi*(x-i)))


def resonator(samples, hz, bandwidth):
    # Two-pole formant with a controlled bandwidth.
    r = exp(-pi*bandwidth/RATE)
    a = 2*r*cos(2*pi*hz/RATE)
    b = -r*r
    x1 = x2 = 0.
    result = []
    for x in samples:
        x1, x2 = (1-r)*x + a*x1 + b*x2, x1
        result.append(x1)
    return result


def cue(index):
    seconds, pitches, openness, air, peak = CUES[index]
    count = round(seconds*RATE)
    random = Random(831 + index)
    phase = 0.
    source, hiss = [], []
    for i in range(count):
        t = i / RATE
        f0 = contour(pitches, t/seconds) * (1+.008*sin(2*pi*5.4*t)+.004*sin(2*pi*17.3*t))
        phase = (phase+f0/RATE) % 1
        # Smooth glottal pulse, with a shorter closing phase.
        if phase < .42:
            flow = .5-.5*cos(pi*phase/.42)
        elif phase < .66:
            flow = cos(.5*pi*(phase-.42)/.24)**2
        else:
            flow = 0.
        noise = random.uniform(-1., 1.)
        hiss.append(noise*(.25+flow))
        source.append(flow-.33 + .002*noise)
    diff = [0.] + [5*(b-a) for a,b in zip(source,source[1:])]
    nasal = resonator(diff, 338, 217)
    low = resonator(diff, 504+openness*130, 139)
    high = resonator(diff, 1310, 174)
    head = resonator(diff, 2620, 355)
    breath = resonator(hiss, 1460, 500)
    samples = []
    for i in range(count):
        t = i/count
        vowel = openness*sin(pi*t)**1.25
        voice = (1-vowel)*nasal[i] + vowel*low[i] + (1.35+vowel)*high[i] + 1.1*head[i] + .07*diff[i]
        onset = min(1., max(0., (t-.07)/.11))
        fall = min(1., max(0., (.81-t)/.16))
        env = sin(pi*t)**.62
        samples.append(env * (voice*onset*fall*(1-.43*t) + air*breath[i]*(.2+3.6*t*t)))
    scale = peak * 32767 / max(map(abs,samples))
    pcm = array('h',(round(x*scale) for x in samples))
    if sys.byteorder != 'little':
        pcm.byteswap()
    return pcm.tobytes()


def zither():
    # A short, original plucked figure for the personal greeting.
    samples = [0.] * RATE
    for offset, freq in ((0, 392.), (.225, 440.), (.45, 659.255)):
        start = round(RATE * offset)
        for i in range(start,len(samples)):
            t = (i-start) / RATE
            tone = sum(sin(2*pi*freq*h*t+.05*h)*exp(-t*(4+1.7*h))/(h**1.25)
                       for h in (1,2,3,4,5,7))
            samples[i] += tone * min(1,t/.005) * min(1,(1-i/RATE)/.08)
    scale = 13500 / max(map(abs,samples))
    pcm = array('h',(round(x * scale) for x in samples))
    if sys.byteorder != 'little':
        pcm.byteswap()
    return pcm.tobytes()


def render():
    return [cue(i) for i in range(len(CUES))] + [zither()]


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
            yield key, recording.getframerate(), pcm, True
    for key, pcm in zip(('hum','ack','doze','zither'), render(), strict=True):
        yield key, RATE, pcm, False


if __name__ == '__main__':
    with wave.open(str(Path(sys.argv[1])), 'wb') as out:
        out.setparams((1, 2, RATE, 0, 'NONE', 'not compressed'))
        out.writeframes(bytes(RATE // 2).join(render()))
