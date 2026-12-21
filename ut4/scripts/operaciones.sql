
USE maraton;


-- **********************     ALTER TABLE tabla  ADD COLUMN  **********************

ALTER TABLE tabla
    ADD COLUMN nombre_columna tipo [restricciones] [FIRST | AFTER otra_columna];


    -- FIRST → la primera de la tabla
ALTER TABLE usuario ADD COLUMN codigo VARCHAR(10);  

SHOW COLUMNS FROM usuario;


-- AFTER email → justo detrás de email
ALTER TABLE usuario ADD COLUMN nombre VARCHAR(50) AFTER email;
-- id | email | nombre | edad | idioma | id_plan

ALTER TABLE usuario
    ADD COLUMN telefono VARCHAR(15);


-- **********************     ALTER TABLE tabla  DROP COLUMN  **********************

ALTER TABLE tabla
    DROP COLUMN nombre_columna;
    
ALTER TABLE usuario 
    DROP COLUMN telefono;

SHOW COLUMNS FROM usuario;

-- **********************     ALTER TABLE tabla  MODIFY COLUMN  **********************

ALTER TABLE tabla
    MODIFY COLUMN nombre_columna tipo [restricciones] [FIRST | AFTER otra_columna];

ALTER TABLE usuario
    MODIFY COLUMN email VARCHAR(50) NOT NULL;


ALTER TABLE usuario
    RENAME COLUMN idioma TO idioma_preferido;


SHOW COLUMNS FROM usuario;





 ALTER TABLE nombre_tabla
    ADD    [COLUMN] columna tipo [restricciones] [FIRST | AFTER otra]   -- añadir columna
  | MODIFY [COLUMN] columna tipo [restricciones]                        -- cambiar tipo/atributos
  | CHANGE [COLUMN] nombre_viejo nombre_nuevo tipo [restricciones]      -- renombrar y cambiar tipo
  | RENAME COLUMN nombre_viejo TO nombre_nuevo                          -- solo renombrar columna
  | DROP   [COLUMN] columna                                             -- borrar columna
  | ADD CONSTRAINT nombre {UNIQUE (col) | CHECK (cond) | FOREIGN KEY (col) REFERENCES tabla(col) [ON DELETE ...] [ON UPDATE ...]}
  | DROP CONSTRAINT nombre                                              -- borrar UNIQUE o CHECK
  | DROP FOREIGN KEY nombre                                             -- borrar FK
  | ADD PRIMARY KEY (col, ...)  |  DROP PRIMARY KEY
  | RENAME [TO] nombre_nuevo;                                           -- renombrar la tabla



ALTER TABLE usuario
    ADD COLUMN tipo_cuenta VARCHAR(1)
        NOT NULL CHECK (tipo_cuenta IN ('G','P','F'));

-- ¿Que está pasando ?


ALTER TABLE usuario
    ADD COLUMN tipo_cuenta VARCHAR(1)
        DEFAULT 'G' 
        NOT NULL
        CHECK (tipo_cuenta IN ('G','P','F'));



 ALTER TABLE plan DROP COLUMN id;
 -- ¿Que está pasando ?




 -- a) usuario ya tiene filas
ALTER TABLE usuario ADD COLUMN tipo_cuenta VARCHAR(1)
    NOT NULL CHECK (tipo_cuenta IN ('G','P','F'));

-- b) serie.id_productora apunta a productora.id
ALTER TABLE productora DROP COLUMN id;

-- c) hay títulos de más de 5 letras
ALTER TABLE serie MODIFY titulo AFTER genero;



-- Añadir y quitar restricciones

ALTER TABLE serie ADD CONSTRAINT uq_serie_titulo_anio UNIQUE (titulo, anio_estreno);
ALTER TABLE serie ADD CONSTRAINT ck_serie_anio CHECK (anio_estreno >= 1950);
ALTER TABLE serie MODIFY anio_estreno SMALLINT UNSIGNED NOT NULL;
ALTER TABLE serie DROP CONSTRAINT uq_serie_titulo_anio;
RENAME TABLE perfil TO perfil_usuario;


-- **********************  DROP, TRUNCATE y DELETE ************************ --

DELETE FROM usuario WHERE id = 3;     -- borra solo ese usuario
DELETE FROM usuario;                  -- borra todos, pero el contador sigue donde estaba

TRUNCATE TABLE usuario;               -- vacía la tabla y reinicia el id a 1

DROP TABLE usuario;                   -- la tabla desaparece
DROP TABLE IF EXISTS usuario;         -- igual, sin error si no existe