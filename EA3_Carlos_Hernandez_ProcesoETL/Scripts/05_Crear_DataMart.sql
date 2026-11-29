SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
DROP DATABASE IF EXISTS datamart_jardineria;
CREATE DATABASE datamart_jardineria CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE datamart_jardineria;

CREATE TABLE dim_categoria (
  Id_Categoria   INT          NOT NULL PRIMARY KEY,
  Desc_Categoria VARCHAR(100) NOT NULL,
  fecha_carga    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE dim_producto (
  ID_producto    INT          NOT NULL PRIMARY KEY,
  CodigoProducto VARCHAR(30)  NOT NULL,
  nombre         VARCHAR(150) NOT NULL,
  fecha_carga    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE dim_tiempo (
  anio        SMALLINT NOT NULL PRIMARY KEY,
  fecha_carga DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE fact_ventas (
  ID_detalle_pedido INT           NOT NULL PRIMARY KEY,
  ID_pedido         INT           NOT NULL,
  ID_producto       INT           NOT NULL,
  Id_Categoria      INT           NOT NULL,
  anio              SMALLINT      NOT NULL,
  cantidad          INT           NOT NULL,
  precio_unidad     DECIMAL(15,2) NOT NULL,
  total_venta       DECIMAL(15,2) NOT NULL,
  fecha_carga       DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (ID_producto)  REFERENCES dim_producto(ID_producto),
  FOREIGN KEY (Id_Categoria) REFERENCES dim_categoria(Id_Categoria),
  FOREIGN KEY (anio)         REFERENCES dim_tiempo(anio)
);
