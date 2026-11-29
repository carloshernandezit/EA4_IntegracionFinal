SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
USE staging_jardineria;

SELECT prueba, en_staging, en_vistas_limpias, esperado_en_vistas,
       IF(en_vistas_limpias = esperado_en_vistas, 'OK', 'FALLA') AS resultado
FROM (
  SELECT 'L01 Producto: nombre con espacios al inicio o al final' AS prueba,
         (SELECT COUNT(*) FROM stg_producto WHERE CHAR_LENGTH(nombre) <> CHAR_LENGTH(TRIM(nombre))) AS en_staging,
         (SELECT COUNT(*) FROM vw_producto_limpio WHERE CHAR_LENGTH(nombre) <> CHAR_LENGTH(TRIM(nombre))) AS en_vistas_limpias,
         0 AS esperado_en_vistas
  UNION ALL SELECT 'L02 Producto: nombre con espacios dobles',
         (SELECT COUNT(*) FROM stg_producto WHERE nombre LIKE '%  %'),
         (SELECT COUNT(*) FROM vw_producto_limpio WHERE nombre LIKE '%  %'), 0
  UNION ALL SELECT 'L03 Producto: descripción con espacios dobles',
         (SELECT COUNT(*) FROM stg_producto WHERE descripcion LIKE '%  %'),
         (SELECT COUNT(*) FROM vw_producto_limpio WHERE descripcion LIKE '%  %'), 0
  UNION ALL SELECT 'L04 Oficina: linea_direccion2 vacia',
         (SELECT COUNT(*) FROM stg_oficina WHERE CHAR_LENGTH(linea_direccion2) = 0),
         (SELECT COUNT(*) FROM vw_oficina_limpia WHERE CHAR_LENGTH(linea_direccion2) = 0), 0
  UNION ALL SELECT 'L05 Empleado: apellido2 vacío',
         (SELECT COUNT(*) FROM stg_empleado WHERE CHAR_LENGTH(apellido2) = 0),
         (SELECT COUNT(*) FROM vw_empleado_limpio WHERE CHAR_LENGTH(apellido2) = 0), 0
  UNION ALL SELECT 'L06 Producto: dimensiones vacías',
         (SELECT COUNT(*) FROM stg_producto WHERE CHAR_LENGTH(dimensiones) = 0),
         (SELECT COUNT(*) FROM vw_producto_limpio WHERE CHAR_LENGTH(dimensiones) = 0), 0
  UNION ALL SELECT 'L07 Producto: descripción vacía',
         (SELECT COUNT(*) FROM stg_producto WHERE CHAR_LENGTH(descripcion) = 0),
         (SELECT COUNT(*) FROM vw_producto_limpio WHERE CHAR_LENGTH(descripcion) = 0), 0
  UNION ALL SELECT 'L08 Cliente: texto con tildes dañadas',
         (SELECT COUNT(*) FROM stg_cliente
          WHERE CONCAT_WS('|', nombre_cliente, nombre_contacto, apellido_contacto, linea_direccion1, ciudad) COLLATE utf8mb4_bin LIKE '%Ã%'
             OR CONCAT_WS('|', nombre_cliente, nombre_contacto, apellido_contacto, linea_direccion1, ciudad) COLLATE utf8mb4_bin LIKE '%Â%'),
         (SELECT COUNT(*) FROM vw_cliente_limpio
          WHERE CONCAT_WS('|', nombre_cliente, nombre_contacto, apellido_contacto, linea_direccion1, ciudad) COLLATE utf8mb4_bin LIKE '%Ã%'
             OR CONCAT_WS('|', nombre_cliente, nombre_contacto, apellido_contacto, linea_direccion1, ciudad) COLLATE utf8mb4_bin LIKE '%Â%'), 0
  UNION ALL SELECT 'L09 Producto: texto con tildes dañadas',
         (SELECT COUNT(*) FROM stg_producto
          WHERE CONCAT_WS('|', nombre, descripcion) COLLATE utf8mb4_bin LIKE '%Ã%'
             OR CONCAT_WS('|', nombre, descripcion) COLLATE utf8mb4_bin LIKE '%Â%'),
         (SELECT COUNT(*) FROM vw_producto_limpio
          WHERE CONCAT_WS('|', nombre, descripcion) COLLATE utf8mb4_bin LIKE '%Ã%'
             OR CONCAT_WS('|', nombre, descripcion) COLLATE utf8mb4_bin LIKE '%Â%'), 0
  UNION ALL SELECT 'L10 Producto: dimensiones vacías convertidas en NULL',
         (SELECT COUNT(*) FROM stg_producto WHERE CHAR_LENGTH(dimensiones) = 0),
         (SELECT COUNT(*) FROM vw_producto_limpio WHERE dimensiones IS NULL),
         (SELECT COUNT(*) FROM stg_producto WHERE CHAR_LENGTH(dimensiones) = 0)
  UNION ALL SELECT 'L11 Producto: descripciones vacías convertidas en NULL',
         (SELECT COUNT(*) FROM stg_producto WHERE CHAR_LENGTH(descripcion) = 0),
         (SELECT COUNT(*) FROM vw_producto_limpio WHERE descripcion IS NULL),
         (SELECT COUNT(*) FROM stg_producto WHERE CHAR_LENGTH(descripcion) = 0)
  UNION ALL SELECT 'L12 Empleado: apellido2 vacios convertidos en NULL',
         (SELECT COUNT(*) FROM stg_empleado WHERE CHAR_LENGTH(apellido2) = 0),
         (SELECT COUNT(*) FROM vw_empleado_limpio WHERE apellido2 IS NULL),
         (SELECT COUNT(*) FROM stg_empleado WHERE CHAR_LENGTH(apellido2) = 0)
  UNION ALL SELECT 'L13 Oficina: direcciones vacías convertidas en NULL',
         (SELECT COUNT(*) FROM stg_oficina WHERE CHAR_LENGTH(linea_direccion2) = 0),
         (SELECT COUNT(*) FROM vw_oficina_limpia WHERE linea_direccion2 IS NULL),
         (SELECT COUNT(*) FROM stg_oficina WHERE CHAR_LENGTH(linea_direccion2) = 0)
  UNION ALL SELECT 'L14 vw_producto_limpio conserva todas las filas',
         (SELECT COUNT(*) FROM stg_producto), (SELECT COUNT(*) FROM vw_producto_limpio),
         (SELECT COUNT(*) FROM stg_producto)
  UNION ALL SELECT 'L15 vw_cliente_limpio conserva todas las filas',
         (SELECT COUNT(*) FROM stg_cliente), (SELECT COUNT(*) FROM vw_cliente_limpio),
         (SELECT COUNT(*) FROM stg_cliente)
  UNION ALL SELECT 'L16 vw_empleado_limpio conserva todas las filas',
         (SELECT COUNT(*) FROM stg_empleado), (SELECT COUNT(*) FROM vw_empleado_limpio),
         (SELECT COUNT(*) FROM stg_empleado)
  UNION ALL SELECT 'L17 vw_oficina_limpia conserva todas las filas',
         (SELECT COUNT(*) FROM stg_oficina), (SELECT COUNT(*) FROM vw_oficina_limpia),
         (SELECT COUNT(*) FROM stg_oficina)
  UNION ALL SELECT 'L18 Producto: filas con precio o stock cambiado por la limpieza', 0,
         (SELECT COUNT(*) FROM stg_producto p JOIN vw_producto_limpio v ON v.ID_producto = p.ID_producto
          WHERE p.precio_venta <> v.precio_venta OR p.precio_proveedor <> v.precio_proveedor
             OR p.cantidad_en_stock <> v.cantidad_en_stock), 0
) t;
