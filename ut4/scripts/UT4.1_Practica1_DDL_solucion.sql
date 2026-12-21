-- =====================================================================
-- UT4.1 · Práctica 1 · Lenguaje SQL (DDL) · SOLUCIÓN
-- Se trabaja en el esquema "pruebas" (se crea si no existe).
-- Cada ejercicio borra antes sus tablas (DROP TABLE IF EXISTS) para que el
-- script se pueda ejecutar varias veces sin errores.
-- =====================================================================
CREATE DATABASE IF NOT EXISTS pruebas;
USE pruebas;

-- Limpieza previa (orden inverso a las dependencias entre tablas)
DROP TABLE IF EXISTS ordenes;
DROP TABLE IF EXISTS empleados_dep;
DROP TABLE IF EXISTS departamentos;
DROP TABLE IF EXISTS proyectos;
DROP TABLE IF EXISTS amigos;
DROP TABLE IF EXISTS Coches;
DROP TABLE IF EXISTS Estudiantes;
DROP TABLE IF EXISTS Productos;
DROP TABLE IF EXISTS Empleados;   -- en Windows/macOS Empleados = empleados (MySQL no distingue mayúsculas)
DROP TABLE IF EXISTS empleados;

-- ---------------------------------------------------------------------
-- 1. Instrucciones DDL básicas
-- ---------------------------------------------------------------------
-- 1.1 Crear la tabla empleados
CREATE TABLE empleados (
    id_empleado INT PRIMARY KEY,
    nombre      VARCHAR(50) NOT NULL,
    edad        INT,
    salario     DECIMAL(10,2)
);

-- 1.2 Añadir la columna direccion
ALTER TABLE empleados ADD COLUMN direccion VARCHAR(100);

-- 1.3 Cambiar el nombre de la columna salario a sueldo
--     (MySQL 8: RENAME COLUMN. Alternativa: CHANGE salario sueldo DECIMAL(10,2))
ALTER TABLE empleados RENAME COLUMN salario TO sueldo;

-- 1.4 Eliminar la columna direccion
ALTER TABLE empleados DROP COLUMN direccion;

-- ---------------------------------------------------------------------
-- 2. Entendiendo los tipos de datos de MySQL
-- ---------------------------------------------------------------------
-- 2.1 Estudiantes
CREATE TABLE Estudiantes (
    ID                 INT PRIMARY KEY,
    Nombre             VARCHAR(50),
    Edad               TINYINT UNSIGNED,      -- 0..255 es suficiente para una edad
    NotaFinal          DECIMAL(4,2),          -- 0.00 .. 10.00
    FechaDeInscripcion DATE
);

-- 2.2 Empleados
-- Ojo: en sistemas que no distinguen mayúsculas (Windows/macOS) "Empleados" es la
-- misma tabla que "empleados" del ejercicio 1. Se borra antes para evitar el
-- error; en el ejercicio 3 se vuelve a crear empleados con su estructura final.
DROP TABLE IF EXISTS Empleados;
CREATE TABLE Empleados (
    ID                  INT PRIMARY KEY,
    Nombre              VARCHAR(50),
    Salario             DECIMAL(10,2),
    FechaDeContratacion DATE,
    TieneBeneficios     BOOLEAN               -- alias de TINYINT(1): TRUE/FALSE
);

-- 2.3 Productos
CREATE TABLE Productos (
    ID       INT PRIMARY KEY,
    Nombre   VARCHAR(50),
    Precio   DECIMAL(10,2),                   -- dinero: DECIMAL, nunca FLOAT
    Cantidad INT
);

-- ---------------------------------------------------------------------
-- 3. Claves foráneas y borrado de tablas
-- ---------------------------------------------------------------------
-- Se recupera la tabla empleados del ejercicio 1 (ya sin direccion).
DROP TABLE IF EXISTS empleados;
CREATE TABLE empleados (
    id_empleado INT PRIMARY KEY,
    nombre      VARCHAR(50) NOT NULL,
    edad        INT,
    sueldo      DECIMAL(10,2)
);

-- 3.1 Tabla proyectos (el enunciado dice "id de empleados": la PK se llama id_empleado)
CREATE TABLE proyectos (
    id           INT PRIMARY KEY,
    nombre       VARCHAR(50) NOT NULL,
    fecha_inicio DATE,
    fecha_fin    DATE,
    id_empleado  INT,
    FOREIGN KEY (id_empleado) REFERENCES empleados (id_empleado)
);

