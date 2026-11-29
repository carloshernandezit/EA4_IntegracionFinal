DROP DATABASE IF EXISTS staging_jardineria;
CREATE DATABASE staging_jardineria
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

CREATE TABLE staging_jardineria.stg_oficina            LIKE jardineria.oficina;
CREATE TABLE staging_jardineria.stg_empleado           LIKE jardineria.empleado;
CREATE TABLE staging_jardineria.stg_categoria_producto LIKE jardineria.Categoria_producto;
CREATE TABLE staging_jardineria.stg_cliente            LIKE jardineria.cliente;
CREATE TABLE staging_jardineria.stg_pedido             LIKE jardineria.pedido;
CREATE TABLE staging_jardineria.stg_producto           LIKE jardineria.producto;
CREATE TABLE staging_jardineria.stg_detalle_pedido     LIKE jardineria.detalle_pedido;
CREATE TABLE staging_jardineria.stg_pago               LIKE jardineria.pago;

ALTER TABLE staging_jardineria.stg_oficina            ADD COLUMN fecha_carga DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE staging_jardineria.stg_empleado           ADD COLUMN fecha_carga DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE staging_jardineria.stg_categoria_producto ADD COLUMN fecha_carga DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE staging_jardineria.stg_cliente            ADD COLUMN fecha_carga DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE staging_jardineria.stg_pedido             ADD COLUMN fecha_carga DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE staging_jardineria.stg_producto           ADD COLUMN fecha_carga DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE staging_jardineria.stg_detalle_pedido     ADD COLUMN fecha_carga DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE staging_jardineria.stg_pago               ADD COLUMN fecha_carga DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

USE staging_jardineria;
SHOW TABLES;
