SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
USE datamart_jardineria;

INSERT INTO dim_categoria (Id_Categoria, Desc_Categoria)
SELECT Id_Categoria, Desc_Categoria FROM staging_jardineria.stg_categoria_producto;

INSERT INTO dim_producto (ID_producto, CodigoProducto, nombre)
SELECT ID_producto, CodigoProducto, nombre FROM staging_jardineria.vw_producto_limpio;

INSERT INTO dim_tiempo (anio)
SELECT DISTINCT YEAR(fecha_pedido) FROM staging_jardineria.stg_pedido ORDER BY 1;

INSERT INTO fact_ventas
  (ID_detalle_pedido, ID_pedido, ID_producto, Id_Categoria, anio, cantidad, precio_unidad, total_venta)
SELECT d.ID_detalle_pedido, d.ID_pedido, d.ID_producto, p.Categoria, YEAR(pe.fecha_pedido),
       d.cantidad, d.precio_unidad, d.cantidad * d.precio_unidad
FROM staging_jardineria.stg_detalle_pedido d
JOIN staging_jardineria.stg_pedido   pe ON pe.ID_pedido   = d.ID_pedido
JOIN staging_jardineria.stg_producto p  ON p.ID_producto  = d.ID_producto;

SELECT 'dim_categoria' AS tabla, COUNT(*) AS filas FROM dim_categoria
UNION ALL SELECT 'dim_producto', COUNT(*) FROM dim_producto
UNION ALL SELECT 'dim_tiempo',   COUNT(*) FROM dim_tiempo
UNION ALL SELECT 'fact_ventas',  COUNT(*) FROM fact_ventas;

SELECT SUM(total_venta) AS suma_control_fact,
       (SELECT SUM(cantidad * precio_unidad) FROM staging_jardineria.stg_detalle_pedido) AS suma_control_staging
FROM fact_ventas;
