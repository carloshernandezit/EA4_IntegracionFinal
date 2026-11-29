SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
USE staging_jardineria;

SELECT 'producto: nombre con espacios al inicio o al final' AS revision, COUNT(*) AS filas
FROM stg_producto WHERE CHAR_LENGTH(nombre) <> CHAR_LENGTH(TRIM(nombre))
UNION ALL SELECT 'producto: nombre con dobles espacios', COUNT(*)
FROM stg_producto WHERE nombre LIKE '%  %'
UNION ALL SELECT 'oficina: linea_direccion2 vacía', COUNT(*)
FROM stg_oficina WHERE CHAR_LENGTH(linea_direccion2) = 0
UNION ALL SELECT 'empleado: apellido2 vacío', COUNT(*)
FROM stg_empleado WHERE CHAR_LENGTH(apellido2) = 0
UNION ALL SELECT 'producto: dimensiones vacías', COUNT(*)
FROM stg_producto WHERE CHAR_LENGTH(dimensiones) = 0
UNION ALL SELECT 'producto: descripción vacía', COUNT(*)
FROM stg_producto WHERE CHAR_LENGTH(descripcion) = 0
UNION ALL SELECT 'cliente: texto con tildes dañadas', COUNT(*)
FROM stg_cliente
WHERE CONCAT_WS('|', nombre_cliente, nombre_contacto, apellido_contacto, linea_direccion1, ciudad) COLLATE utf8mb4_bin LIKE '%Ã%'
   OR CONCAT_WS('|', nombre_cliente, nombre_contacto, apellido_contacto, linea_direccion1, ciudad) COLLATE utf8mb4_bin LIKE '%Â%'
UNION ALL SELECT 'producto: texto con tildes dañadas', COUNT(*)
FROM stg_producto
WHERE CONCAT_WS('|', nombre, descripcion) COLLATE utf8mb4_bin LIKE '%Ã%'
   OR CONCAT_WS('|', nombre, descripcion) COLLATE utf8mb4_bin LIKE '%Â%'
UNION ALL SELECT 'pedido: Entregado sin fecha_entrega', COUNT(*)
FROM stg_pedido WHERE estado = 'Entregado' AND fecha_entrega IS NULL
UNION ALL SELECT 'categoría sin productos', COUNT(*)
FROM stg_categoria_producto c
WHERE NOT EXISTS (SELECT 1 FROM stg_producto p WHERE p.Categoria = c.Id_Categoria);

DROP FUNCTION IF EXISTS fn_limpiar_texto;
DELIMITER $$
CREATE FUNCTION fn_limpiar_texto(txt TEXT) RETURNS TEXT
DETERMINISTIC NO SQL
BEGIN
  DECLARE r TEXT;
  IF txt IS NULL THEN
    RETURN NULL;
  END IF;
  SET r = txt;
  SET r = REPLACE(r COLLATE utf8mb4_bin, 'Ã§', 'ç');
  SET r = REPLACE(r COLLATE utf8mb4_bin, 'Ã¨', 'è');
  SET r = REPLACE(r COLLATE utf8mb4_bin, 'Âª', 'ª');
  SET r = REPLACE(r COLLATE utf8mb4_bin, 'Ã“', 'Ó');
  SET r = REPLACE(r COLLATE utf8mb4_bin, 'Ã ', 'á');
  SET r = REPLACE(r COLLATE utf8mb4_bin, 'Â‘', '‘');
  SET r = REPLACE(r COLLATE utf8mb4_bin, 'Â’', '’');
  SET r = REGEXP_REPLACE(TRIM(r), ' {2,}', ' ');
  RETURN NULLIF(r, '');
END$$
DELIMITER ;

CREATE OR REPLACE VIEW vw_producto_limpio AS
SELECT ID_producto, CodigoProducto,
       fn_limpiar_texto(nombre)      AS nombre,
       Categoria,
       fn_limpiar_texto(dimensiones) AS dimensiones,
       fn_limpiar_texto(proveedor)   AS proveedor,
       fn_limpiar_texto(descripcion) AS descripcion,
       cantidad_en_stock, precio_venta, precio_proveedor
FROM stg_producto;

