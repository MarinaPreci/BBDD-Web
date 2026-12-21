-- ============================================================
-- Maratón · datos de ejemplo (respeta el orden padre → hijo)
-- Ejecutar DESPUÉS de crear las tablas. Se puede repetir las veces que haga falta.
-- ============================================================
USE maraton;

-- 0. Limpieza: vacía las tablas y reinicia los AUTO_INCREMENT a 1.
--    Sin esto, si ya hubo inserts (o intentos fallidos), los id no empiezan
--    en 1 y las claves foráneas de abajo (id_usuario = 1, 2, 3...) no encajan.
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE valoracion;
TRUNCATE TABLE episodio;
TRUNCATE TABLE perfil;
TRUNCATE TABLE serie;
TRUNCATE TABLE usuario;
TRUNCATE TABLE productora;
TRUNCATE TABLE plan;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. Tablas sin claves foráneas ---------------------------------
INSERT INTO plan (nombre, precio_mensual, precio_anual) VALUES
    ('Gratuito',  0.00,  NULL),      -- sin opción anual
    ('Básico',    7.99,  79.90),
    ('Premium',  12.99, 129.90),
    ('Familiar', 17.99, 179.90);

INSERT INTO productora (nombre, pais) VALUES
    ('Faro Films',       'ES'),
    ('Nube Roja',        'US'),
    ('Domingo Studio',   'FR'),
    ('Atlántico Media',  'PT'),
    ('Cine del Sur',     'MX');      -- aún sin series

-- 2. Dependen de plan y productora ------------------------------
INSERT INTO usuario (email, edad, idioma, id_plan) VALUES
    ('ana.lopez@correo.test',     34, 'es', 3),
    ('carlos.ruiz@correo.test',   28, 'es', 2),
    ('marta.silva@correo.test',   41, 'pt', 4),
    ('john.smith@correo.test',    19, 'en', 1),
    ('lucie.martin@correo.test',  52, 'fr', 3),
    ('pablo.gil@correo.test',     16, 'es', 1),
    ('sara.vega@correo.test',     37, 'es', 4),
    ('david.mora@correo.test',    45, 'es', 2);   -- (idioma por defecto: 'es')

INSERT INTO serie (titulo, anio_estreno, genero, id_productora) VALUES
    ('Noche en el faro',   2024, 'drama',   1),
    ('Algoritmo rojo',     2025, 'terror',  2),
    ('Cinco domingos',     2023, 'comedia', 3),
    ('La última marea',    2022, 'drama',   4),
    ('Sótano 13',          2024, 'terror',  1),
    ('Vecinos imposibles', 2021, 'comedia', 3),
    ('Hilo de plata',      2025, 'drama',   NULL);   -- sin productora (0,1)

-- 3. Dependen de usuario y serie --------------------------------
INSERT INTO perfil (id_usuario, nombre, infantil) VALUES
    (1, 'Ana',     FALSE),
    (1, 'Peques',  TRUE),
    (2, 'Carlos',  FALSE),
    (3, 'Marta',   FALSE),
    (3, 'Lucas',   TRUE),
    (3, 'Julia',   TRUE),
    (4, 'John',    FALSE),
    (5, 'Lucie',   FALSE),
    (5, 'Kids',    TRUE),
    (6, 'Pablo',   FALSE),
    (7, 'Sara',    FALSE),
    (7, 'Peques',  TRUE),     -- el mismo nombre en otro usuario SÍ se puede repetir
    (8, 'David',   FALSE);

INSERT INTO episodio (id_serie, temporada, numero, titulo, duracion_min) VALUES
    (1, 1, 1, 'La llegada',        52),
    (1, 1, 2, 'Luz apagada',       48),
    (1, 1, 3, 'El guardián',       55),
    (1, 2, 1, 'Marea baja',        50),
    (2, 1, 1, 'Compilando',        44),
    (2, 1, 2, 'Error 404',         47),
    (3, 1, 1, 'Primer domingo',    28),
    (3, 1, 2, 'Segundo domingo',   27),
    (3, 1, 3, 'Tercer domingo',    29),
    (4, 1, 1, 'Pleamar',           58),
    (4, 1, 2, 'Bajamar',           61),
    (5, 1, 1, 'La escalera',       42),
    (5, 1, 2, 'La puerta cerrada', 45),
    (6, 1, 1, 'Mudanza',           25),
    (6, 1, 2, 'Ruido',             24),
    (7, 1, 1, 'Primer hilo',       51);

-- 4. Tabla N:M ---------------------------------------------------
INSERT INTO valoracion (id_perfil, id_serie, puntuacion, fecha) VALUES
    (1, 1, 9,  '2026-09-12'),
    (1, 4, 8,  '2026-09-20'),
    (2, 6, 7,  '2026-09-21'),
    (3, 2, 6,  '2026-09-25'),
    (3, 5, 8,  '2026-10-01'),
    (4, 1, 10, '2026-10-02'),
    (4, 3, 9,  '2026-10-03'),
    (5, 6, 8,  '2026-10-03'),
    (7, 2, 5,  '2026-10-04'),
    (8, 3, 7,  '2026-10-05'),
    (8, 4, 9,  '2026-10-05'),
    (10, 5, 7, '2026-10-06'),
    (11, 1, 8, '2026-10-07'),
    (11, 7, 9, '2026-10-08'),
    (13, 3, 6, '2026-10-09');

-- Comprobación rápida
SELECT 'plan' AS tabla, COUNT(*) AS filas FROM plan
UNION ALL SELECT 'productora', COUNT(*) FROM productora
UNION ALL SELECT 'usuario', COUNT(*) FROM usuario
UNION ALL SELECT 'serie', COUNT(*) FROM serie
UNION ALL SELECT 'perfil', COUNT(*) FROM perfil
UNION ALL SELECT 'episodio', COUNT(*) FROM episodio
UNION ALL SELECT 'valoracion', COUNT(*) FROM valoracion;
