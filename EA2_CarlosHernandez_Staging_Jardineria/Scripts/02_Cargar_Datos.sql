TRUNCATE TABLE staging_jardineria.detalle_pedido;
TRUNCATE TABLE staging_jardineria.pago;
TRUNCATE TABLE staging_jardineria.pedido;
TRUNCATE TABLE staging_jardineria.producto;
TRUNCATE TABLE staging_jardineria.cliente;
TRUNCATE TABLE staging_jardineria.empleado;
TRUNCATE TABLE staging_jardineria.Categoria_producto;
TRUNCATE TABLE staging_jardineria.oficina;

INSERT INTO staging_jardineria.oficina            SELECT * FROM jardineria.oficina;
INSERT INTO staging_jardineria.empleado           SELECT * FROM jardineria.empleado;
INSERT INTO staging_jardineria.Categoria_producto SELECT * FROM jardineria.Categoria_producto;
INSERT INTO staging_jardineria.cliente            SELECT * FROM jardineria.cliente;
INSERT INTO staging_jardineria.pedido             SELECT * FROM jardineria.pedido;
INSERT INTO staging_jardineria.producto           SELECT * FROM jardineria.producto;
INSERT INTO staging_jardineria.detalle_pedido     SELECT * FROM jardineria.detalle_pedido;
INSERT INTO staging_jardineria.pago               SELECT * FROM jardineria.pago;
