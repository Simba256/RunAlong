#!/usr/bin/env python3
"""
Generate app icon using the actual Material Icons directions_run SVG
"""

from PIL import Image, ImageDraw
import subprocess
import os

def convert_svg_to_png(svg_path, png_path, size, color):
    """Convert SVG to PNG with specific color using Inkscape"""
    # Use Inkscape to convert SVG to PNG
    cmd = [
        'inkscape',
        svg_path,
        '--export-type=png',
        f'--export-filename={png_path}',
        f'--export-width={size}',
        f'--export-height={size}',
    ]
    subprocess.run(cmd, capture_output=True)

def create_icons():
    orange = (252, 76, 2)  # #FC4C02
    black_bg = (13, 13, 13)  # #0D0D0D

    svg_file = '/tmp/directions_run.svg'

    # Check if Inkscape is available
    try:
        result = subprocess.run(['which', 'inkscape'], capture_output=True)
        has_inkscape = result.returncode == 0
    except:
        has_inkscape = False

    if not has_inkscape:
        print("Inkscape not found, using cairosvg instead...")
        try:
            import cairosvg
            from io import BytesIO

            # Read and modify SVG to change color
            with open(svg_file, 'r') as f:
                svg_content = f.read()

            # Replace the fill color with orange
            svg_content = svg_content.replace('fill="#000000"', f'fill="rgb({orange[0]},{orange[1]},{orange[2]})"')
            svg_content = svg_content.replace('fill="#000"', f'fill="rgb({orange[0]},{orange[1]},{orange[2]})"')
            svg_content = svg_content.replace('fill="black"', f'fill="rgb({orange[0]},{orange[1]},{orange[2]})"')
            # Add fill if not present
            if 'fill=' not in svg_content and '<path' in svg_content:
                svg_content = svg_content.replace('<path', f'<path fill="rgb({orange[0]},{orange[1]},{orange[2]})"')

            # Create the runner icon
            png_data = cairosvg.svg2png(
                bytestring=svg_content.encode('utf-8'),
                output_width=600,
                output_height=600
            )
            runner_img = Image.open(BytesIO(png_data))

        except ImportError:
            print("Error: Neither Inkscape nor cairosvg is available")
            print("Please install one of them:")
            print("  sudo apt install inkscape")
            print("  or")
            print("  pip install cairosvg")
            return
    else:
        # Use Inkscape
        convert_svg_to_png(svg_file, '/tmp/runner.png', 600, orange)
        runner_img = Image.open('/tmp/runner.png')

    # Create full icon with circle and runner
    size = 1024
    full_img = Image.new('RGBA', (size, size), black_bg + (255,))
    draw = ImageDraw.Draw(full_img)

    # Draw circle background with orange tint
    circle_radius = 400
    center = size // 2
    bg_tint = (
        int(black_bg[0] + (orange[0] - black_bg[0]) * 0.1),
        int(black_bg[1] + (orange[1] - black_bg[1]) * 0.1),
        int(black_bg[2] + (orange[2] - black_bg[2]) * 0.1),
    )
    draw.ellipse(
        [(center - circle_radius, center - circle_radius),
         (center + circle_radius, center + circle_radius)],
        fill=bg_tint
    )

    # Draw orange circle border
    border_width = 12
    draw.ellipse(
        [(center - circle_radius, center - circle_radius),
         (center + circle_radius, center + circle_radius)],
        outline=orange,
        width=border_width
    )

    # Paste runner icon in center
    runner_size = 450
    runner_resized = runner_img.resize((runner_size, runner_size), Image.Resampling.LANCZOS)

    # Create orange runner by colorizing
    runner_orange = Image.new('RGBA', runner_resized.size)
    draw_runner = ImageDraw.Draw(runner_orange)

    # Copy alpha channel and apply orange color
    pixels = runner_resized.load()
    pixels_orange = runner_orange.load()

    for y in range(runner_resized.size[1]):
        for x in range(runner_resized.size[0]):
            r, g, b, a = pixels[x, y]
            # Apply orange color with original alpha
            pixels_orange[x, y] = (orange[0], orange[1], orange[2], a)

    # Paste in center
    runner_pos = ((size - runner_size) // 2, (size - runner_size) // 2)
    full_img.paste(runner_orange, runner_pos, runner_orange)

    full_img = full_img.convert('RGB')
    full_img.save('assets/icon.png', 'PNG')
    print("✓ Generated: assets/icon.png")

    # Create foreground icon (just the runner)
    foreground_img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    fg_runner_size = 600
    fg_runner = runner_img.resize((fg_runner_size, fg_runner_size), Image.Resampling.LANCZOS)

    # Colorize to orange
    fg_runner_orange = Image.new('RGBA', fg_runner.size)
    fg_pixels = fg_runner.load()
    fg_pixels_orange = fg_runner_orange.load()

    for y in range(fg_runner.size[1]):
        for x in range(fg_runner.size[0]):
            r, g, b, a = fg_pixels[x, y]
            fg_pixels_orange[x, y] = (orange[0], orange[1], orange[2], a)

    fg_pos = ((size - fg_runner_size) // 2, (size - fg_runner_size) // 2)
    foreground_img.paste(fg_runner_orange, fg_pos, fg_runner_orange)

    foreground_img.save('assets/icon_foreground.png', 'PNG')
    print("✓ Generated: assets/icon_foreground.png")

    print("\n✓ Icons generated using Material Icons SVG!")

if __name__ == '__main__':
    create_icons()
