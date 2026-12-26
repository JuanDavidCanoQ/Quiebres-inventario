-- Tablas de entrada. SQLite 3.25 o posterior (usa funciones de ventana en los pasos siguientes).
DROP TABLE IF EXISTS productos;
CREATE TABLE productos (
    producto    TEXT PRIMARY KEY,
    nombre      TEXT NOT NULL,
    linea       TEXT NOT NULL,
    precio      INTEGER NOT NULL CHECK (precio > 0),
    en_salida   INTEGER NOT NULL CHECK (en_salida IN (0, 1))   -- 1: se está retirando, no se repone
);

DROP TABLE IF EXISTS movimiento_diario;
CREATE TABLE movimiento_diario (
    fecha       TEXT NOT NULL,                                 -- AAAA-MM-DD
    producto    TEXT NOT NULL REFERENCES productos (producto),
    venta       INTEGER NOT NULL,                              -- unidades vendidas en el día
    inventario  INTEGER NOT NULL,                              -- unidades al cierre del día
    PRIMARY KEY (producto, fecha)
);
