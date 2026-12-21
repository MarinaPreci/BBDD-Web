-- =====================================================================
-- UT4.3 · Práctica 3 · Lenguaje SQL (DDL) · SOLUCIÓN
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Base de datos COL_PELICULAS (restricciones en las claves foráneas)
-- ---------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS COL_PELICULAS;
USE COL_PELICULAS;
DROP TABLE IF EXISTS actores_peliculas;
DROP TABLE IF EXISTS peliculas;
DROP TABLE IF EXISTS actores;
DROP TABLE IF EXISTS directores;
DROP TABLE IF EXISTS generos;

CREATE TABLE generos (
    cod_genero  INT PRIMARY KEY,
    genero      VARCHAR(30) NOT NULL,
    descripcion VARCHAR(200) NOT NULL                       -- no nula
);

CREATE TABLE directores (
    cod_director      INT PRIMARY KEY,
    nombre_director   VARCHAR(60) NOT NULL,
    lugar_nacimiento  VARCHAR(60),
    fecha_nacimiento  DATE
);

CREATE TABLE actores (
    cod_actor         INT PRIMARY KEY,
    nombre            VARCHAR(60) NOT NULL,
    lugar_nacimiento  VARCHAR(60),
    fecha_nacimiento  DATE,
    sexo              CHAR(1) NOT NULL,                     -- una letra, no admite nulos
    CONSTRAINT ck_actores_sexo CHECK (sexo IN ('M','H'))
);

CREATE TABLE peliculas (
    cod_pelicula INT PRIMARY KEY,
    titulo       VARCHAR(100) NOT NULL,                     -- no nulo
    director     INT,
    `año`        SMALLINT,
    genero       INT,
    -- relación con GENEROS (por defecto: no se puede borrar un género con películas)
    FOREIGN KEY (genero)   REFERENCES generos (cod_genero),
    -- al borrar un director, sus películas quedan con director NULL;
    -- al actualizar su código, se actualizan sus películas
    FOREIGN KEY (director) REFERENCES directores (cod_director)
        ON DELETE SET NULL ON UPDATE CASCADE
);

-- El nombre ACTORES-PELICULAS lleva guion y obligaría a escribirlo siempre entre
-- comillas invertidas (`actores-peliculas`); se usa guion bajo.
CREATE TABLE actores_peliculas (
    cod_pelicula INT,
    cod_actor    INT,
    personaje    VARCHAR(60) NOT NULL,                      -- no nulo
    PRIMARY KEY (cod_pelicula, cod_actor),
    -- al borrar una película se borran automáticamente sus filas aquí
    FOREIGN KEY (cod_pelicula) REFERENCES peliculas (cod_pelicula)
        ON DELETE CASCADE,
    FOREIGN KEY (cod_actor)    REFERENCES actores (cod_actor)
);

-- ---------------------------------------------------------------------
-- 2. Base de datos BIBLIOTECA
-- Diseño: el enunciado deja abiertas claves y relaciones.
--  * AUTORES y EDITORIALES no traen identificador: se añade una PK numérica
--    autoincremental (los nombres pueden repetirse o cambiar).
--  * SOCIOS: "número" es la PK; el DNI es único (clave alternativa).
--  * LIBROS: el ISBN es la PK natural.
--  * Relaciones: un autor escribe varios libros (1:N), una editorial publica varios
--    libros (1:N), un socio realiza varios préstamos (1:N) y un libro puede
--    prestarse muchas veces (1:N). PRESTAMOS enlaza SOCIOS con LIBROS.
-- ---------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS BIBLIOTECA;
USE BIBLIOTECA;
DROP TABLE IF EXISTS prestamos;
DROP TABLE IF EXISTS libros;
DROP TABLE IF EXISTS socios;
DROP TABLE IF EXISTS editoriales;
DROP TABLE IF EXISTS autores;

CREATE TABLE autores (
    id_autor     INT AUTO_INCREMENT PRIMARY KEY,
    nombre       VARCHAR(60) NOT NULL,
    nacionalidad VARCHAR(40)
);

CREATE TABLE editoriales (
    id_editorial INT AUTO_INCREMENT PRIMARY KEY,
    nombre       VARCHAR(60) NOT NULL UNIQUE,               -- no se repite una editorial
    direccion    VARCHAR(100)
);

CREATE TABLE socios (
    numero    INT AUTO_INCREMENT PRIMARY KEY,
    nombre    VARCHAR(40) NOT NULL,
    apellido  VARCHAR(60) NOT NULL,
    direccion VARCHAR(100),
    telefono  VARCHAR(15),
    dni       VARCHAR(9)  NOT NULL UNIQUE                   -- un DNI = un socio
);

CREATE TABLE libros (
    isbn         VARCHAR(13) PRIMARY KEY,
    titulo       VARCHAR(100) NOT NULL,
    autor        INT NOT NULL,
    editorial    INT NOT NULL,
    `año_edicion` SMALLINT,
    FOREIGN KEY (autor)     REFERENCES autores (id_autor)
        ON UPDATE CASCADE,                                   -- no se borra un autor con libros
    FOREIGN KEY (editorial) REFERENCES editoriales (id_editorial)
        ON UPDATE CASCADE,
    CONSTRAINT ck_libros_anio CHECK (`año_edicion` >= 1450)  -- año de la imprenta de Gutenberg
);

CREATE TABLE prestamos (
    codigo INT AUTO_INCREMENT PRIMARY KEY,
    fecha  DATE NOT NULL DEFAULT (CURRENT_DATE),             -- por defecto, hoy
    socio  INT NOT NULL,
    libro  VARCHAR(13) NOT NULL,
    FOREIGN KEY (socio) REFERENCES socios (numero)
        ON UPDATE CASCADE,                                   -- no se borra un socio con préstamos
    FOREIGN KEY (libro) REFERENCES libros (isbn)
        ON UPDATE CASCADE,
    UNIQUE (libro, fecha, socio)                             -- el mismo préstamo no se registra dos veces
);
