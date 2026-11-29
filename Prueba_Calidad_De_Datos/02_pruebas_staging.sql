SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
USE staging_jardineria;
SELECT prueba, dimension, origen, staging,
       IF(origen = staging, 'OK', 'FALLA') AS resultado
FROM (
  SELECT 'S01 Registros de stg_oficina' AS prueba, 'Completitud' AS dimension,
         CAST((SELECT COUNT(*) FROM jardineria.oficina) AS CHAR) AS origen,
         CAST((SELECT COUNT(*) FROM stg_oficina) AS CHAR) AS staging
  UNION ALL SELECT 'S02 Registros de stg_empleado', 'Completitud',
         CAST((SELECT COUNT(*) FROM jardineria.empleado) AS CHAR),
         CAST((SELECT COUNT(*) FROM stg_empleado) AS CHAR)
  UNION ALL SELECT 'S03 Registros de stg_categoria_producto', 'Completitud',
         CAST((SELECT COUNT(*) FROM jardineria.Categoria_producto) AS CHAR),
         CAST((SELECT COUNT(*) FROM stg_categoria_producto) AS CHAR)
  UNION ALL SELECT 'S04 Registros de stg_cliente', 'Completitud',
         CAST((SELECT COUNT(*) FROM jardineria.cliente) AS CHAR),
         CAST((SELECT COUNT(*) FROM stg_cliente) AS CHAR)
  UNION ALL SELECT 'S05 Registros de stg_pedido', 'Completitud',
         CAST((SELECT COUNT(*) FROM jardineria.pedido) AS CHAR),
         CAST((SELECT COUNT(*) FROM stg_pedido) AS CHAR)
  UNION ALL SELECT 'S06 Registros de stg_producto', 'Completitud',
         CAST((SELECT COUNT(*) FROM jardineria.producto) AS CHAR),
         CAST((SELECT COUNT(*) FROM stg_producto) AS CHAR)
  UNION ALL SELECT 'S07 Registros de stg_detalle_pedido', 'Completitud',
         CAST((SELECT COUNT(*) FROM jardineria.detalle_pedido) AS CHAR),
         CAST((SELECT COUNT(*) FROM stg_detalle_pedido) AS CHAR)
  UNION ALL SELECT 'S08 Registros de stg_pago', 'Completitud',
         CAST((SELECT COUNT(*) FROM jardineria.pago) AS CHAR),
         CAST((SELECT COUNT(*) FROM stg_pago) AS CHAR)
  UNION ALL SELECT 'S09 Suma de cantidad x precio_unidad', 'Suma de control',
         CAST((SELECT SUM(cantidad * precio_unidad) FROM jardineria.detalle_pedido) AS CHAR),
         CAST((SELECT SUM(cantidad * precio_unidad) FROM stg_detalle_pedido) AS CHAR)
  UNION ALL SELECT 'S10 Suma del total de pagos', 'Suma de control',
         CAST((SELECT SUM(total) FROM jardineria.pago) AS CHAR),
         CAST((SELECT SUM(total) FROM stg_pago) AS CHAR)
  UNION ALL SELECT 'S11 Contenido idéntico en stg_oficina', 'Copia fiel',
         CAST((SELECT SUM(CRC32(CONCAT_WS('|', ID_oficina, Descripcion, ciudad, pais, region, codigo_postal, telefono, linea_direccion1, linea_direccion2))) FROM jardineria.oficina) AS CHAR),
         CAST((SELECT SUM(CRC32(CONCAT_WS('|', ID_oficina, Descripcion, ciudad, pais, region, codigo_postal, telefono, linea_direccion1, linea_direccion2))) FROM stg_oficina) AS CHAR)
  UNION ALL SELECT 'S12 Contenido idéntico en stg_empleado', 'Copia fiel',
         CAST((SELECT SUM(CRC32(CONCAT_WS('|', ID_empleado, nombre, apellido1, apellido2, extension, email, ID_oficina, ID_jefe, puesto))) FROM jardineria.empleado) AS CHAR),
         CAST((SELECT SUM(CRC32(CONCAT_WS('|', ID_empleado, nombre, apellido1, apellido2, extension, email, ID_oficina, ID_jefe, puesto))) FROM stg_empleado) AS CHAR)
  UNION ALL SELECT 'S13 Contenido idéntico en stg_categoria_producto', 'Copia fiel',
         CAST((SELECT SUM(CRC32(CONCAT_WS('|', Id_Categoria, Desc_Categoria, descripcion_texto))) FROM jardineria.Categoria_producto) AS CHAR),
         CAST((SELECT SUM(CRC32(CONCAT_WS('|', Id_Categoria, Desc_Categoria, descripcion_texto))) FROM stg_categoria_producto) AS CHAR)
  UNION ALL SELECT 'S14 Contenido idéntico en stg_cliente', 'Copia fiel',
         CAST((SELECT SUM(CRC32(CONCAT_WS('|', ID_cliente, nombre_cliente, nombre_contacto, apellido_contacto, telefono, fax, linea_direccion1, linea_direccion2, ciudad, region, pais, codigo_postal, ID_empleado_rep_ventas, limite_credito))) FROM jardineria.cliente) AS CHAR),
         CAST((SELECT SUM(CRC32(CONCAT_WS('|', ID_cliente, nombre_cliente, nombre_contacto, apellido_contacto, telefono, fax, linea_direccion1, linea_direccion2, ciudad, region, pais, codigo_postal, ID_empleado_rep_ventas, limite_credito))) FROM stg_cliente) AS CHAR)
  UNION ALL SELECT 'S15 Contenido idéntico en stg_pedido', 'Copia fiel',
         CAST((SELECT SUM(CRC32(CONCAT_WS('|', ID_pedido, fecha_pedido, fecha_esperada, fecha_entrega, estado, comentarios, ID_cliente))) FROM jardineria.pedido) AS CHAR),
         CAST((SELECT SUM(CRC32(CONCAT_WS('|', ID_pedido, fecha_pedido, fecha_esperada, fecha_entrega, estado, comentarios, ID_cliente))) FROM stg_pedido) AS CHAR)
  UNION ALL SELECT 'S16 Contenido idéntico en stg_producto', 'Copia fiel',
         CAST((SELECT SUM(CRC32(CONCAT_WS('|', ID_producto, CodigoProducto, nombre, Categoria, dimensiones, proveedor, descripcion, cantidad_en_stock, precio_venta, precio_proveedor))) FROM jardineria.producto) AS CHAR),
         CAST((SELECT SUM(CRC32(CONCAT_WS('|', ID_producto, CodigoProducto, nombre, Categoria, dimensiones, proveedor, descripcion, cantidad_en_stock, precio_venta, precio_proveedor))) FROM stg_producto) AS CHAR)
  UNION ALL SELECT 'S17 Contenido idéntico en stg_detalle_pedido', 'Copia fiel',
         CAST((SELECT SUM(CRC32(CONCAT_WS('|', ID_detalle_pedido, ID_pedido, ID_producto, cantidad, precio_unidad, numero_linea))) FROM jardineria.detalle_pedido) AS CHAR),
         CAST((SELECT SUM(CRC32(CONCAT_WS('|', ID_detalle_pedido, ID_pedido, ID_producto, cantidad, precio_unidad, numero_linea))) FROM stg_detalle_pedido) AS CHAR)
  UNION ALL SELECT 'S18 Contenido idéntico en stg_pago', 'Copia fiel',
         CAST((SELECT SUM(CRC32(CONCAT_WS('|', ID_pago, ID_cliente, forma_pago, id_transaccion, fecha_pago, total))) FROM jardineria.pago) AS CHAR),
         CAST((SELECT SUM(CRC32(CONCAT_WS('|', ID_pago, ID_cliente, forma_pago, id_transaccion, fecha_pago, total))) FROM stg_pago) AS CHAR)
  UNION ALL SELECT 'S19 fecha_carga completa y única en stg_oficina', 'Trazabilidad',
         '1',
         CAST((SELECT IF(COUNT(*) = COUNT(fecha_carga), COUNT(DISTINCT fecha_carga), 0) FROM stg_oficina) AS CHAR)
  UNION ALL SELECT 'S20 fecha_carga completa y única en stg_empleado', 'Trazabilidad',
         '1',
         CAST((SELECT IF(COUNT(*) = COUNT(fecha_carga), COUNT(DISTINCT fecha_carga), 0) FROM stg_empleado) AS CHAR)
  UNION ALL SELECT 'S21 fecha_carga completa y única en stg_categoria_producto', 'Trazabilidad',
         '1',
         CAST((SELECT IF(COUNT(*) = COUNT(fecha_carga), COUNT(DISTINCT fecha_carga), 0) FROM stg_categoria_producto) AS CHAR)
  UNION ALL SELECT 'S22 fecha_carga completa y única en stg_cliente', 'Trazabilidad',
         '1',
         CAST((SELECT IF(COUNT(*) = COUNT(fecha_carga), COUNT(DISTINCT fecha_carga), 0) FROM stg_cliente) AS CHAR)
  UNION ALL SELECT 'S23 fecha_carga completa y única en stg_pedido', 'Trazabilidad',
         '1',
         CAST((SELECT IF(COUNT(*) = COUNT(fecha_carga), COUNT(DISTINCT fecha_carga), 0) FROM stg_pedido) AS CHAR)
  UNION ALL SELECT 'S24 fecha_carga completa y única en stg_producto', 'Trazabilidad',
         '1',
         CAST((SELECT IF(COUNT(*) = COUNT(fecha_carga), COUNT(DISTINCT fecha_carga), 0) FROM stg_producto) AS CHAR)
  UNION ALL SELECT 'S25 fecha_carga completa y única en stg_detalle_pedido', 'Trazabilidad',
         '1',
         CAST((SELECT IF(COUNT(*) = COUNT(fecha_carga), COUNT(DISTINCT fecha_carga), 0) FROM stg_detalle_pedido) AS CHAR)
  UNION ALL SELECT 'S26 fecha_carga completa y única en stg_pago', 'Trazabilidad',
         '1',
         CAST((SELECT IF(COUNT(*) = COUNT(fecha_carga), COUNT(DISTINCT fecha_carga), 0) FROM stg_pago) AS CHAR)
  UNION ALL SELECT 'S27 Llaves foráneas en Staging', 'Copia fiel', '0',
         CAST((SELECT COUNT(*) FROM information_schema.table_constraints
               WHERE table_schema = 'staging_jardineria' AND constraint_type = 'FOREIGN KEY') AS CHAR)
  UNION ALL SELECT 'S28 Tablas de Staging sin prefijo stg_', 'Nomenclatura', '0',
         CAST((SELECT COUNT(*) FROM information_schema.tables
               WHERE table_schema = 'staging_jardineria' AND table_type = 'BASE TABLE' AND table_name NOT LIKE 'stg\_%') AS CHAR)
  UNION ALL SELECT 'S29 Pedidos con cliente inexistente en Staging', 'Integridad referencial', '0',
         CAST((SELECT COUNT(*) FROM stg_pedido p LEFT JOIN stg_cliente c ON c.ID_cliente = p.ID_cliente WHERE c.ID_cliente IS NULL) AS CHAR)
  UNION ALL SELECT 'S30 Detalles con pedido inexistente en Staging', 'Integridad referencial', '0',
         CAST((SELECT COUNT(*) FROM stg_detalle_pedido d LEFT JOIN stg_pedido p ON p.ID_pedido = d.ID_pedido WHERE p.ID_pedido IS NULL) AS CHAR)
  UNION ALL SELECT 'S31 Detalles con producto inexistente en Staging', 'Integridad referencial', '0',
         CAST((SELECT COUNT(*) FROM stg_detalle_pedido d LEFT JOIN stg_producto p ON p.ID_producto = d.ID_producto WHERE p.ID_producto IS NULL) AS CHAR)
  UNION ALL SELECT 'S32 Pagos con cliente inexistente en Staging', 'Integridad referencial', '0',
         CAST((SELECT COUNT(*) FROM stg_pago g LEFT JOIN stg_cliente c ON c.ID_cliente = g.ID_cliente WHERE c.ID_cliente IS NULL) AS CHAR)
  UNION ALL SELECT 'S33 Productos con categoría inexistente en Staging', 'Integridad referencial', '0',
         CAST((SELECT COUNT(*) FROM stg_producto p LEFT JOIN stg_categoria_producto c ON c.Id_Categoria = p.Categoria WHERE c.Id_Categoria IS NULL) AS CHAR)
) t;
