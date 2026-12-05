#!/usr/bin/env python3
"""Say a name with a Piper voice (offline). Exit code 0 only if a wav was written.

  mslm-piper-say.py --lang fr --out /tmp/x.wav "Bon retour, Sara"

Own small runner (onnxruntime + numpy + libespeak-ng). It contains no code from the piper-tts package (GPL-3).
It DOES load libespeak-ng (GPL-3+) at run time through ctypes, the same library the espeak-ng fallback uses.
Gives up by itself after TIMEOUT seconds (exit 1); the caller should also set its own timeout.
Voice files live in /usr/share/mslm/voice/piper/<lang>/ (see fetch-piper-voice.sh). Any missing piece or
error exits non-zero so the caller falls back to espeak-ng. Never raises into the caller.
"""
import argparse, ctypes, ctypes.util, json, os, signal, sys, unicodedata, wave

DIR = os.environ.get('MSLM_PIPER_DIR', '/usr/share/mslm/voice/piper')
MAXIDS = 400
TIMEOUT = 20
SPEAKER_ID = 0  # multi-speaker voices (en libritts_r, 904 speakers): always speaker 0. 'default_speaker_id' is not a key in the voice .json files.
BOS, EOS, PAD = '^', '$', '_'

def espeak_ipa(voice, text):
    """IPA phonemes per clause from libespeak-ng (mode 0x02 = IPA), same source Piper trains on."""
    path = ctypes.util.find_library('espeak-ng')
    if not path:
        raise RuntimeError('libespeak-ng not found')
    lib = ctypes.CDLL(path)
    lib.espeak_Initialize.restype = ctypes.c_int
    lib.espeak_TextToPhonemes.restype = ctypes.c_char_p
    if lib.espeak_Initialize(2, 0, None, 0) < 0:
        raise RuntimeError('espeak init failed')
    if lib.espeak_SetVoiceByName(voice.encode()) != 0:
        raise RuntimeError('no espeak voice ' + voice)
    buf = ctypes.c_char_p(text.encode('utf8') + b'\0')
    ptr = ctypes.cast(ctypes.byref(buf), ctypes.POINTER(ctypes.c_void_p))
    out = []
    for _ in range(50):
        r = lib.espeak_TextToPhonemes(ptr, 1, 0x02)
        if not r:
            break
        out.append(r.decode('utf8'))
        if not ptr[0]:
            break
    return out

def to_ids(clauses, idmap):
    """Same layout Piper uses: BOS, PAD, then each phoneme followed by PAD, then EOS. Unknown phonemes are skipped."""
    ids = list(idmap[BOS]) + list(idmap[PAD])
    for i, clause in enumerate(clauses):
        if i:
            ids += list(idmap.get(' ', [])) + list(idmap[PAD])
        for ch in unicodedata.normalize('NFD', clause):
            if ch in idmap:
                ids += list(idmap[ch]) + list(idmap[PAD])
    return ids + list(idmap[EOS])

def synth(model_dir, lang_cfg, text, phonemizer=espeak_ipa):
    import numpy as np, onnxruntime as ort
    name = lang_cfg['voice']
    cfg = json.load(open(os.path.join(model_dir, name + '.onnx.json'), encoding='utf8'))
    ids = to_ids(phonemizer(cfg['espeak']['voice'], text), cfg['phoneme_id_map'])
    if len(ids) < 4 or len(ids) > MAXIDS:
        raise RuntimeError('no phonemes or too long')
    inf = cfg['inference']
    so = ort.SessionOptions(); so.intra_op_num_threads = 2
    sess = ort.InferenceSession(os.path.join(model_dir, name + '.onnx'), so, providers=['CPUExecutionProvider'])
    args = {'input': np.asarray([ids], dtype=np.int64),
            'input_lengths': np.asarray([len(ids)], dtype=np.int64),
            'scales': np.asarray([inf['noise_scale'], inf['length_scale'], inf['noise_w']], dtype=np.float32)}
    if cfg.get('num_speakers', 1) > 1:
        args['sid'] = np.asarray([SPEAKER_ID], dtype=np.int64)
    audio = sess.run(None, args)[0].squeeze()
    if not audio.size or not np.isfinite(audio).all():
        raise RuntimeError('bad audio')
    pk = float(abs(audio).max())
    if pk > 0.9:
        audio = audio * (0.9 / pk)
    return (audio * 32767).astype('<i2').tobytes(), cfg['audio']['sample_rate']

def write_wav(path, pcm, rate):
    with wave.open(path, 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(rate); w.writeframes(pcm)

def main(argv):
    ap = argparse.ArgumentParser(description='Say text with a Piper voice (offline).')
    ap.add_argument('--lang', required=True); ap.add_argument('--out', required=True); ap.add_argument('text')
    try:
        a = ap.parse_args(argv)
    except SystemExit:
        return 2
    try:
        if hasattr(signal, 'SIGALRM'):
            def _t(*_): raise TimeoutError('timeout')
            signal.signal(signal.SIGALRM, _t); signal.alarm(TIMEOUT)
        pins = json.load(open(os.environ.get('MSLM_PIPER_VOICES', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'voices.json'))))
        pcm, rate = synth(os.path.join(DIR, a.lang), pins[a.lang], a.text)
        write_wav(a.out, pcm, rate)
        return 0
    except BaseException as e:
        print('piper:', e, file=sys.stderr)
        return 1

if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
