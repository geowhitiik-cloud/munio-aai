"""Valida todos los JSON de esquemas/ejemplos contra incidente.schema.json.

Uso: python esquemas/validar.py     (requiere: pip install jsonschema)
Sale con código 1 si algún ejemplo válido falla o si un ejemplo inválido pasa.
Los ejemplos cuyo nombre empieza por "invalido_" DEBEN ser rechazados.
"""
import json
import sys
from pathlib import Path

from jsonschema import Draft202012Validator, FormatChecker

base = Path(__file__).parent
validador = Draft202012Validator(
    json.loads((base / "incidente.schema.json").read_text(encoding="utf-8")),
    format_checker=FormatChecker(),
)

fallos = 0
for ruta in sorted((base / "ejemplos").glob("*.json")):
    errores = sorted(validador.iter_errors(json.loads(ruta.read_text(encoding="utf-8"))), key=str)
    debe_fallar = ruta.name.startswith("invalido_")
    if errores and not debe_fallar:
        fallos += 1
        print(f"FALLA   {ruta.name}")
        for e in errores:
            print(f"        {'/'.join(map(str, e.path)) or '(raíz)'}: {e.message}")
    elif errores:
        print(f"OK      {ruta.name} rechazado como se esperaba: {errores[0].message}")
    elif debe_fallar:
        fallos += 1
        print(f"FALLA   {ruta.name} debía ser rechazado y pasó")
    else:
        print(f"OK      {ruta.name}")

sys.exit(1 if fallos else 0)
