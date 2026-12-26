-- Pruebas de calidad. Cada fila es una prueba y debe dar 0 casos; si no, el cálculo no sigue.
SELECT 'venta o inventario negativo' AS prueba, COUNT(*) AS casos
FROM movimiento_diario WHERE venta < 0 OR inventario < 0
UNION ALL
SELECT 'producto sin ficha', COUNT(*)
FROM movimiento_diario m LEFT JOIN productos p USING (producto) WHERE p.producto IS NULL
UNION ALL
SELECT 'días faltantes en un producto', COUNT(*)
FROM (SELECT julianday(fecha) - julianday(LAG(fecha) OVER (PARTITION BY producto ORDER BY fecha)) AS salto
      FROM movimiento_diario) WHERE salto > 1
UNION ALL
SELECT 'producto que no llega al último día', COUNT(*)
FROM (SELECT producto FROM movimiento_diario GROUP BY producto
      HAVING MAX(fecha) < (SELECT MAX(fecha) FROM movimiento_diario));
