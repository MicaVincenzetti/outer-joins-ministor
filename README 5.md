# outer-joins-ministore

Auditoría de inventario y ventas de **MiniStore**, una tienda minorista, usando `LEFT JOIN`, `RIGHT JOIN` y `FULL OUTER JOIN`. El objetivo es detectar los casos que un `INNER JOIN` esconde: productos que nunca se vendieron y ventas registradas con productos que no existen en el catálogo.

## Contenido

| Archivo | Qué contiene |
|---|---|
| `schema.sql` | Crea las tablas `productos` (9 filas) y `ventas` (10 filas) con datos de prueba. |
| `soluciones.sql` | Las tres consultas de negocio. Cada una tiene una vista completa (a) y una versión que aísla los `NULL` con `WHERE ... IS NULL` (b). |
| `README.md` | Esta documentación. |

## Cómo ejecutarlo (SQL Server / SSMS)

1. Creá y seleccioná una base de datos de prueba:
   ```sql
   CREATE DATABASE MiniStore_DB;
   GO
   USE MiniStore_DB;
   ```
2. Ejecutá `schema.sql` completo. Se puede correr varias veces porque empieza con `DROP TABLE IF EXISTS`.
3. Ejecutá `soluciones.sql` y revisá un resultado por consulta.

## Resultados

| Consulta | Filas | Qué muestra |
|---|---|---|
| 1a. LEFT JOIN completo | 11 | Los 9 productos con sus ventas (101 y 102 aparecen dos veces porque se vendieron dos veces) |
| 1b. LEFT JOIN filtrado | 2 | Productos 108 (Hub USB-C 7p) y 109 (Parlante Bluetooth), nunca vendidos |
| 2a. RIGHT JOIN completo | 10 | Las 10 ventas con los datos del producto cuando existe |
| 2b. RIGHT JOIN filtrado | 1 | Venta 10, con `producto_id = 999` inexistente en el catálogo |
| 3a. FULL OUTER JOIN completo | 12 | 9 coincidencias, 2 productos sin ventas y 1 venta sin producto |
| 3b. FULL OUTER JOIN filtrado | 3 | Solo las inconsistencias: productos 108 y 109, y la venta 10 |

## Preguntas de análisis

### 1. ¿Por qué `LEFT JOIN` en la Consulta 1 y no `INNER JOIN`? ¿Qué se perdería?

La pregunta es "¿qué productos del catálogo nunca se vendieron?". Esos productos, por definición, no tienen ninguna fila en `ventas`, y un `INNER JOIN` solo devuelve filas con coincidencia en ambas tablas. Con `INNER JOIN` el Hub USB-C 7p (108) y el Parlante Bluetooth (109) **desaparecerían del resultado**, y justo ellos son la respuesta. Se vería un resultado de 9 filas que parece completo y esconde el problema. Con `LEFT JOIN` desde `productos`, el catálogo entero se conserva y los productos sin ventas aparecen con `NULL` en las columnas de `ventas`.

### 2. ¿Por qué `RIGHT JOIN` en la Consulta 2? ¿Qué tabla queda a la izquierda y cuál a la derecha?

La pregunta ahora se invierte: "¿hay ventas cuyo producto no está en el catálogo?". Hay que conservar **todas las ventas**. En mi consulta, `productos` está a la izquierda (es la tabla del `FROM`) y `ventas` a la derecha (la del `JOIN`). Como el `RIGHT JOIN` devuelve todas las filas de la tabla derecha, no se pierde ninguna venta. La venta 10, que apunta al `producto_id = 999`, aparece con `NULL` en las columnas de `productos`. Si dejara el `RIGHT JOIN` pero invirtiera el orden de las tablas, el resultado cambiaría por completo (se conservaría el catálogo y no las ventas).

### 3. ¿Qué representan los `NULL`?

Los `NULL` no son un error: son la señal que busca el análisis.

- **Consulta 1 (`venta_id` es `NULL`):** el producto del catálogo no tiene ninguna venta asociada. Por ejemplo, la fila del producto 108 (Hub USB-C 7p) tiene `venta_id = NULL`: ese producto está en el catálogo pero nunca se vendió.
- **Consulta 2 (`producto_id` de `productos` es `NULL`):** la venta apunta a un producto que no existe en el catálogo. Por ejemplo, la venta 10 tiene `producto_id_venta = 999` y `producto_id_catalogo = NULL`: es un registro huérfano, probablemente un error de carga de datos.

### 4. ¿Cuándo usaría `FULL OUTER JOIN` en un caso real?

Cuando necesito **auditar la consistencia entre dos fuentes** y no sé de antemano de qué lado está el problema. Un ejemplo real: conciliar los pagos del sistema contable contra los de la pasarela de cobros. Hay pagos que están en uno y no en el otro, y en ambos sentidos. Con `FULL OUTER JOIN` obtengo, en una sola consulta, las coincidencias, lo que solo está en la tabla A y lo que solo está en la B. En este ejercicio, la Consulta 3 muestra en una sola vista los dos productos sin ventas y la venta sin producto. Para análisis normales de ventas por producto conviene usar `INNER` o `LEFT JOIN`, que son más simples de leer. En MySQL, que no soporta `FULL OUTER JOIN`, se puede simular con un `LEFT JOIN` unido (`UNION`) a un `RIGHT JOIN`.

**Autora:** Micaela Vincenzetti
