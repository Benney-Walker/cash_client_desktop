# App icon

Concept A, the "CC" monogram on the Indigo Aurora tile (#4F46E5 to #0E7490), the same mark as the sidebar tile.

| File | Use |
|---|---|
| `app_icon.svg` | Main artwork, used for 32 px and up |
| `app_icon_small.svg` | Heavier strokes and a full-bleed tile, used for 16 and 24 px so the letters stay readable in the title bar and file lists |
| `app_icon_1024.png` | Large render for the installer wizard image, store listings and slides |
| `../../windows/runner/resources/app_icon.ico` | Windows icon with 16, 24, 32, 48, 64, 128 and 256 px frames |

## Rebuilding the .ico

From the repo root, with `rsvg-convert` and Python Pillow installed:

```bash
mkdir -p /tmp/icon
for s in 32 48 64 128 256; do rsvg-convert -w $s -h $s assets/icon/app_icon.svg -o /tmp/icon/$s.png; done
for s in 16 24; do rsvg-convert -w $s -h $s assets/icon/app_icon_small.svg -o /tmp/icon/$s.png; done
python3 -c "
from PIL import Image
sizes = [16, 24, 32, 48, 64, 128, 256]
imgs = [Image.open(f'/tmp/icon/{s}.png').convert('RGBA') for s in sizes]
imgs[-1].save('windows/runner/resources/app_icon.ico', format='ICO',
              sizes=[(s, s) for s in sizes], append_images=imgs[:-1])
"
```

The `.ico` is compiled into the `.exe` by `windows/runner/Runner.rc`, so the taskbar, title bar, Alt+Tab and the Inno Setup shortcuts all pick it up.