CREATE OR REPLACE VIEW vw_cliente_limpio AS
SELECT ID_cliente,
       fn_limpiar_texto(nombre_cliente)    AS nombre_cliente,
       fn_limpiar_texto(nombre_contacto)   AS nombre_contacto,
       fn_limpiar_texto(apellido_contacto) AS apellido_contacto,
       telefono, fax,
       fn_limpiar_texto(linea_direccion1)  AS linea_direccion1,
       fn_limpiar_texto(linea_direccion2)  AS linea_direccion2,
       fn_limpiar_texto(ciudad) AS ciudad, fn_limpiar_texto(region) AS region,
       fn_limpiar_texto(pais)   AS pais,   codigo_postal,
       ID_empleado_rep_ventas, limite_credito
FROM stg_cliente;

CREATE OR REPLACE VIEW vw_empleado_limpio AS
SELECT ID_empleado, fn_limpiar_texto(nombre) AS nombre, fn_limpiar_texto(apellido1) AS apellido1,
       fn_limpiar_texto(apellido2) AS apellido2, extension, email, ID_oficina, ID_jefe,
       fn_limpiar_texto(puesto) AS puesto
FROM stg_empleado;

CREATE OR REPLACE VIEW vw_oficina_limpia AS
SELECT ID_oficina, Descripcion, ciudad, pais, region, codigo_postal, telefono,
       fn_limpiar_texto(linea_direccion1) AS linea_direccion1,
       fn_limpiar_texto(linea_direccion2) AS linea_direccion2
FROM stg_oficina;

SELECT 'producto: nombres con espacios sobrantes' AS revision, COUNT(*) AS filas
FROM vw_producto_limpio
WHERE CHAR_LENGTH(nombre) <> CHAR_LENGTH(TRIM(nombre)) OR nombre LIKE '%  %'
UNION ALL SELECT 'producto: dimensiones o descripción vacías', COUNT(*)
FROM vw_producto_limpio WHERE CHAR_LENGTH(dimensiones) = 0 OR CHAR_LENGTH(descripcion) = 0
UNION ALL SELECT 'producto: dimensiones en NULL', COUNT(*) FROM vw_producto_limpio WHERE dimensiones IS NULL
UNION ALL SELECT 'producto: descripción en NULL', COUNT(*) FROM vw_producto_limpio WHERE descripcion IS NULL
UNION ALL SELECT 'empleado: apellido2 en NULL', COUNT(*) FROM vw_empleado_limpio WHERE apellido2 IS NULL
UNION ALL SELECT 'oficina: linea_direccion2 en NULL', COUNT(*) FROM vw_oficina_limpia WHERE linea_direccion2 IS NULL
UNION ALL SELECT 'cliente: tildes dañadas', COUNT(*) FROM vw_cliente_limpio
WHERE CONCAT_WS('|', nombre_cliente, nombre_contacto, apellido_contacto, linea_direccion1, ciudad) COLLATE utf8mb4_bin LIKE '%Ã%'
   OR CONCAT_WS('|', nombre_cliente, nombre_contacto, apellido_contacto, linea_direccion1, ciudad) COLLATE utf8mb4_bin LIKE '%Â%'
UNION ALL SELECT 'producto: tildes dañadas', COUNT(*) FROM vw_producto_limpio
WHERE CONCAT_WS('|', nombre, descripcion) COLLATE utf8mb4_bin LIKE '%Ã%'
   OR CONCAT_WS('|', nombre, descripcion) COLLATE utf8mb4_bin LIKE '%Â%';

SELECT p.CodigoProducto, p.nombre AS antes, v.nombre AS despues
FROM stg_producto p JOIN vw_producto_limpio v ON v.ID_producto = p.ID_producto
WHERE p.CodigoProducto IN ('FR-17', 'OR-144')
   OR CHAR_LENGTH(p.nombre) <> CHAR_LENGTH(v.nombre)
ORDER BY p.CodigoProducto
LIMIT 8;

SELECT p.CodigoProducto, p.nombre AS antes, v.nombre AS despues
FROM stg_producto p JOIN vw_producto_limpio v ON v.ID_producto = p.ID_producto
WHERE p.CodigoProducto = 'OR-144';

SELECT c.ID_cliente, c.nombre_contacto AS antes, v.nombre_contacto AS despues
FROM stg_cliente c JOIN vw_cliente_limpio v ON v.ID_cliente = c.ID_cliente
WHERE c.nombre_contacto COLLATE utf8mb4_bin LIKE '%Ã%';
