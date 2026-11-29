SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
USE datamart_jardineria;

SELECT p.CodigoProducto, p.nombre,
       SUM(f.cantidad) AS unidades_vendidas, SUM(f.total_venta) AS ventas_dinero
FROM fact_ventas f
JOIN dim_producto p ON p.ID_producto = f.ID_producto
GROUP BY p.ID_producto, p.CodigoProducto, p.nombre
ORDER BY unidades_vendidas DESC
LIMIT 5;

SELECT p.CodigoProducto, p.nombre,
       SUM(f.total_venta) AS ventas_dinero, SUM(f.cantidad) AS unidades_vendidas
FROM fact_ventas f
JOIN dim_producto p ON p.ID_producto = f.ID_producto
GROUP BY p.ID_producto, p.CodigoProducto, p.nombre
ORDER BY ventas_dinero DESC
LIMIT 5;

SELECT c.Desc_Categoria,
       COUNT(DISTINCT f.ID_producto) AS productos_vendidos,
       SUM(f.cantidad) AS unidades_vendidas, SUM(f.total_venta) AS ventas_dinero
FROM fact_ventas f
JOIN dim_categoria c ON c.Id_Categoria = f.Id_Categoria
GROUP BY c.Id_Categoria, c.Desc_Categoria
ORDER BY unidades_vendidas DESC;

SELECT t.anio, SUM(f.cantidad) AS unidades_vendidas, SUM(f.total_venta) AS ventas_dinero
FROM fact_ventas f
JOIN dim_tiempo t ON t.anio = f.anio
GROUP BY t.anio
ORDER BY ventas_dinero DESC;
