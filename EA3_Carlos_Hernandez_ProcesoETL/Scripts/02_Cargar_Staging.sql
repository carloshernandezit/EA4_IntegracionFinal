SET @carga = NOW();

TRUNCATE TABLE staging_jardineria.stg_detalle_pedido;
TRUNCATE TABLE staging_jardineria.stg_pago;
TRUNCATE TABLE staging_jardineria.stg_pedido;
TRUNCATE TABLE staging_jardineria.stg_producto;
TRUNCATE TABLE staging_jardineria.stg_cliente;
TRUNCATE TABLE staging_jardineria.stg_empleado;
TRUNCATE TABLE staging_jardineria.stg_categoria_producto;
TRUNCATE TABLE staging_jardineria.stg_oficina;

INSERT INTO staging_jardineria.stg_oficina
  (ID_oficina, Descripcion, ciudad, pais, region, codigo_postal, telefono, linea_direccion1, linea_direccion2, fecha_carga)
SELECT ID_oficina, Descripcion, ciudad, pais, region, codigo_postal, telefono, linea_direccion1, linea_direccion2, @carga
FROM jardineria.oficina;

INSERT INTO staging_jardineria.stg_empleado
  (ID_empleado, nombre, apellido1, apellido2, extension, email, ID_oficina, ID_jefe, puesto, fecha_carga)
SELECT ID_empleado, nombre, apellido1, apellido2, extension, email, ID_oficina, ID_jefe, puesto, @carga
FROM jardineria.empleado;

INSERT INTO staging_jardineria.stg_categoria_producto
  (Id_Categoria, Desc_Categoria, descripcion_texto, descripcion_html, imagen, fecha_carga)
SELECT Id_Categoria, Desc_Categoria, descripcion_texto, descripcion_html, imagen, @carga
FROM jardineria.Categoria_producto;

INSERT INTO staging_jardineria.stg_cliente
  (ID_cliente, nombre_cliente, nombre_contacto, apellido_contacto, telefono, fax, linea_direccion1,
   linea_direccion2, ciudad, region, pais, codigo_postal, ID_empleado_rep_ventas, limite_credito, fecha_carga)
SELECT ID_cliente, nombre_cliente, nombre_contacto, apellido_contacto, telefono, fax, linea_direccion1,
       linea_direccion2, ciudad, region, pais, codigo_postal, ID_empleado_rep_ventas, limite_credito, @carga
FROM jardineria.cliente;

INSERT INTO staging_jardineria.stg_pedido
  (ID_pedido, fecha_pedido, fecha_esperada, fecha_entrega, estado, comentarios, ID_cliente, fecha_carga)
SELECT ID_pedido, fecha_pedido, fecha_esperada, fecha_entrega, estado, comentarios, ID_cliente, @carga
FROM jardineria.pedido;

INSERT INTO staging_jardineria.stg_producto
  (ID_producto, CodigoProducto, nombre, Categoria, dimensiones, proveedor, descripcion,
   cantidad_en_stock, precio_venta, precio_proveedor, fecha_carga)
SELECT ID_producto, CodigoProducto, nombre, Categoria, dimensiones, proveedor, descripcion,
       cantidad_en_stock, precio_venta, precio_proveedor, @carga
FROM jardineria.producto;

INSERT INTO staging_jardineria.stg_detalle_pedido
  (ID_detalle_pedido, ID_pedido, ID_producto, cantidad, precio_unidad, numero_linea, fecha_carga)
SELECT ID_detalle_pedido, ID_pedido, ID_producto, cantidad, precio_unidad, numero_linea, @carga
FROM jardineria.detalle_pedido;

INSERT INTO staging_jardineria.stg_pago
  (ID_pago, ID_cliente, forma_pago, id_transaccion, fecha_pago, total, fecha_carga)
SELECT ID_pago, ID_cliente, forma_pago, id_transaccion, fecha_pago, total, @carga
FROM jardineria.pago;
