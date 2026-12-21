CREATE DATABASE plataforma_series;
USE plataforma_series;

-- 1. TABLA PLAN
CREATE TABLE PLAN (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    precio_mensual DECIMAL(8,2) NOT NULL,
    precio_anual DECIMAL(8,2) NOT NULL,

    CONSTRAINT chk_precio_anual
        CHECK (precio_anual < precio_mensual * 12)
);

-- 2. TABLA USUARIO
CREATE TABLE USUARIO (
    id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(100) NOT NULL UNIQUE,
    edad INT,
    idioma VARCHAR(30),
    id_plan INT NOT NULL,

    CONSTRAINT fk_usuario_plan
        FOREIGN KEY (id_plan)
        REFERENCES PLAN(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

-- 3. TABLA PERFIL
CREATE TABLE PERFIL (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario INT NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    infantil BOOLEAN NOT NULL DEFAULT FALSE,

    CONSTRAINT fk_perfil_usuario
        FOREIGN KEY (id_usuario)
        REFERENCES USUARIO(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT uq_perfil_usuario_nombre
        UNIQUE (id_usuario, nombre)
);

-- 4. TABLA PRODUCTORA
CREATE TABLE PRODUCTORA (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    pais VARCHAR(50)
);

-- 5. TABLA SERIE
CREATE TABLE SERIE (
    id INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(150) NOT NULL,
    anio_estreno YEAR,
    genero ENUM('drama', 'comedia', 'terror') NOT NULL,
    id_productora INT,

    CONSTRAINT fk_serie_productora
        FOREIGN KEY (id_productora)
        REFERENCES PRODUCTORA(id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

-- 6. TABLA EPISODIO
CREATE TABLE EPISODIO (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_serie INT NOT NULL,
    temporada INT NOT NULL,
    numero INT NOT NULL,
    titulo VARCHAR(150) NOT NULL,
    duracion_min INT,

    CONSTRAINT fk_episodio_serie
        FOREIGN KEY (id_serie)
        REFERENCES SERIE(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT uq_episodio
        UNIQUE (id_serie, temporada, numero)
);

-- 7. TABLA VALORACION
CREATE TABLE VALORACION (
    id_perfil INT NOT NULL,
    id_serie INT NOT NULL,
    puntuacion DECIMAL(3,1) NOT NULL,
    fecha DATE NOT NULL,

    PRIMARY KEY (id_perfil, id_serie),

    CONSTRAINT fk_valoracion_perfil
        FOREIGN KEY (id_perfil)
        REFERENCES PERFIL(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_valoracion_serie
        FOREIGN KEY (id_serie)
        REFERENCES SERIE(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);