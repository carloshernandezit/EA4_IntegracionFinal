SELECT 'oficina' tabla, (SELECT COUNT(*) FROM jardineria.oficina) origen, (SELECT COUNT(*) FROM staging_jardineria.stg_oficina) staging
UNION ALL SELECT 'empleado', (SELECT COUNT(*) FROM jardineria.empleado), (SELECT COUNT(*) FROM staging_jardineria.stg_empleado)
UNION ALL SELECT 'categoria_producto', (SELECT COUNT(*) FROM jardineria.Categoria_producto), (SELECT COUNT(*) FROM staging_jardineria.stg_categoria_producto)
UNION ALL SELECT 'cliente', (SELECT COUNT(*) FROM jardineria.cliente), (SELECT COUNT(*) FROM staging_jardineria.stg_cliente)
UNION ALL SELECT 'pedido', (SELECT COUNT(*) FROM jardineria.pedido), (SELECT COUNT(*) FROM staging_jardineria.stg_pedido)
UNION ALL SELECT 'producto', (SELECT COUNT(*) FROM jardineria.producto), (SELECT COUNT(*) FROM staging_jardineria.stg_producto)
UNION ALL SELECT 'detalle_pedido', (SELECT COUNT(*) FROM jardineria.detalle_pedido), (SELECT COUNT(*) FROM staging_jardineria.stg_detalle_pedido)
UNION ALL SELECT 'pago', (SELECT COUNT(*) FROM jardineria.pago), (SELECT COUNT(*) FROM staging_jardineria.stg_pago);

SELECT 'detalle_pedido: cantidad x precio' control,
       (SELECT SUM(cantidad * precio_unidad) FROM jardineria.detalle_pedido) origen,
       (SELECT SUM(cantidad * precio_unidad) FROM staging_jardineria.stg_detalle_pedido) staging
UNION ALL
SELECT 'pago: total',
       (SELECT SUM(total) FROM jardineria.pago),
       (SELECT SUM(total) FROM staging_jardineria.stg_pago);

SELECT COUNT(*) filas, COUNT(fecha_carga) con_fecha, MIN(fecha_carga) primera_carga
FROM staging_jardineria.stg_detalle_pedido;
