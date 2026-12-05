-- ══════════════════════════════════════════
-- MiniStore — Soluciones con Outer JOINs
-- Autor: Micaela Vincenzetti
-- Fecha: 2026-12-05
-- ══════════════════════════════════════════


-- ── CONSULTA 1: LEFT JOIN ─────────────────
-- Pregunta de negocio: ¿Qué productos del catálogo nunca fueron vendidos?
-- Mostrá todos los productos y sus ventas asociadas.
-- Los productos sin ventas aparecerán con NULL en las columnas de ventas.

-- 1a) Vista completa: los 9 productos con sus ventas (11 filas: 101 y 102
--     aparecen dos veces porque se vendieron dos veces; 108 y 109 con NULL).
SELECT p.producto_id,
       p.nombre,
       p.categoria,
       p.precio,
       v.venta_id,
       v.cantidad,
       v.fecha_venta
FROM productos p
LEFT JOIN ventas v ON p.producto_id = v.producto_id
ORDER BY p.producto_id, v.venta_id;

-- 1b) Respuesta directa: solo los productos sin ventas (NULL en venta_id).
-- Esperado: 108 Hub USB-C 7p y 109 Parlante Bluetooth.
SELECT p.producto_id,
       p.nombre,
       p.categoria,
       p.precio,
       v.venta_id
FROM productos p
LEFT JOIN ventas v ON p.producto_id = v.producto_id
WHERE v.venta_id IS NULL
ORDER BY p.producto_id;


-- ── CONSULTA 2: RIGHT JOIN ────────────────
-- Pregunta de negocio: ¿Existen ventas registradas con productos
-- que no figuran en nuestro catálogo? (posible error de carga de datos)
-- Los registros huérfanos aparecerán con NULL en las columnas de productos.
-- Tabla izquierda: productos. Tabla derecha: ventas (devuelve todas sus filas).

-- 2a) Vista completa: las 10 ventas con los datos del producto cuando existe.
SELECT v.venta_id,
       v.producto_id AS producto_id_venta,
       v.cliente_id,
       v.cantidad,
       v.fecha_venta,
       p.producto_id AS producto_id_catalogo,
       p.nombre
FROM productos p
RIGHT JOIN ventas v ON p.producto_id = v.producto_id
ORDER BY v.venta_id;

-- 2b) Respuesta directa: solo las ventas huérfanas (NULL en productos).
-- Esperado: venta 10 con producto_id = 999.
SELECT v.venta_id,
       v.producto_id AS producto_id_venta,
       v.cliente_id,
       v.cantidad,
       v.fecha_venta,
       p.producto_id AS producto_id_catalogo
FROM productos p
RIGHT JOIN ventas v ON p.producto_id = v.producto_id
WHERE p.producto_id IS NULL
ORDER BY v.venta_id;


-- ── CONSULTA 3: FULL OUTER JOIN ───────────
-- Pregunta de negocio: Vista completa de auditoría que muestre
-- todos los productos y todas las ventas sin perder ninguna fila,
-- identificando tanto productos sin ventas como ventas sin producto.

-- 3a) Vista completa (12 filas: 9 coincidencias + 2 productos sin ventas
--     + 1 venta sin producto).
SELECT p.producto_id AS producto_id_catalogo,
       p.nombre,
       v.venta_id,
       v.producto_id AS producto_id_venta,
       v.cantidad,
       v.fecha_venta
FROM productos p
FULL OUTER JOIN ventas v ON p.producto_id = v.producto_id
ORDER BY COALESCE(p.producto_id, v.producto_id), v.venta_id;

-- 3b) Solo las inconsistencias: productos sin ventas y ventas sin producto.
-- Esperado: 3 filas (productos 108 y 109, y la venta 10).
SELECT p.producto_id AS producto_id_catalogo,
       p.nombre,
       v.venta_id,
       v.producto_id AS producto_id_venta
FROM productos p
FULL OUTER JOIN ventas v ON p.producto_id = v.producto_id
WHERE p.producto_id IS NULL
   OR v.venta_id IS NULL
ORDER BY COALESCE(p.producto_id, v.producto_id);
