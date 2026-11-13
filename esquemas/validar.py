
"""Valida los ejemplos de incidentes y bloqueos de MUNIO AAI.

Uso: python esquemas/validar.py
Requiere: pip install jsonschema

Los archivos cuyo nombre empieza por "invalido_" deben rechazarse.
"""
import json
import sys
from pathlib import Path

from jsonschema import Draft202012Validator, FormatChecker

base = Path(__file__).parent
ejemplos = base / "ejemplos"
format_checker = FormatChecker()

esquemas = {
    "incidente": Draft202012Validator(
        json.loads((base / "incidente.schema.json").read_text(encoding="utf-8")),
        format_checker=format_checker,
    ),
    "bloqueo": Draft202012Validator(
        json.loads((base / "bloqueo.schema.json").read_text(encoding="utf-8")),
        format_checker=format_checker,
    ),
}

fallos = 0

for ruta in sorted(ejemplos.glob("*.json")):
    tipo = "bloqueo" if "bloqueo" in ruta.stem else "incidente"
    validador = esquemas[tipo]

    try:
        datos = json.loads(ruta.read_text(encoding="utf-8"))
        errores = sorted(
            validador.iter_errors(datos),
            key=lambda error: str(error.path),
        )
    except (json.JSONDecodeError, OSError) as error:
        errores = [error]

    debe_fallar = ruta.name.startswith("invalido_")

    if errores and not debe_fallar:
        fallos += 1
        print(f"FALLA   {ruta.name} ({tipo})")
        for error in errores:
            print(f"        {error}")
    elif errores:
        print(f"OK      {ruta.name} rechazado como se esperaba")
    elif debe_fallar:
        fallos += 1
        print(f"FALLA   {ruta.name}: debía ser rechazado y pasó")
    else:
        print(f"OK      {ruta.name} ({tipo})")

if fallos:
    print(f"\nResultado: {fallos} fallo(s).")
else:
    print("\nResultado: todos los ejemplos han pasado.")

sys.exit(1 if fallos else 0)
