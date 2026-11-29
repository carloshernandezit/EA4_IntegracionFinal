CREATE DATABASE IF NOT EXISTS staging_jardineria
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS staging_jardineria.oficina            LIKE jardineria.oficina;
CREATE TABLE IF NOT EXISTS staging_jardineria.empleado           LIKE jardineria.empleado;
CREATE TABLE IF NOT EXISTS staging_jardineria.Categoria_producto LIKE jardineria.Categoria_producto;
CREATE TABLE IF NOT EXISTS staging_jardineria.cliente            LIKE jardineria.cliente;
CREATE TABLE IF NOT EXISTS staging_jardineria.pedido             LIKE jardineria.pedido;
CREATE TABLE IF NOT EXISTS staging_jardineria.producto           LIKE jardineria.producto;
CREATE TABLE IF NOT EXISTS staging_jardineria.detalle_pedido     LIKE jardineria.detalle_pedido;
CREATE TABLE IF NOT EXISTS staging_jardineria.pago               LIKE jardineria.pago;

USE staging_jardineria;
SHOW TABLES;
