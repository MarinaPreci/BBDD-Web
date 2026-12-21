-- ============================================================
-- Maratón · creación de las 7 tablas (MySQL 8.0)
-- Orden: primero las tablas padre, después las hijas.
-- ============================================================
CREATE DATABASE IF NOT EXISTS maraton;
USE maraton;

-- Ronda 1 · sin claves foráneas
CREATE TABLE plan (
    id              TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(20)  NOT NULL,
    precio_mensual  DECIMAL(5,2) NOT NULL,
    precio_anual    DECIMAL(6,2),
    CHECK (precio_anual < precio_mensual * 12)
);

CREATE TABLE productora (
    id     INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(60) NOT NULL,
    pais   CHAR(2)     NOT NULL
);

-- Ronda 2 · apuntan a plan y productora
CREATE TABLE usuario (
    id       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    email    VARCHAR(100) NOT NULL UNIQUE,
    edad     TINYINT UNSIGNED,
    idioma   CHAR(2) NOT NULL DEFAULT 'es',
    id_plan  TINYINT UNSIGNED NOT NULL,
    FOREIGN KEY (id_plan) REFERENCES plan(id)
        ON DELETE RESTRICT          -- un plan con usuarios no se borra
        ON UPDATE CASCADE
);

CREATE TABLE serie (
    id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    titulo        VARCHAR(100) NOT NULL,
    anio_estreno  SMALLINT UNSIGNED,
    genero        ENUM('drama','comedia','terror') NOT NULL,
    id_productora INT UNSIGNED,     -- admite NULL: SET NULL lo necesita
    FOREIGN KEY (id_productora) REFERENCES productora(id)
        ON DELETE SET NULL          -- si desaparece la productora, la serie sigue
        ON UPDATE CASCADE
);

-- Ronda 3 · apuntan a usuario y serie
CREATE TABLE perfil (
    id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_usuario  INT UNSIGNED NOT NULL,
    nombre      VARCHAR(30)  NOT NULL,
    infantil    BOOL         NOT NULL DEFAULT FALSE,
    CONSTRAINT uq_usuario_nombre UNIQUE (id_usuario, nombre),   -- sin nombres repetidos por usuario
    FOREIGN KEY (id_usuario) REFERENCES usuario(id)
        ON DELETE CASCADE           -- si se va el usuario, se van sus perfiles
        ON UPDATE CASCADE
);

CREATE TABLE episodio (
    id           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_serie     INT UNSIGNED NOT NULL,
    temporada    TINYINT UNSIGNED NOT NULL,
    numero       TINYINT UNSIGNED NOT NULL,
    titulo       VARCHAR(100) NOT NULL,
    duracion_min SMALLINT UNSIGNED NOT NULL,
    FOREIGN KEY (id_serie) REFERENCES serie(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Ronda 4 · tabla intermedia N:M perfil - serie
CREATE TABLE valoracion (
    id_perfil   INT UNSIGNED,
    id_serie    INT UNSIGNED,
    puntuacion  TINYINT UNSIGNED NOT NULL,
    fecha       DATE NOT NULL,
    PRIMARY KEY (id_perfil, id_serie),
    FOREIGN KEY (id_perfil) REFERENCES perfil(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (id_serie) REFERENCES serie(id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

SHOW TABLES;
