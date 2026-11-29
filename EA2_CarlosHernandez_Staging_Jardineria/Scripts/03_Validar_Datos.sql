-- 1) Comparacion de cantidad de registros: origen vs. staging
SELECT 'oficina' AS tabla,
       (SELECT COUNT(*) FROM jardineria.oficina) AS registros_origen,
       (SELECT COUNT(*) FROM staging_jardineria.oficina) AS registros_staging,
       IF((SELECT COUNT(*) FROM jardineria.oficina) =
          (SELECT COUNT(*) FROM staging_jardineria.oficina), 'CORRECTO', 'REVISAR') AS resultado
UNION ALL
SELECT 'empleado',
       (SELECT COUNT(*) FROM jardineria.empleado),
       (SELECT COUNT(*) FROM staging_jardineria.empleado),
       IF((SELECT COUNT(*) FROM jardineria.empleado) =
          (SELECT COUNT(*) FROM staging_jardineria.empleado), 'CORRECTO', 'REVISAR')
UNION ALL
SELECT 'Categoria_producto',
       (SELECT COUNT(*) FROM jardineria.Categoria_producto),
       (SELECT COUNT(*) FROM staging_jardineria.Categoria_producto),
       IF((SELECT COUNT(*) FROM jardineria.Categoria_producto) =
          (SELECT COUNT(*) FROM staging_jardineria.Categoria_producto), 'CORRECTO', 'REVISAR')
UNION ALL
SELECT 'cliente',
       (SELECT COUNT(*) FROM jardineria.cliente),
       (SELECT COUNT(*) FROM staging_jardineria.cliente),
       IF((SELECT COUNT(*) FROM jardineria.cliente) =
          (SELECT COUNT(*) FROM staging_jardineria.cliente), 'CORRECTO', 'REVISAR')
UNION ALL
SELECT 'pedido',
       (SELECT COUNT(*) FROM jardineria.pedido),
       (SELECT COUNT(*) FROM staging_jardineria.pedido),
       IF((SELECT COUNT(*) FROM jardineria.pedido) =
          (SELECT COUNT(*) FROM staging_jardineria.pedido), 'CORRECTO', 'REVISAR')
UNION ALL
SELECT 'producto',
       (SELECT COUNT(*) FROM jardineria.producto),
       (SELECT COUNT(*) FROM staging_jardineria.producto),
       IF((SELECT COUNT(*) FROM jardineria.producto) =
          (SELECT COUNT(*) FROM staging_jardineria.producto), 'CORRECTO', 'REVISAR')
UNION ALL
SELECT 'detalle_pedido',
       (SELECT COUNT(*) FROM jardineria.detalle_pedido),
       (SELECT COUNT(*) FROM staging_jardineria.detalle_pedido),
       IF((SELECT COUNT(*) FROM jardineria.detalle_pedido) =
          (SELECT COUNT(*) FROM staging_jardineria.detalle_pedido), 'CORRECTO', 'REVISAR')
UNION ALL
SELECT 'pago',
       (SELECT COUNT(*) FROM jardineria.pago),
       (SELECT COUNT(*) FROM staging_jardineria.pago),
       IF((SELECT COUNT(*) FROM jardineria.pago) =
          (SELECT COUNT(*) FROM staging_jardineria.pago), 'CORRECTO', 'REVISAR');



-- 2) Conservacion de las inconsistencias del origen
USE staging_jardineria;

-- Pedidos asociados a clientes inexistentes
SELECT COUNT(*) AS pedidos_sin_cliente
FROM pedido p
LEFT JOIN cliente c ON p.ID_cliente = c.ID_cliente
WHERE c.ID_cliente IS NULL;

-- Detalles asociados a pedidos inexistentes
SELECT COUNT(*) AS detalles_sin_pedido
FROM detalle_pedido d
LEFT JOIN pedido p ON d.ID_pedido = p.ID_pedido
WHERE p.ID_pedido IS NULL;

-- Pagos asociados a clientes inexistentes
SELECT COUNT(*) AS pagos_sin_cliente
FROM pago pa
LEFT JOIN cliente c ON pa.ID_cliente = c.ID_cliente
WHERE c.ID_cliente IS NULL;

-- Producto cuya categoria esta guardada como identificador
SELECT ID_producto, Categoria
FROM producto
WHERE Categoria = '2';



-- 3. Productos por categoria 
SELECT cp.Id_Categoria, cp.Desc_Categoria, COUNT(p.ID_producto) AS productos
FROM jardineria.Categoria_producto cp
LEFT JOIN jardineria.producto p ON p.Categoria = cp.Desc_Categoria
GROUP BY cp.Id_Categoria, cp.Desc_Categoria
ORDER BY cp.Id_Categoria;
