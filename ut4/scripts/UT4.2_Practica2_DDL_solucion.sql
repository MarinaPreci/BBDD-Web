-- =====================================================================
-- UT4.2 · Práctica 2 · Lenguaje SQL (DDL) · SOLUCIÓN
-- Se usan CREATE DATABASE IF NOT EXISTS y DROP TABLE IF EXISTS para poder
-- ejecutar el script varias veces sin errores.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Modificando tablas (base de datos prueba)
-- ---------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS prueba;
USE prueba;
DROP TABLE IF EXISTS usuario;

-- 1.1 Tabla usuario con PK id y la columna nombre
CREATE TABLE usuario (
    id     INT PRIMARY KEY,
    nombre VARCHAR(20)
);

-- 1.2 nombre pasa a admitir 50 caracteres y a ser NOT NULL
ALTER TABLE usuario MODIFY nombre VARCHAR(50) NOT NULL;

-- 1.3 Renombrar nombre como nombre_usuario, 30 caracteres, NOT NULL
ALTER TABLE usuario CHANGE nombre nombre_usuario VARCHAR(30) NOT NULL;
-- ¿Otra instrucción? Sí, en MySQL 8 se puede hacer en dos pasos:
--   ALTER TABLE usuario RENAME COLUMN nombre TO nombre_usuario;   -- solo cambia el nombre
--   ALTER TABLE usuario MODIFY nombre_usuario VARCHAR(30) NOT NULL; -- cambia tipo y restricción
-- (RENAME COLUMN no permite cambiar el tipo; CHANGE hace ambas cosas a la vez.)
-- Ojo: reducir de 50 a 30 caracteres falla si ya hay datos más largos.

-- 1.4 Borrar la columna nombre (la de ahora, nombre_usuario)
ALTER TABLE usuario DROP COLUMN nombre_usuario;

-- 1.5 Borrar la columna id
-- ALTER TABLE usuario DROP COLUMN id;
-- Da ERROR 1090: "You can't delete all columns with ALTER TABLE; use DROP TABLE
-- instead". id es ahora la única columna que queda: una tabla no puede quedarse
-- sin columnas, así que para eliminarla hay que borrar la tabla entera.
DROP TABLE usuario;

-- ---------------------------------------------------------------------
-- 2. Base de datos pubs
-- Integridad referencial: regla que garantiza que todo valor de una clave ajena
-- exista como clave primaria en la tabla referenciada (no hay "huérfanos"): no se
-- puede insertar un pub con una localidad inexistente ni borrar una localidad que
-- tenga pubs asociados (salvo que se defina ON DELETE/UPDATE CASCADE o SET NULL).
-- ---------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS pubs;
USE pubs;
DROP TABLE IF EXISTS pub_empleado;
DROP TABLE IF EXISTS existencias;
DROP TABLE IF EXISTS titular;
DROP TABLE IF EXISTS pub;
DROP TABLE IF EXISTS empleado;
DROP TABLE IF EXISTS localidad;

CREATE TABLE localidad (
    cod_localidad INT          PRIMARY KEY,
    nombre        VARCHAR(40)  NOT NULL
);

CREATE TABLE pub (
    cod_pub         VARCHAR(10)  PRIMARY KEY,
    nombre          VARCHAR(40)  NOT NULL,
    licencia_fiscal VARCHAR(20)  NOT NULL,
    domicilio       VARCHAR(60),                          -- único campo opcional
    fecha_apertura  DATE         NOT NULL,
    horario         VARCHAR(4)   NOT NULL,
    cod_localidad   INT          NOT NULL,
    FOREIGN KEY (cod_localidad) REFERENCES localidad (cod_localidad),
    CONSTRAINT ck_pub_horario CHECK (horario IN ('HOR1','HOR2','HOR3'))
);

CREATE TABLE titular (
    dni_titular VARCHAR(9)  PRIMARY KEY,
    nombre      VARCHAR(40) NOT NULL,
    domicilio   VARCHAR(60),
    cod_pub     VARCHAR(10) NOT NULL,
    FOREIGN KEY (cod_pub) REFERENCES pub (cod_pub)
);

CREATE TABLE empleado (
    dni_empleado VARCHAR(9)  PRIMARY KEY,
    nombre       VARCHAR(40) NOT NULL,
    domicilio    VARCHAR(60)
);

CREATE TABLE existencias (
    cod_articulo VARCHAR(10)   PRIMARY KEY,
    nombre       VARCHAR(40)   NOT NULL,
    cantidad     INT           NOT NULL,
    precio       DECIMAL(8,2)  NOT NULL,
    cod_pub      VARCHAR(10)   NOT NULL,
    FOREIGN KEY (cod_pub) REFERENCES pub (cod_pub),
    CONSTRAINT ck_existencias_precio CHECK (precio <> 0)  -- no se admite precio 0 (con > 0 tampoco habría negativos)
);

