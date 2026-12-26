# Venta perdida en SQL · Lost sales in SQL

**ES** · El mismo cálculo de la [aplicación](https://quiebres-inventario.vercel.app), escrito en SQL (SQLite) y con un ejecutor en Python que no necesita instalar nada.

```
python correr.py --prueba
```

| Archivo | Qué hace |
|---|---|
| `01_tablas.sql` | Tablas y restricciones |
| `02_calidad.sql` | Cuatro pruebas de calidad. Si una falla, el cálculo no sigue |
| `03_venta_perdida.sql` | Venta normal por producto y día, y lo que faltó en cada quiebre |
| `04_resumen.sql` | Cuánto se perdió, dónde se concentra y cómo cambia cada mes |
| `correr.py` | Carga los datos, corre todo en orden y compara con la aplicación |
| `datos/` | 120 productos y 21.960 registros diarios |

**Verificación:** 2.475 unidades en la aplicación y en SQL. También se comparó cada producto y cada día en 13 conjuntos de datos: 74.985 comparaciones, 0 diferencias.

Los datos son **sintéticos**: Andarela es una empresa ficticia, inventada desde cero.

**EN** · The same calculation as the [app](https://quiebres-inventario.vercel.app/?lang=en), written in SQL (SQLite) with a Python runner that needs no installation. Comments and column names are in Spanish.

| File | What it does |
|---|---|
| `01_tablas.sql` | Tables and constraints |
| `02_calidad.sql` | Four data quality tests. If one fails, the calculation stops |
| `03_venta_perdida.sql` | Normal sales by product and day, and the shortfall in each stockout |
| `04_resumen.sql` | How much was lost, where it is concentrated and how it changes each month |
| `correr.py` | Loads the data, runs everything in order and compares it with the app |
| `datos/` | 120 products and 21,960 daily records |

**Verification:** 2,475 units in both the app and SQL. Every product and day was also compared across 13 datasets: 74,985 comparisons, 0 differences.

The data is **synthetic**: Andarela is a fictional company, made up from scratch.
