# MessMate PWA Icons

## Required Icons

You need to create these icon files in this directory:

```
web/icons/
├── favicon.ico              (32x32 or 64x64)
├── Icon-192.png            (192x192 - for home screen)
├── Icon-512.png            (512x512 - for splash screen)
├── Icon-180.png            (180x180 - for iOS home screen)
└── maskable_icon.png       (512x512 - transparent with safe zone)
```

## How to Generate Icons

### Option 1: Online Tool (Easiest)
1. Go to: https://www.favicon-generator.org/
2. Upload your 512x512 PNG image
3. Download all sizes
4. Copy to this directory

### Option 2: Using ImageMagick (CLI)
```bash
# Install ImageMagick
# macOS: brew install imagemagick
# Ubuntu: sudo apt-get install imagemagick
# Windows: choco install imagemagick

# From source.png (512x512 or larger):
convert source.png -resize 192x192 Icon-192.png
convert source.png -resize 512x512 Icon-512.png
convert source.png -resize 180x180 Icon-180.png
convert source.png -resize 64x64 favicon.ico
```

### Option 3: Using Python PIL
```python
from PIL import Image

source = Image.open('source.png')
source.resize((192, 192)).save('Icon-192.png')
source.resize((512, 512)).save('Icon-512.png')
source.resize((180, 180)).save('Icon-180.png')
source.resize((64, 64)).save('favicon.ico')
```

## Simple Logo Design (DIY)

If you don't have a logo, create a simple one:

```
Colors:
- Primary Blue: #2196F3
- White: #FFFFFF

Design:
- Blue circle background
- White "M" for MessMate
- Simple, clean, scalable
```

Use: Figma, Canva, or GIMP to create 512x512 PNG, then resize.

## Maskable Icon (for adaptive icons)

Create a version with transparency and safe zone:

```
- Center logo in 384x384 zone (of 512x512)
- Transparent background
- Save as maskable_icon.png
- Android will apply different shapes (circle, square, etc.)
```

## File Locations After Creating

```
D:\MessMate-main\web\
├── index.html
├── manifest.json
├── flutter_service_worker.js
└── icons/
    ├── favicon.ico
    ├── Icon-192.png
    ├── Icon-512.png
    ├── Icon-180.png
    └── maskable_icon.png
```

## Verification

Check that all icons are:
- ✓ Correct size (PNG for icons, ICO for favicon)
- ✓ RGB color mode (not CMYK)
- ✓ At least 32x32 pixels
- ✓ Square (same width and height)