CREATE TABLE pub_empleado (
    cod_pub      VARCHAR(10),
    dni_empleado VARCHAR(9),
    funcion      VARCHAR(10),
    PRIMARY KEY (cod_pub, dni_empleado, funcion),
    FOREIGN KEY (cod_pub)      REFERENCES pub (cod_pub),
    FOREIGN KEY (dni_empleado) REFERENCES empleado (dni_empleado),
    CONSTRAINT ck_pubemp_funcion CHECK (funcion IN ('CAMARERO','SEGURIDAD','LIMPIEZA'))
);

-- ---------------------------------------------------------------------
-- 3. Base de datos empresa
-- Notas de diseño:
--  * En el enunciado las columnas que enlazan tablas tienen tipos distintos
--    (EMPLEADOS.DNI es VARCHAR(9) pero ESTUDIOS.EMPLEADO_DNI y SUPERVISOR_DNI son
--    INT(8)). Una clave ajena debe tener el mismo tipo que la clave que referencia,
--    así que esas columnas se declaran VARCHAR(9).
--  * INT(5) se escribe INT: en MySQL 8 el ancho de visualización está obsoleto.
-- ---------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS empresa;
USE empresa;
DROP TABLE IF EXISTS estudios;
DROP TABLE IF EXISTS historial_salarial;
DROP TABLE IF EXISTS historial_laboral;
DROP TABLE IF EXISTS universidades;
DROP TABLE IF EXISTS trabajos;
DROP TABLE IF EXISTS departamentos;
DROP TABLE IF EXISTS empleados;

CREATE TABLE empleados (
    dni        VARCHAR(9)  PRIMARY KEY,
    nombre     VARCHAR(10) NOT NULL,
    apellido1  VARCHAR(15) NOT NULL,
    apellido2  VARCHAR(15),
    direcc1    VARCHAR(25),
    direcc2    VARCHAR(20),
    ciudad     VARCHAR(20),
    provincia  VARCHAR(20),
    cod_postal VARCHAR(5),
    sexo       VARCHAR(1),
    fecha_nac  DATE,
    CONSTRAINT ck_empleados_sexo CHECK (sexo IN ('H','M'))
);

CREATE TABLE departamentos (
    dpto_cod    INT PRIMARY KEY,
    nombre_dpto VARCHAR(30) NOT NULL UNIQUE,                -- dos departamentos no se llaman igual
    dpto_padre  INT,                                        -- departamento del que depende (opcional)
    presupuesto INT NOT NULL,
    pres_actual INT,
    FOREIGN KEY (dpto_padre) REFERENCES departamentos (dpto_cod)
);

CREATE TABLE universidades (
    univ_cod    INT PRIMARY KEY,
    nombre_univ VARCHAR(25) NOT NULL,
    ciudad      VARCHAR(20),
    municipio   VARCHAR(2),
    cod_postal  VARCHAR(5)
);

CREATE TABLE trabajos (
    trabajo_cod INT PRIMARY KEY,
    nombre_trab VARCHAR(20) NOT NULL UNIQUE,                -- dos trabajos no se llaman igual
    salario_min INT NOT NULL,
    salario_max INT NOT NULL
);

-- Un empleado puede tener varios estudios: la PK incluye universidad, año y grado
CREATE TABLE estudios (
    empleado_dni VARCHAR(9),
    universidad  INT,
    `año`        INT,
    grado        VARCHAR(3),
    especialidad VARCHAR(20),
    PRIMARY KEY (empleado_dni, universidad, `año`, grado),
    FOREIGN KEY (empleado_dni) REFERENCES empleados (dni),
    FOREIGN KEY (universidad)  REFERENCES universidades (univ_cod)
);

-- Un solo trabajo en cada momento: la PK (empleado, fecha_inicio) impide dos
-- trabajos que empiecen el mismo día para el mismo empleado.
CREATE TABLE historial_laboral (
    empleado_dni  VARCHAR(9),
    trabajo_cod   INT NOT NULL,
    fecha_inicio  DATE,
    fecha_fin     DATE,                                      -- NULL = trabajo actual
    dpto_cod      INT NOT NULL,
    supervisor_dni VARCHAR(9),
    PRIMARY KEY (empleado_dni, fecha_inicio),
    FOREIGN KEY (empleado_dni)   REFERENCES empleados (dni),
    FOREIGN KEY (trabajo_cod)    REFERENCES trabajos (trabajo_cod),
    FOREIGN KEY (dpto_cod)       REFERENCES departamentos (dpto_cod),
    FOREIGN KEY (supervisor_dni) REFERENCES empleados (dni)
);

-- Un solo salario en cada momento: PK (empleado, fecha_comienzo)
CREATE TABLE historial_salarial (
    empleado_dni   VARCHAR(9),
    salario        INT NOT NULL,
    fecha_comienzo DATE,
    fecha_fin      DATE,
    PRIMARY KEY (empleado_dni, fecha_comienzo),
    FOREIGN KEY (empleado_dni) REFERENCES empleados (dni)
);
