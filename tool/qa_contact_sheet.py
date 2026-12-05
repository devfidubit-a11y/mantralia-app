"""Reúne capturas nativas ya generadas por Flutter integration_test."""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

root = Path(__file__).resolve().parents[1]
shots = [
    ("22-luma-hoy", "01 · Hoy"),
    ("23-luma-explorar", "02 · Explorar"),
    ("25-luma-plan", "03 · Planificar"),
    ("26-luma-en-curso", "04 · En curso"),
    ("27-luma-avance-parcial", "05 · Reconocer"),
    ("28-luma-reconocimiento", "06 · Paso realizado"),
    ("29-luma-progreso", "07 · Progreso"),
    ("31-luma-diario", "08 · Diario"),
]
width, gap, margin = 320, 24, 32
height = round(width * 2796 / 1290)
canvas = Image.new("RGB", (margin * 2 + width * 4 + gap * 3, 160 + (height + 65) * 2), "#182015")
draw = ImageDraw.Draw(canvas)
heading = ImageFont.truetype(str(root / "assets/fonts/BricolageGrotesque.ttf"), 34)
body = ImageFont.truetype(str(root / "assets/fonts/Manrope.ttf"), 17)
draw.text((margin, 24), "Mantralia · Nueva experiencia móvil", fill="#F2F5ED", font=heading)
draw.text((margin, 76), "Capturas de Flutter en iPhone 16 Plus · Datos de prueba · 17 octubre 2026", fill="#AFBDA4", font=body)
for i, (name, label) in enumerate(shots):
    source = Image.open(root / "qa/iphone16plus" / f"{name}.png").convert("RGB")
    source.thumbnail((width, height), Image.Resampling.LANCZOS)
    x = margin + (i % 4) * (width + gap)
    y = 140 + (i // 4) * (height + 65)
    draw.text((x, y), label, fill="#D1F792", font=body)
    canvas.paste(source, (x, y + 32))
canvas.save(root / "qa/luma-overview.png")
