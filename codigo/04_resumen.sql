-- Tres preguntas del negocio sobre la venta perdida. Los productos en salida no se cuentan: no se van a reponer.

-- 1. ¿Cuánto se dejó de vender?
SELECT ROUND(SUM(v.perdida)) AS unidades, ROUND(SUM(v.perdida * p.precio)) AS pesos,
       ROUND(100.0 * SUM(v.perdida) / (SUM(v.perdida) + (SELECT SUM(m.venta) FROM movimiento_diario m JOIN productos q USING (producto) WHERE q.en_salida = 0)), 1) AS porcentaje
FROM venta_perdida v JOIN productos p USING (producto) WHERE p.en_salida = 0;

-- 2. ¿Dónde se concentra? Diez productos y su participación acumulada
WITH por_producto AS (
    SELECT p.nombre, p.linea, COUNT(*) AS dias_sin_producto, SUM(v.perdida) AS unidades, SUM(v.perdida * p.precio) AS pesos
    FROM venta_perdida v JOIN productos p USING (producto) WHERE p.en_salida = 0
    GROUP BY p.producto
)
SELECT nombre, linea, dias_sin_producto, ROUND(unidades) AS unidades, ROUND(pesos) AS pesos,
       ROUND(100.0 * SUM(pesos) OVER (ORDER BY pesos DESC) / SUM(pesos) OVER (), 1) AS acumulado
FROM por_producto ORDER BY pesos DESC LIMIT 10;

-- 3. ¿Mejora o empeora? Total de cada mes y cambio frente al anterior
WITH por_mes AS (
    SELECT substr(v.fecha, 1, 7) AS mes, SUM(v.perdida * p.precio) AS pesos
    FROM venta_perdida v JOIN productos p USING (producto) WHERE p.en_salida = 0
    GROUP BY mes
)
SELECT mes, ROUND(pesos) AS pesos, ROUND(100.0 * (pesos / LAG(pesos) OVER (ORDER BY mes) - 1), 1) AS cambio
FROM por_mes ORDER BY mes;
