"""Carga los datos en SQLite, corre las consultas en orden y muestra el resultado.

Uso:  python correr.py            (no necesita instalar nada)
      python correr.py --prueba   (además compara con la cifra que muestra la aplicación)
"""
import csv
import pathlib
import sqlite3
import sys

AQUI = pathlib.Path(__file__).resolve().parent
UNIDADES_APLICACION = 2475      # lo que muestra la aplicación con estos mismos datos


def cargar(con: sqlite3.Connection, tabla: str) -> int:
    with open(AQUI / "datos" / f"{tabla}.csv", encoding="utf-8", newline="") as archivo:
        filas = list(csv.reader(archivo))
    columnas = filas[0]
    con.executemany(f"INSERT INTO {tabla} ({', '.join(columnas)}) VALUES ({', '.join('?' * len(columnas))})", filas[1:])
    return len(filas) - 1


def consultas(archivo: str) -> list[str]:
    """Separa las consultas de un archivo. sqlite3.complete_statement reconoce los ; dentro de textos y comentarios."""
    partes, actual = [], ""
    for linea in (AQUI / archivo).read_text(encoding="utf-8").splitlines(keepends=True):
        actual += linea
        if sqlite3.complete_statement(actual):
            partes.append(actual)
            actual = ""
    return partes


def mostrar(cursor: sqlite3.Cursor) -> list[tuple]:
    filas = cursor.fetchall()
    tabla = [[c[0] for c in cursor.description]] + [["" if v is None else f"{v:,.0f}" if isinstance(v, float) and v.is_integer() else str(v) for v in f] for f in filas]
    anchos = [max(len(f[i]) for f in tabla) for i in range(len(tabla[0]))]
    for fila in tabla:
        print("  " + "  ".join(v.ljust(a) for v, a in zip(fila, anchos)))
    print()
    return filas


def main() -> int:
    con = sqlite3.connect(":memory:")
    con.executescript((AQUI / "01_tablas.sql").read_text(encoding="utf-8"))
    con.execute("PRAGMA foreign_keys = OFF")        # la prueba de calidad informa los productos sin ficha
    for tabla in ("productos", "movimiento_diario"):
        print(f"{tabla}: {cargar(con, tabla):,} filas")

    print("\nPruebas de calidad")
    fallas = [f for f in mostrar(con.execute(consultas("02_calidad.sql")[0])) if f[1]]
    if fallas:
        print("El cálculo no sigue: hay datos por corregir.")
        return 1

    con.executescript((AQUI / "03_venta_perdida.sql").read_text(encoding="utf-8"))
    resultados = [mostrar(con.execute(q)) for q in consultas("04_resumen.sql")]

    if "--prueba" in sys.argv:
        unidades = resultados[0][0][0]
        igual = unidades == UNIDADES_APLICACION
        print(f"Aplicación: {UNIDADES_APLICACION:,} · SQL: {unidades:,.0f} · {'iguales' if igual else 'DISTINTOS'}")
        return 0 if igual else 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
