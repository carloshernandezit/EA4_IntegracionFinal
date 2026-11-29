SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
USE datamart_jardineria;

SELECT prueba, dimension, esperado, encontrado,
       IF(esperado = encontrado, 'OK', 'FALLA') AS resultado
FROM (
  SELECT 'D01 Registros de dim_categoria' AS prueba, 'Completitud' AS dimension,
         CAST((SELECT COUNT(*) FROM staging_jardineria.stg_categoria_producto) AS CHAR) AS esperado,
         CAST((SELECT COUNT(*) FROM dim_categoria) AS CHAR) AS encontrado
  UNION ALL SELECT 'D02 Registros de dim_producto', 'Completitud',
         CAST((SELECT COUNT(*) FROM staging_jardineria.stg_producto) AS CHAR),
         CAST((SELECT COUNT(*) FROM dim_producto) AS CHAR)
  UNION ALL SELECT 'D03 Registros de dim_tiempo', 'Completitud',
         CAST((SELECT COUNT(DISTINCT YEAR(fecha_pedido)) FROM staging_jardineria.stg_pedido) AS CHAR),
         CAST((SELECT COUNT(*) FROM dim_tiempo) AS CHAR)
  UNION ALL SELECT 'D04 Registros de fact_ventas', 'Completitud',
         CAST((SELECT COUNT(*) FROM staging_jardineria.stg_detalle_pedido) AS CHAR),
         CAST((SELECT COUNT(*) FROM fact_ventas) AS CHAR)
  UNION ALL SELECT 'D05 Suma de unidades vendidas', 'Suma de control',
         CAST((SELECT SUM(cantidad) FROM staging_jardineria.stg_detalle_pedido) AS CHAR),
         CAST((SELECT SUM(cantidad) FROM fact_ventas) AS CHAR)
  UNION ALL SELECT 'D06 Suma de total_venta', 'Suma de control',
         CAST((SELECT SUM(cantidad * precio_unidad) FROM staging_jardineria.stg_detalle_pedido) AS CHAR),
         CAST((SELECT SUM(total_venta) FROM fact_ventas) AS CHAR)
  UNION ALL SELECT 'D07 Hechos con total_venta distinto de cantidad x precio_unidad', 'Consistencia', '0',
         CAST((SELECT COUNT(*) FROM fact_ventas WHERE total_venta <> cantidad * precio_unidad) AS CHAR)
  UNION ALL SELECT 'D08 Hechos con categoría distinta a la de su producto', 'Consistencia', '0',
         CAST((SELECT COUNT(*) FROM fact_ventas f
               JOIN staging_jardineria.stg_producto p ON p.ID_producto = f.ID_producto
               WHERE p.Categoria <> f.Id_Categoria) AS CHAR)
  UNION ALL SELECT 'D09 Hechos con año distinto al del pedido', 'Consistencia', '0',
         CAST((SELECT COUNT(*) FROM fact_ventas f
               JOIN staging_jardineria.stg_pedido pe ON pe.ID_pedido = f.ID_pedido
               WHERE YEAR(pe.fecha_pedido) <> f.anio) AS CHAR)
  UNION ALL SELECT 'D10 Hechos sin producto en dim_producto', 'Integridad referencial', '0',
         CAST((SELECT COUNT(*) FROM fact_ventas f LEFT JOIN dim_producto d ON d.ID_producto = f.ID_producto
               WHERE d.ID_producto IS NULL) AS CHAR)
  UNION ALL SELECT 'D11 Hechos sin categoría en dim_categoria', 'Integridad referencial', '0',
         CAST((SELECT COUNT(*) FROM fact_ventas f LEFT JOIN dim_categoria d ON d.Id_Categoria = f.Id_Categoria
               WHERE d.Id_Categoria IS NULL) AS CHAR)
  UNION ALL SELECT 'D12 Hechos sin año en dim_tiempo', 'Integridad referencial', '0',
         CAST((SELECT COUNT(*) FROM fact_ventas f LEFT JOIN dim_tiempo d ON d.anio = f.anio
               WHERE d.anio IS NULL) AS CHAR)
  UNION ALL SELECT 'D13 Hechos con cantidad menor o igual a cero', 'Validez', '0',
         CAST((SELECT COUNT(*) FROM fact_ventas WHERE cantidad <= 0) AS CHAR)
  UNION ALL SELECT 'D14 Hechos con precio_unidad negativo', 'Validez', '0',
         CAST((SELECT COUNT(*) FROM fact_ventas WHERE precio_unidad < 0) AS CHAR)
  UNION ALL SELECT 'D15 CodigoProducto repetido en dim_producto', 'Unicidad', '0',
         CAST((SELECT COUNT(*) FROM (SELECT CodigoProducto FROM dim_producto GROUP BY CodigoProducto HAVING COUNT(*) > 1) x) AS CHAR)
  UNION ALL SELECT 'D16 Productos sin nombre en dim_producto', 'Completitud', '0',
         CAST((SELECT COUNT(*) FROM dim_producto WHERE nombre IS NULL OR CHAR_LENGTH(TRIM(nombre)) = 0) AS CHAR)
  UNION ALL SELECT 'D17 Nombres de producto con espacios sobrantes', 'Formato', '0',
         CAST((SELECT COUNT(*) FROM dim_producto WHERE CHAR_LENGTH(nombre) <> CHAR_LENGTH(TRIM(nombre)) OR nombre LIKE '%  %') AS CHAR)
  UNION ALL SELECT 'D18 Nombres de producto con tildes dañadas', 'Formato', '0',
         CAST((SELECT COUNT(*) FROM dim_producto
               WHERE nombre COLLATE utf8mb4_bin LIKE '%Ã%' OR nombre COLLATE utf8mb4_bin LIKE '%Â%') AS CHAR)
  UNION ALL SELECT 'D19 Filas sin fecha_carga en el data mart', 'Trazabilidad', '0',
         CAST((SELECT (SELECT COUNT(*) FROM dim_categoria WHERE fecha_carga IS NULL)
                    + (SELECT COUNT(*) FROM dim_producto WHERE fecha_carga IS NULL)
                    + (SELECT COUNT(*) FROM dim_tiempo WHERE fecha_carga IS NULL)
                    + (SELECT COUNT(*) FROM fact_ventas WHERE fecha_carga IS NULL)) AS CHAR)
  UNION ALL SELECT 'D20 Producto más vendido por unidades', 'Regresión analítica', 'AR-009',
         (SELECT p.CodigoProducto FROM fact_ventas f JOIN dim_producto p ON p.ID_producto = f.ID_producto
          GROUP BY p.ID_producto, p.CodigoProducto ORDER BY SUM(f.cantidad) DESC LIMIT 1)
  UNION ALL SELECT 'D21 Categoría con más unidades vendidas', 'Regresión analítica', 'Ornamentales',
         (SELECT c.Desc_Categoria FROM fact_ventas f JOIN dim_categoria c ON c.Id_Categoria = f.Id_Categoria
          GROUP BY c.Id_Categoria, c.Desc_Categoria ORDER BY SUM(f.cantidad) DESC LIMIT 1)
  UNION ALL SELECT 'D22 Año con más ventas en dinero', 'Regresión analítica', '2008',
         CAST((SELECT anio FROM fact_ventas GROUP BY anio ORDER BY SUM(total_venta) DESC LIMIT 1) AS CHAR)
) t;
