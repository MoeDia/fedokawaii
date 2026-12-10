"""His face, kept as drawn: the margin made clean (white all round, the same rounded corner as the back), 71 wide."""
import os, numpy as np
from PIL import Image
import gem
HERE = os.path.dirname(os.path.abspath(__file__))
N = {n: i for i, n in enumerate(gem.NAMES)}

def refine(f):
    f = np.pad(f, ((0, 0), (0, 1)), constant_values=N['white'])     # 71 wide, like the back
    H, W = f.shape
    f[:3, :] = N['white']; f[-3:, :] = N['white']; f[:, :3] = N['white']; f[:, -4:] = N['white']
    corner = np.array([[1, 1, 0], [1, 0, 0], [0, 0, 0]], bool)
    for sy in (1, -1):
        for sx in (1, -1):
            c = corner[::sy, ::sx]
            ys = slice(0, 3) if sy > 0 else slice(H - 3, H); xs = slice(0, 3) if sx > 0 else slice(W - 3, W)
            blk = f[ys, xs]; blk[c] = N['out']
    return f

if __name__ == '__main__':
    f = refine(np.load(os.path.join(HERE, 'gem/face-lab.npy')))
    np.save(os.path.join(HERE, 'gem/face4-lab.npy'), f)
    Image.fromarray(gem.paint(f, 'face'), 'RGBA').save(os.path.join(HERE, 'gem/face4.png'))
    print('ok', f.shape)
