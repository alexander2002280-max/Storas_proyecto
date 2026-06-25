CREATE DATABASE IF NOT EXISTS inventario_metal_mecanica
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE inventario_metal_mecanica;

DROP TABLE IF EXISTS tener;
DROP TABLE IF EXISTS producto;
DROP TABLE IF EXISTS usuarios;
DROP TABLE IF EXISTS categoria;
DROP TABLE IF EXISTS proveedores;
DROP TABLE IF EXISTS rol;
DROP TABLE IF EXISTS inventario;

CREATE TABLE categoria (
    id_cat INT AUTO_INCREMENT PRIMARY KEY,
    nom_cat VARCHAR(30) NOT NULL,
    des_cat VARCHAR(500) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE inventario (
    id_inv INT AUTO_INCREMENT PRIMARY KEY,
    cant_dis INT NOT NULL,
    stock_min INT NOT NULL,
    ubi_inv VARCHAR(30) NOT NULL,
    fec_act DATE NOT NULL
) ENGINE=InnoDB;

CREATE TABLE proveedores (
    id_prove INT AUTO_INCREMENT PRIMARY KEY,
    nom_prove VARCHAR(30) NOT NULL,
    tel_prove VARCHAR(15) NOT NULL,
    dir_prove VARCHAR(50) NOT NULL,
    email_prove VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE rol (
    id_rol INT AUTO_INCREMENT PRIMARY KEY,
    nom_rol VARCHAR(30) NOT NULL,
    des_rol VARCHAR(500) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE producto (
    id_pro INT AUTO_INCREMENT PRIMARY KEY,
    nom_pro VARCHAR(30) NOT NULL,
    des_pro VARCHAR(500) NOT NULL,
    uni_med_pro VARCHAR(30) NOT NULL,
    pre_uni_pro DECIMAL(10,2) NOT NULL,
    id_inv_fk INT NOT NULL,
    id_prove_fk INT NOT NULL,
    CONSTRAINT fk_producto_inventario FOREIGN KEY (id_inv_fk) REFERENCES inventario(id_inv),
    CONSTRAINT fk_producto_proveedor FOREIGN KEY (id_prove_fk) REFERENCES proveedores(id_prove)
) ENGINE=InnoDB;

CREATE TABLE tener (
    cod_tener INT AUTO_INCREMENT PRIMARY KEY,
    id_pro_fk INT NOT NULL,
    id_cat_fk INT NOT NULL,
    CONSTRAINT fk_tener_producto FOREIGN KEY (id_pro_fk) REFERENCES producto(id_pro),
    CONSTRAINT fk_tener_categoria FOREIGN KEY (id_cat_fk) REFERENCES categoria(id_cat)
) ENGINE=InnoDB;

CREATE TABLE usuarios (
    ced_usu INT PRIMARY KEY,
    nom_usu VARCHAR(30) NOT NULL,
    ape_usu VARCHAR(30) NOT NULL,
    tel_usu VARCHAR(15) NOT NULL,
    dir_usu VARCHAR(50) NOT NULL,
    email_usu VARCHAR(80) NOT NULL UNIQUE,
    pass_usu VARCHAR(255) NOT NULL,
    id_inv_fk INT NOT NULL,
    id_rol_fk INT NOT NULL,
    CONSTRAINT fk_usuario_inventario FOREIGN KEY (id_inv_fk) REFERENCES inventario(id_inv),
    CONSTRAINT fk_usuario_rol FOREIGN KEY (id_rol_fk) REFERENCES rol(id_rol)
) ENGINE=InnoDB;

INSERT INTO inventario (cant_dis, stock_min, ubi_inv, fec_act) VALUES
(120, 20, 'Bodega A', CURDATE()),
(45, 10, 'Bodega B', CURDATE()),
(12, 5, 'Estante C', CURDATE());

INSERT INTO rol (nom_rol, des_rol) VALUES
('Administrador', 'Gestiona usuarios e inventario'),
('Operario', 'Consulta productos y existencias');

INSERT INTO categoria (nom_cat, des_cat) VALUES
('Laminas', 'Laminas metalicas para fabricacion'),
('Tornilleria', 'Tornillos, tuercas y arandelas'),
('Herramientas', 'Herramientas de taller metalmecanico');

INSERT INTO proveedores (nom_prove, tel_prove, dir_prove, email_prove) VALUES
('Aceros Andinos', '3001112233', 'Cra 10 #20-30', 'ventas@acerosandinos.com'),
('Metal Partes SAS', '3012223344', 'Calle 15 #8-40', 'contacto@metalpartes.com');

INSERT INTO producto (nom_pro, des_pro, uni_med_pro, pre_uni_pro, id_inv_fk, id_prove_fk) VALUES
('Lamina CR', 'Lamina cold rolled calibre 18', 'Unidad', 85000.00, 1, 1),
('Tornillo M8', 'Tornillo hexagonal M8 galvanizado', 'Caja', 32000.00, 2, 2),
('Disco corte', 'Disco de corte para metal 7 pulgadas', 'Unidad', 9500.00, 3, 2);

INSERT INTO tener (id_pro_fk, id_cat_fk) VALUES
(1, 1),
(2, 2),
(3, 3);
