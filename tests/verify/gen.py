"""Benign corpus, generated locally: every file must be accepted by hisn_verify."""
import glob, os, random, shutil, struct, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
out = sys.argv[1]
os.makedirs(out, exist_ok=True)
R = random.Random(7)
def run(*a): return subprocess.run(a, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode == 0
P = lambda n: os.path.join(out, n)

def png(path, w, h, f):
    import zlib
    raw = b''.join(b'\0' + b''.join(bytes(f(x, y)) for x in range(w)) for y in range(h))
    c = lambda t, d: struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d))
    open(path, 'wb').write(b'\x89PNG\r\n\x1a\n' + c(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0)) + c(b'IDAT', zlib.compress(raw)) + c(b'IEND', b''))
pals = [[tuple(R.randrange(256) for _ in range(4)) for _ in range(n)] for n in (1, 2, 3, 4, 5, 16, 17, 200)]
src = []
for i, (w, h) in enumerate([(1, 1), (3, 2), (17, 5), (64, 64), (130, 97), (300, 200)]):
    fs = {'noise': lambda x, y: tuple(R.randrange(256) for _ in range(4)),
          'grad': lambda x, y: (x & 255, y & 255, (x + y) & 255, 255),
          'alpha': lambda x, y: (x * 3 & 255, y * 5 & 255, 80, (x * y) & 255),
          'mix': lambda x, y: (x * 7 & 255, 9, 9, 255) if x < w // 2 else tuple(R.randrange(256) for _ in range(3)) + (255,)}
    for j, p in enumerate(pals): fs['pal%d' % j] = lambda x, y, p=p: R.choice(p)
    for k, f in fs.items():
        src.append(P(f'{k}_{i}.png')); png(src[-1], w, h, f)

# real pictures: system wallpapers / thumbnails, scaled by sips
pics = [p for d in ('/System/Library/Desktop Pictures', '/Library/User Pictures', '/System/Library/CoreServices/DefaultDesktop.heic')
        for p in ([d] if os.path.isfile(d) else glob.glob(d + '/**/*', recursive=True))
        if p.lower().endswith(('.heic', '.jpg', '.png', '.tif', '.tiff')) and os.path.isfile(p)]
R.shuffle(pics)
jobs = []
for i, p in enumerate(pics[:24]):
    for fmt in ('jpeg', 'tiff', 'png', 'gif', 'bmp', 'psd', 'heic', 'jp2'):
        jobs.append(('sips', '-Z', '900', '-s', 'format', fmt, p, '--out', P(f'pic{i}.{fmt}')))
with ThreadPoolExecutor(8) as ex: list(ex.map(lambda j: run(*j), jobs))
big = next((p for p in pics if os.path.getsize(p) > 3e6), pics[0] if pics else None)
if big: run('sips', '-s', 'format', 'jpeg', '-s', 'formatOptions', '100', big, '--out', P('big.jpeg'))
src += sorted(glob.glob(P('pic*.png')))

jobs = []
if shutil.which('cwebp'):
    for s in src:
        b = s[:-4]
        for z in (0, 3, 6, 9): jobs.append(('cwebp', '-quiet', '-lossless', '-z', str(z), s, '-o', f'{b}.z{z}.webp'))
        jobs += [('cwebp', '-quiet', '-lossless', '-exact', '-m', '0', '-q', '0', s, '-o', b + '.m0.webp'),
                 ('cwebp', '-quiet', '-near_lossless', '40', s, '-o', b + '.near.webp'),
                 ('cwebp', '-quiet', '-q', '70', s, '-o', b + '.lossy.webp'),
                 ('cwebp', '-quiet', '-q', '50', '-alpha_q', '30', '-alpha_filter', 'best', s, '-o', b + '.aq.webp')]
if shutil.which('img2webp'):
    for i in range(4):
        fr = [P(f'{k}_{i + 2}.png') for k in ('alpha', 'mix', 'pal3', 'pal6', 'noise')]
        jobs.append(('img2webp', '-loop', '0', '-lossless', *fr, '-o', P(f'anim{i}.webp')))
        jobs.append(('img2webp', '-mixed', *fr, '-o', P(f'animmix{i}.webp')))
if shutil.which('gif2webp'):
    for g in sorted(glob.glob(P('pic*.gif'))): jobs.append(('gif2webp', '-quiet', g, '-o', g + '.webp'))
with ThreadPoolExecutor(8) as ex: list(ex.map(lambda j: run(*j), jobs))
