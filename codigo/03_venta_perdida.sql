-- Venta perdida por falta de inventario, producto por producto y día por día.
-- Idea: un día sin inventario no muestra la demanda. Se estima con los días cercanos en que sí hubo producto.
DROP TABLE IF EXISTS venta_perdida;
CREATE TABLE venta_perdida AS
WITH RECURSIVE
dias AS (                         -- un producto nuevo se cuenta desde que tuvo inventario o venta por primera vez
    SELECT producto, CAST(julianday(fecha) AS INTEGER) AS dia, fecha,
           strftime('%w', fecha) AS dia_semana, venta, inventario
    FROM movimiento_diario m
    WHERE fecha >= (SELECT MIN(fecha) FROM movimiento_diario i
                    WHERE i.producto = m.producto AND (i.inventario > 0 OR i.venta > 0))
),
con_producto AS (
    SELECT * FROM dias WHERE inventario > 0
),
promedio_semana AS (              -- cuánto vende la empresa cada día de la semana
    SELECT dia_semana, AVG(venta) AS promedio FROM con_producto GROUP BY dia_semana
),
factor AS (                       -- 1,20 = vende 20 % más que un día promedio
    SELECT dia_semana, promedio / AVG(promedio) OVER () AS factor FROM promedio_semana
),
quiebre AS (
    SELECT d.producto, d.dia, d.fecha, d.venta, f.factor
    FROM dias d JOIN factor f USING (dia_semana)
    WHERE d.inventario = 0
),
ventana (orden, radio) AS (       -- primero 42 días a cada lado; si hay pocos datos, 84; si no, todo el periodo
    VALUES (1, 42), (2, 84), (3, NULL)
),
nivel_por_ventana AS (            -- venta normal alrededor del quiebre: los días cercanos pesan más
    SELECT q.producto, q.dia, v.orden,
           SUM(c.venta  * IIF(v.radio IS NULL, 1.0, 1 - ABS(c.dia - q.dia) / (v.radio + 1.0)))
         / SUM(f.factor * IIF(v.radio IS NULL, 1.0, 1 - ABS(c.dia - q.dia) / (v.radio + 1.0))) AS nivel
    FROM quiebre q
    CROSS JOIN ventana v
    JOIN con_producto c ON c.producto = q.producto
                       AND (v.radio IS NULL OR c.dia BETWEEN q.dia - v.radio AND q.dia + v.radio)
    JOIN factor f ON f.dia_semana = c.dia_semana
    GROUP BY q.producto, q.dia, v.orden
    HAVING COUNT(*) >= 14
),
esperada AS (                     -- se queda con la primera ventana que tenga datos suficientes
    SELECT q.*, n.nivel * q.factor AS esperada
    FROM quiebre q
    JOIN (SELECT producto, dia, nivel,
                 ROW_NUMBER() OVER (PARTITION BY producto, dia ORDER BY orden) AS n
          FROM nivel_por_ventana) n ON n.producto = q.producto AND n.dia = q.dia AND n.n = 1
),
-- El día en que se agota algo se vendió. Lo que faltó sale de otros días en que el producto vendió por lo menos eso.
cercanos AS (
    SELECT e.producto, e.dia, e.venta, e.esperada,
           c.venta * e.esperada / AVG(c.venta) OVER (PARTITION BY e.producto, e.dia) AS venta_ajustada
    FROM esperada e
    JOIN con_producto c ON c.producto = e.producto AND c.dia BETWEEN e.dia - 60 AND e.dia + 60
    WHERE e.venta > 0
),
faltante AS (
    SELECT producto, dia, AVG(venta_ajustada - venta) AS unidades, COUNT(*) AS casos
    FROM cercanos WHERE venta_ajustada >= venta
    GROUP BY producto, dia
),
-- Con menos de tres días comparables se usa una demanda de Poisson: cuánto más se esperaba vender si ya se vendió esa cantidad.
poisson (producto, dia, venta, media, i, p, numerador, denominador) AS (
    SELECT e.producto, e.dia, e.venta, e.esperada, 0, 1.0, 0.0, 1.0
    FROM esperada e LEFT JOIN faltante f USING (producto, dia)
    WHERE e.venta > 0 AND e.esperada > 0 AND COALESCE(f.casos, 0) < 3
    UNION ALL
    SELECT producto, dia, venta, media, i + 1,
           p * media / (venta + i + 1),
           numerador + p * media / (venta + i + 1) * (i + 1),
           denominador + p * media / (venta + i + 1)
    FROM poisson WHERE i < 400 AND (venta + i <= media OR p > 1e-12 * denominador)
),
faltante_poisson AS (
    SELECT producto, dia, numerador / denominador AS unidades
    FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY producto, dia ORDER BY i DESC) AS n FROM poisson) WHERE n = 1
)
SELECT e.producto, e.fecha, e.venta, e.esperada,
       CASE WHEN e.venta = 0 THEN e.esperada
            WHEN f.casos >= 3 THEN f.unidades
            ELSE COALESCE(x.unidades, 0) END AS perdida
FROM esperada e
LEFT JOIN faltante f USING (producto, dia)
LEFT JOIN faltante_poisson x USING (producto, dia);