-- 3.2 Agregar la columna direccion a empleados
ALTER TABLE empleados ADD COLUMN direccion VARCHAR(100);

-- 3.3 Eliminar la tabla proyectos
DROP TABLE proyectos;

-- ---------------------------------------------------------------------
-- 4. Más DDL
-- ---------------------------------------------------------------------
-- 4.1 Tabla amigos
CREATE TABLE amigos (
    amigo_id         INT PRIMARY KEY,
    nombre           VARCHAR(50),
    apellido         VARCHAR(50),
    fecha_nacimiento DATE,
    edad             INT
);

-- 4.2 Añadir email al final (por defecto ADD COLUMN añade al final; AFTER lo hace explícito)
ALTER TABLE amigos ADD COLUMN email VARCHAR(100) AFTER edad;

-- ---------------------------------------------------------------------
-- 5. Tablas con claves foráneas
-- ---------------------------------------------------------------------
-- 5.1 departamentos
CREATE TABLE departamentos (
    departamento_id   INT PRIMARY KEY,
    departamento_name VARCHAR(50)
);

-- 5.2 empleados_dep
CREATE TABLE empleados_dep (
    empleado_dep_id    INT PRIMARY KEY,
    nombre             VARCHAR(50),
    apellido           VARCHAR(50),
    fecha_contratacion DATE,
    salario            DECIMAL(10,2),
    departamento_id_fk INT,
    FOREIGN KEY (departamento_id_fk) REFERENCES departamentos (departamento_id)
);

-- 5.3 ordenes (el enunciado habla de "empleados.empleado_id", que no existe:
--     la clave que corresponde es empleados_dep.empleado_dep_id)
CREATE TABLE ordenes (
    pedido_id       INT PRIMARY KEY,
    pedido_fecha    DATE,
    departamento_id INT,
    empleado_id     INT,
    FOREIGN KEY (departamento_id) REFERENCES departamentos (departamento_id),
    FOREIGN KEY (empleado_id)     REFERENCES empleados_dep (empleado_dep_id)
);

-- ---------------------------------------------------------------------
-- 6. Restricciones: tabla Coches
-- ---------------------------------------------------------------------
CREATE TABLE Coches (
    matricula           VARCHAR(10) PRIMARY KEY,            -- clave principal
    marca               VARCHAR(30) NOT NULL,               -- no puede estar vacía
    modelo              VARCHAR(30) UNIQUE,                 -- no se puede repetir
    nuevo               BOOLEAN DEFAULT TRUE,               -- por defecto, true
    precio              DECIMAL(8,2),
    fecha_matriculacion DATE,
    CONSTRAINT ck_coches_precio CHECK (precio BETWEEN 1000 AND 30000)
);

-- ---------------------------------------------------------------------
-- 7. Base de datos agencia
-- ---------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS agencia;
USE agencia;
DROP TABLE IF EXISTS reserva;
DROP TABLE IF EXISTS hotel;
DROP TABLE IF EXISTS turista;

-- 7.1 turista
CREATE TABLE turista (
    id               INT AUTO_INCREMENT PRIMARY KEY,
    nombre           VARCHAR(30) NOT NULL,
    primer_apellido  VARCHAR(30) NOT NULL,
    segundo_apellido VARCHAR(30) NOT NULL,
    telefono         VARCHAR(15) NOT NULL
);

-- 7.2 hotel
CREATE TABLE hotel (
    id        INT AUTO_INCREMENT PRIMARY KEY,
    nombre    VARCHAR(50)  NOT NULL,
    direccion VARCHAR(100) NOT NULL,
    ciudad    VARCHAR(50)  NOT NULL,
    telefono  VARCHAR(15)  NOT NULL,
    plazas    INT          NOT NULL
);

-- 7.3 reserva: PK compuesta (hotel, turista) y dos claves foráneas
CREATE TABLE reserva (
    id_hotel      INT,
    id_turista    INT,
    fecha_entrada DATE NOT NULL,
    fecha_salida  DATE NOT NULL,
    regimen       VARCHAR(2),
    PRIMARY KEY (id_hotel, id_turista),
    FOREIGN KEY (id_hotel)   REFERENCES hotel (id),
    FOREIGN KEY (id_turista) REFERENCES turista (id),
    CONSTRAINT ck_reserva_regimen CHECK (regimen IN ('PC','MP'))
);
