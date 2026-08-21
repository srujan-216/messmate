#!/usr/bin/env python3
"""
MessMate PWA Icon Generator
===========================

Generates PWA icons in multiple sizes from a source image.

Usage:
    python3 generate_icons.py                    # Uses default MessMate logo
    python3 generate_icons.py --source logo.png # Uses custom logo
    python3 generate_icons.py --simple           # Creates simple blue M logo

Requirements:
    pip install pillow
"""

import os
import sys
from PIL import Image, ImageDraw, ImageFont
import argparse

# Icon sizes needed for PWA
ICON_SIZES = {
    "Icon-192.png": (192, 192),
    "Icon-512.png": (512, 512),
    "Icon-180.png": (180, 180),
    "Icon-maskable-192.png": (192, 192),
    "Icon-maskable-512.png": (512, 512),
    "favicon.ico": (64, 64),
}

def create_simple_logo(size=512):
    """Create a simple blue MessMate logo with white 'M'"""
    # Create blue circle background
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Blue circle (#2196F3)
    blue = (33, 150, 243, 255)
    draw.ellipse([0, 0, size-1, size-1], fill=blue)

    # White "M" text
    white = (255, 255, 255, 255)
    text = "M"

    # Try to use a nice font, fall back to default if not available
    try:
        font_size = int(size * 0.6)
        font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", font_size)
    except:
        font = ImageFont.load_default()

    # Get text bbox to center it
    bbox = draw.textbbox((0, 0), text, font=font)
    text_width = bbox[2] - bbox[0]
    text_height = bbox[3] - bbox[1]

    x = (size - text_width) // 2
    y = (size - text_height) // 2

    draw.text((x, y), text, fill=white, font=font)

    return img

def generate_icons(source_path=None, output_dir="web/icons"):
    """Generate PWA icons from source image or create simple logo"""

    # Create output directory
    os.makedirs(output_dir, exist_ok=True)

    # Load or create source image
    if source_path and os.path.exists(source_path):
        print(f"📷 Loading source image: {source_path}")
        source = Image.open(source_path).convert("RGBA")
        print(f"   Size: {source.size}")
    else:
        print("🎨 Creating simple MessMate logo...")
        source = create_simple_logo(512)

    # Generate all icon sizes
    for filename, size in ICON_SIZES.items():
        output_path = os.path.join(output_dir, filename)

        # Resize image
        icon = source.resize(size, Image.Resampling.LANCZOS)

        # Convert to RGB for .ico files, keep RGBA for PNG
        if filename.endswith(".ico"):
            icon = icon.convert("RGB")

        # Save
        icon.save(output_path)
        print(f"✅ Created: {output_path} ({size[0]}x{size[1]})")

    print(f"\n✨ All icons generated in {output_dir}/")
    print("\nNext steps:")
    print("1. Review the generated icons")
    print("2. Customize if needed (colors, text, etc.)")
    print("3. Run: flutter build web --release")

def create_custom_logo(output_dir="web/icons", bg_color="#2196F3", text="M", text_color="#FFFFFF"):
    """Create custom logo with specified colors"""
    print(f"🎨 Creating custom logo...")
    print(f"   Background: {bg_color}")
    print(f"   Text: {text}")
    print(f"   Text Color: {text_color}")

    # Convert hex colors to RGB
    def hex_to_rgb(hex_color):
        hex_color = hex_color.lstrip("#")
        return tuple(int(hex_color[i:i+2], 16) for i in (0, 2, 4))

    bg_rgb = hex_to_rgb(bg_color)
    text_rgb = hex_to_rgb(text_color)

    # Create 512x512 base
    source = Image.new("RGBA", (512, 512), bg_rgb + (255,))
    draw = ImageDraw.Draw(source)

    # Add text
    try:
        font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 300)
    except:
        font = ImageFont.load_default()

    bbox = draw.textbbox((0, 0), text, font=font)
    text_width = bbox[2] - bbox[0]
    text_height = bbox[3] - bbox[1]

    x = (512 - text_width) // 2
    y = (512 - text_height) // 2

    draw.text((x, y), text, fill=text_rgb + (255,), font=font)

    # Generate all sizes
    os.makedirs(output_dir, exist_ok=True)

    for filename, size in ICON_SIZES.items():
        output_path = os.path.join(output_dir, filename)
        icon = source.resize(size, Image.Resampling.LANCZOS)

        if filename.endswith(".ico"):
            icon = icon.convert("RGB")

        icon.save(output_path)
        print(f"✅ {filename}")

    print(f"\n✨ Custom icons created in {output_dir}/")

def main():
    parser = argparse.ArgumentParser(
        description="Generate PWA icons for MessMate",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  # Create simple MessMate logo
  python3 generate_icons.py

  # Use custom logo
  python3 generate_icons.py --source my-logo.png

  # Create custom colored logo
  python3 generate_icons.py --custom --bg-color "#FF5722" --text "M"
        """
    )

    parser.add_argument(
        "--source", "-s",
        help="Path to source image (512x512 or larger PNG/JPG)"
    )

    parser.add_argument(
        "--output", "-o",
        default="web/icons",
        help="Output directory (default: web/icons)"
    )

    parser.add_argument(
        "--custom", "-c",
        action="store_true",
        help="Create custom logo instead of using source"
    )

    parser.add_argument(
        "--bg-color", "--bg",
        default="#2196F3",
        help="Background color for custom logo (default: #2196F3)"
    )

    parser.add_argument(
        "--text-color", "--fg",
        default="#FFFFFF",
        help="Text color for custom logo (default: #FFFFFF)"
    )

    parser.add_argument(
        "--text", "-t",
        default="M",
        help="Text for custom logo (default: M)"
    )

    args = parser.parse_args()

    try:
        import PIL
    except ImportError:
        print("❌ Pillow not installed!")
        print("Install with: pip3 install pillow")
        sys.exit(1)

    if args.custom:
        create_custom_logo(
            args.output,
            args.bg_color,
            args.text,
            args.text_color
        )
    else:
        generate_icons(args.source, args.output)

if __name__ == "__main__":
    main()
