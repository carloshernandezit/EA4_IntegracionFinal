SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
USE jardineria;

SELECT prueba, dimension, nivel, encontrados, 0 AS esperado,
       IF(encontrados = 0, 'OK', 'FALLA') AS resultado
FROM (
  SELECT 'O01 Clientes sin nombre' AS prueba, 'Completitud' AS dimension, 'Crítica' AS nivel,
         COUNT(*) AS encontrados FROM cliente WHERE nombre_cliente IS NULL OR CHAR_LENGTH(TRIM(nombre_cliente)) = 0
  UNION ALL SELECT 'O02 Productos sin nombre', 'Completitud', 'Crítica', COUNT(*)
         FROM producto WHERE nombre IS NULL OR CHAR_LENGTH(TRIM(nombre)) = 0
  UNION ALL SELECT 'O03 Pedidos sin fecha_pedido', 'Completitud', 'Crítica', COUNT(*)
         FROM pedido WHERE fecha_pedido IS NULL
  UNION ALL SELECT 'O04 Detalles sin cantidad o sin precio_unidad', 'Completitud', 'Crítica', COUNT(*)
         FROM detalle_pedido WHERE cantidad IS NULL OR precio_unidad IS NULL
  UNION ALL SELECT 'O05 Pagos sin total o sin fecha_pago', 'Completitud', 'Crítica', COUNT(*)
         FROM pago WHERE total IS NULL OR fecha_pago IS NULL
  UNION ALL SELECT 'O06 Clientes sin región', 'Completitud', 'Advertencia', COUNT(*)
         FROM cliente WHERE region IS NULL OR CHAR_LENGTH(TRIM(region)) = 0
  UNION ALL SELECT 'O07 CodigoProducto repetido', 'Unicidad', 'Crítica', COUNT(*)
         FROM (SELECT CodigoProducto FROM producto GROUP BY CodigoProducto HAVING COUNT(*) > 1) x
  UNION ALL SELECT 'O08 id_transaccion repetido en pagos', 'Unicidad', 'Crítica', COUNT(*)
         FROM (SELECT id_transaccion FROM pago GROUP BY id_transaccion HAVING COUNT(*) > 1) x
  UNION ALL SELECT 'O09 Email repetido en empleados', 'Unicidad', 'Crítica', COUNT(*)
         FROM (SELECT email FROM empleado GROUP BY email HAVING COUNT(*) > 1) x
  UNION ALL SELECT 'O10 nombre_cliente repetido', 'Unicidad', 'Advertencia', COUNT(*)
         FROM (SELECT nombre_cliente FROM cliente GROUP BY nombre_cliente HAVING COUNT(*) > 1) x
  UNION ALL SELECT 'O11 Mismo producto repetido en un pedido', 'Unicidad', 'Advertencia', COUNT(*)
         FROM (SELECT ID_pedido, ID_producto FROM detalle_pedido GROUP BY ID_pedido, ID_producto HAVING COUNT(*) > 1) x
  UNION ALL SELECT 'O12 numero_linea repetido dentro de un pedido', 'Unicidad', 'Advertencia', COUNT(*)
         FROM (SELECT ID_pedido, numero_linea FROM detalle_pedido GROUP BY ID_pedido, numero_linea HAVING COUNT(*) > 1) x
  UNION ALL SELECT 'O13 Pedidos con cliente inexistente', 'Integridad referencial', 'Crítica', COUNT(*)
         FROM pedido p LEFT JOIN cliente c ON c.ID_cliente = p.ID_cliente WHERE c.ID_cliente IS NULL
  UNION ALL SELECT 'O14 Detalles con pedido inexistente', 'Integridad referencial', 'Crítica', COUNT(*)
         FROM detalle_pedido d LEFT JOIN pedido p ON p.ID_pedido = d.ID_pedido WHERE p.ID_pedido IS NULL
  UNION ALL SELECT 'O15 Detalles con producto inexistente', 'Integridad referencial', 'Crítica', COUNT(*)
         FROM detalle_pedido d LEFT JOIN producto p ON p.ID_producto = d.ID_producto WHERE p.ID_producto IS NULL
  UNION ALL SELECT 'O16 Pagos con cliente inexistente', 'Integridad referencial', 'Crítica', COUNT(*)
         FROM pago g LEFT JOIN cliente c ON c.ID_cliente = g.ID_cliente WHERE c.ID_cliente IS NULL
  UNION ALL SELECT 'O17 Productos con categoría inexistente', 'Integridad referencial', 'Crítica', COUNT(*)
         FROM producto p LEFT JOIN Categoria_producto c ON c.Id_Categoria = p.Categoria WHERE c.Id_Categoria IS NULL
  UNION ALL SELECT 'O18 Empleados con oficina inexistente', 'Integridad referencial', 'Crítica', COUNT(*)
         FROM empleado e LEFT JOIN oficina o ON o.ID_oficina = e.ID_oficina WHERE o.ID_oficina IS NULL
  UNION ALL SELECT 'O19 Clientes con representante inexistente', 'Integridad referencial', 'Crítica', COUNT(*)
         FROM cliente c LEFT JOIN empleado e ON e.ID_empleado = c.ID_empleado_rep_ventas
         WHERE c.ID_empleado_rep_ventas IS NOT NULL AND e.ID_empleado IS NULL
  UNION ALL SELECT 'O20 Detalles con cantidad menor o igual a cero', 'Validez', 'Crítica', COUNT(*)
         FROM detalle_pedido WHERE cantidad <= 0
  UNION ALL SELECT 'O21 Detalles con precio_unidad negativo', 'Validez', 'Crítica', COUNT(*)
         FROM detalle_pedido WHERE precio_unidad < 0
  UNION ALL SELECT 'O22 Productos con precio_venta menor al de proveedor', 'Validez', 'Advertencia', COUNT(*)
         FROM producto WHERE precio_venta < precio_proveedor
  UNION ALL SELECT 'O23 Productos con stock negativo', 'Validez', 'Crítica', COUNT(*)
         FROM producto WHERE cantidad_en_stock < 0
  UNION ALL SELECT 'O24 Pagos con total menor o igual a cero', 'Validez', 'Crítica', COUNT(*)
         FROM pago WHERE total <= 0
  UNION ALL SELECT 'O25 Emails de empleados sin @', 'Validez', 'Advertencia', COUNT(*)
         FROM empleado WHERE email NOT LIKE '%@%'
  UNION ALL SELECT 'O26 Pedidos con estado fuera de la lista válida', 'Validez', 'Crítica', COUNT(*)
         FROM pedido WHERE estado NOT IN ('Entregado', 'Pendiente', 'Rechazado')
  UNION ALL SELECT 'O27 Pedidos con fecha_entrega anterior a fecha_pedido', 'Consistencia', 'Crítica', COUNT(*)
         FROM pedido WHERE fecha_entrega < fecha_pedido
  UNION ALL SELECT 'O28 Pedidos con fecha_esperada anterior a fecha_pedido', 'Consistencia', 'Advertencia', COUNT(*)
         FROM pedido WHERE fecha_esperada < fecha_pedido
  UNION ALL SELECT 'O29 Pedidos Entregado sin fecha_entrega', 'Consistencia', 'Crítica', COUNT(*)
         FROM pedido WHERE estado = 'Entregado' AND fecha_entrega IS NULL
  UNION ALL SELECT 'O30 Pedidos Pendiente con fecha_entrega', 'Consistencia', 'Advertencia', COUNT(*)
         FROM pedido WHERE estado = 'Pendiente' AND fecha_entrega IS NOT NULL
  UNION ALL SELECT 'O31 Pedidos sin ningún detalle', 'Consistencia', 'Advertencia', COUNT(*)
         FROM pedido p WHERE NOT EXISTS (SELECT 1 FROM detalle_pedido d WHERE d.ID_pedido = p.ID_pedido)
) t
ORDER BY prueba;
