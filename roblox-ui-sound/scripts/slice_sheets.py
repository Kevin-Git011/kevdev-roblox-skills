# Cut the AI sprite sheets (3x3 icons on flat magenta) into transparent 256px PNG icons.
# py -3.13 slice_sheets.py   (reads sheets/*.png, writes icons/*.png + icons/_preview.png)
import os
from PIL import Image, ImageFilter
import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
NAMES = {
    "potions": ["CoinsPotion1", "LuckPotion1", "StrengthPotion1", "BreakPotion1", "CoinsPotion2", "LuckPotion2",
                "StrengthPotion2", "BreakPotion2", "HatchBoost"],
    "fruits": ["Raspberry", "Orange", "Lemon", "Apple", "GoldFruit", "RainbowFruit", "Coin", "Gem", "Cash"],
    "tech1": ["UpgPower", "UpgSpeed", "UpgLuck", "UpgCoins", "UpgGems", "UpgHatch", "UpgEgg", "UpgWalk", "UpgJump"],
    "tech2": ["UpgOffline", "UpgRebirth", "UpgCrit", "UpgStorage", "UpgLoot", "UpgFinder", "UpgNature", "UpgOcean", "UpgSpecial"],
    "menu": ["Eggs", "Brainrots", "Stats", "Items", "Gift", "Trophy", "Book", "Tools", "Rebirth"],
}


def key_out(im):
    a = np.asarray(im.convert("RGB")).astype(np.float32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    # magenta-ness: high red + blue, low green
    m = np.minimum(r, b) - g
    alpha = np.clip((150 - m) / 70.0, 0, 1)  # m >= 150 -> fully bg, m <= 80 -> fully kept
    # despill: pull the magenta tint out of half-transparent edge pixels
    spill = np.clip(np.minimum(r, b) - g - 40, 0, None) * (1 - alpha)
    a[..., 0] -= spill * 0.8
    a[..., 2] -= spill * 0.8
    rgba = np.dstack([np.clip(a, 0, 255), alpha * 255]).astype(np.uint8)
    out = Image.fromarray(rgba, "RGBA")
    # drop tiny alpha noise
    al = out.getchannel("A").point(lambda v: 0 if v < 24 else v)
    out.putalpha(al)
    return out


def main():
    os.makedirs(os.path.join(HERE, "icons"), exist_ok=True)
    tiles = []
    for sheet, names in NAMES.items():
        im = key_out(Image.open(os.path.join(HERE, "sheets", sheet + ".png")))
        W, H = im.size
        # every blob belongs to the cell its centre is in (tall bottles poke into the cell above)
        alpha = np.asarray(im.getchannel("A"))
        lab, n = ndimage.label(alpha > 10)
        cents = ndimage.center_of_mass(alpha > 10, lab, range(1, n + 1))
        owner = np.zeros(n + 1, dtype=int) - 1
        for k, (yy, xx) in enumerate(cents, start=1):
            owner[k] = min(int(yy * 3 // H), 2) * 3 + min(int(xx * 3 // W), 2)
        own = owner[lab]
        for i, name in enumerate(names):
            al = np.where((own == i) & (lab > 0), alpha, 0).astype(np.uint8)
            cell = im.copy()
            cell.putalpha(Image.fromarray(al, "L"))
            box = cell.getchannel("A").point(lambda v: 255 if v > 60 else 0).getbbox()
            assert box, (sheet, name, "empty cell")
            cell = cell.crop(box)
            side = int(max(cell.size) * 1.08)
            sq = Image.new("RGBA", (side, side), (0, 0, 0, 0))
            sq.paste(cell, ((side - cell.size[0]) // 2, (side - cell.size[1]) // 2))
            sq = sq.resize((256, 256), Image.LANCZOS)
            sq.save(os.path.join(HERE, "icons", name + ".png"))
            tiles.append(sq)
    # self-check: corners transparent, centre opaque
    for t in tiles:
        assert t.getpixel((2, 2))[3] == 0 and t.getchannel("A").getextrema()[1] == 255
    prev = Image.new("RGBA", (256 * 9, 256 * 5), (40, 44, 84, 255))
    for i, t in enumerate(tiles):
        prev.alpha_composite(t, ((i % 9) * 256, (i // 9) * 256))
    prev.save(os.path.join(HERE, "icons", "_preview.png"))
    print("ok", len(tiles))


main()
