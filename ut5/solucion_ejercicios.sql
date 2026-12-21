-- UT5 · Soluciones de la hoja de actividades (MySQL 8.0, base de datos maraton)
-- USE maraton;

-- ===== A · INNER JOIN =====

-- ea1
SELECT s.titulo, p.nombre AS productora
FROM serie s
     JOIN productora p ON s.id_productora = p.id
WHERE p.pais = 'ES'
ORDER BY s.titulo;

-- ea2
SELECT e.titulo AS episodio, s.titulo AS serie, s.anio_estreno
FROM episodio e
     JOIN serie s ON e.id_serie = s.id
WHERE e.duracion_min >= 50
ORDER BY s.titulo, e.temporada, e.numero;

-- ea3
SELECT pe.nombre AS perfil, u.email, pl.nombre AS plan
FROM perfil pe
     JOIN usuario u ON pe.id_usuario = u.id
     JOIN plan pl ON u.id_plan = pl.id
WHERE pe.infantil = 1
ORDER BY pe.id;

-- ea4
SELECT pe.nombre AS perfil, s.titulo AS serie, p.nombre AS productora, v.puntuacion
FROM valoracion v
     JOIN perfil pe ON v.id_perfil = pe.id
     JOIN serie s ON v.id_serie = s.id
     JOIN productora p ON s.id_productora = p.id
WHERE v.puntuacion >= 9
ORDER BY v.puntuacion DESC, pe.nombre;

-- ea5
SELECT a.email AS usuario_a, b.email AS usuario_b, a.id_plan
FROM usuario a
     JOIN usuario b ON a.id_plan = b.id_plan AND a.id < b.id
ORDER BY a.id_plan;

-- ===== B · Composiciones externas y UNION =====

-- eb1
SELECT u.email, pe.nombre AS perfil
FROM usuario u
     LEFT JOIN perfil pe ON pe.id_usuario = u.id AND pe.infantil = 1
ORDER BY u.id, pe.id;

-- eb2
SELECT s.titulo, IFNULL(p.nombre, 'Sin productora') AS productora
FROM serie s
     LEFT JOIN productora p ON s.id_productora = p.id
ORDER BY s.titulo;

-- eb3
SELECT s.titulo
FROM serie s
     LEFT JOIN episodio e ON e.id_serie = s.id AND e.duracion_min > 55
WHERE e.id IS NULL
ORDER BY s.titulo;

-- eb4
SELECT nombre, 'plan' AS tipo FROM plan
UNION ALL
SELECT nombre, 'productora' FROM productora
ORDER BY tipo, nombre;

-- ===== C · Agregación, GROUP BY y HAVING =====

-- ec1
SELECT idioma, COUNT(*) AS usuarios
FROM usuario
GROUP BY idioma
ORDER BY usuarios DESC, idioma;

-- ec2
SELECT pe.nombre AS perfil, COUNT(*) AS valoraciones, ROUND(AVG(v.puntuacion), 1) AS media
FROM valoracion v
     JOIN perfil pe ON v.id_perfil = pe.id
GROUP BY pe.id, pe.nombre
ORDER BY media DESC, pe.nombre;

-- ec3
SELECT s.titulo, SUM(e.duracion_min) AS minutos_totales
FROM serie s
     JOIN episodio e ON e.id_serie = s.id
GROUP BY s.id, s.titulo
HAVING SUM(e.duracion_min) > 100
ORDER BY minutos_totales DESC;

-- ec4
SELECT p.nombre AS productora, COUNT(s.id) AS series, MIN(s.anio_estreno) AS primer_anio
FROM productora p
     LEFT JOIN serie s ON s.id_productora = p.id
GROUP BY p.id, p.nombre
ORDER BY p.nombre;

-- ec5
SELECT genero, COUNT(*) AS series
FROM serie
GROUP BY genero
HAVING COUNT(*) >= 2
ORDER BY series DESC, genero;

-- ===== D · Subconsultas =====

-- ed1
SELECT titulo, anio_estreno
FROM serie
WHERE anio_estreno > (SELECT anio_estreno FROM serie WHERE titulo = 'Cinco domingos')
ORDER BY anio_estreno, titulo;

-- ed2
SELECT titulo
FROM serie
WHERE id IN (SELECT id_serie FROM valoracion WHERE puntuacion = 10)
ORDER BY titulo;

-- ed3
SELECT u.email
FROM usuario u
WHERE NOT EXISTS (SELECT 1
                  FROM perfil pe
                  WHERE pe.id_usuario = u.id AND pe.infantil = 1)
ORDER BY u.id;

-- ed4
SELECT pe.nombre AS perfil, ROUND(AVG(v.puntuacion), 1) AS media
FROM valoracion v
     JOIN perfil pe ON v.id_perfil = pe.id
GROUP BY pe.id, pe.nombre
HAVING AVG(v.puntuacion) > (SELECT AVG(puntuacion) FROM valoracion)
ORDER BY media DESC, pe.nombre;

-- ===== E · Vistas =====

-- ee1
CREATE OR REPLACE VIEW v_resumen_serie AS
SELECT s.id, s.titulo, s.genero, COUNT(e.id) AS episodios, IFNULL(SUM(e.duracion_min), 0) AS minutos_totales
FROM serie s
     LEFT JOIN episodio e ON e.id_serie = s.id
GROUP BY s.id, s.titulo, s.genero;

-- ee1b
CREATE OR REPLACE VIEW v_resumen_serie AS
SELECT s.id, s.titulo, s.genero, COUNT(e.id) AS episodios, IFNULL(SUM(e.duracion_min), 0) AS minutos_totales
FROM serie s
     LEFT JOIN episodio e ON e.id_serie = s.id
GROUP BY s.id, s.titulo, s.genero;
SELECT titulo, episodios, minutos_totales
FROM v_resumen_serie
WHERE genero = 'drama'
ORDER BY minutos_totales DESC;

-- ee2
CREATE OR REPLACE VIEW v_usuario_plan AS
SELECT u.id, u.email, u.idioma, pl.nombre AS plan, pl.precio_mensual
FROM usuario u
     JOIN plan pl ON u.id_plan = pl.id;

-- ee2b
CREATE OR REPLACE VIEW v_usuario_plan AS
SELECT u.id, u.email, u.idioma, pl.nombre AS plan, pl.precio_mensual
FROM usuario u
     JOIN plan pl ON u.id_plan = pl.id;
SELECT plan, COUNT(*) AS usuarios, SUM(precio_mensual) AS ingresos
FROM v_usuario_plan
GROUP BY plan
ORDER BY ingresos DESC;

-- ===== F · Retos combinados =====

-- ex1
SELECT pl.nombre AS plan, COUNT(DISTINCT u.id) AS usuarios, COUNT(pe.id) AS perfiles, ROUND(AVG(u.edad), 1) AS edad_media
FROM plan pl
     LEFT JOIN usuario u ON u.id_plan = pl.id
     LEFT JOIN perfil pe ON pe.id_usuario = u.id
GROUP BY pl.id, pl.nombre
ORDER BY pl.id;

-- ex2
SELECT s.titulo, IFNULL(p.nombre, 'Sin productora') AS productora, COUNT(*) AS valoraciones, ROUND(AVG(v.puntuacion), 1) AS media
FROM valoracion v
     JOIN serie s ON v.id_serie = s.id
     LEFT JOIN productora p ON s.id_productora = p.id
GROUP BY s.id, s.titulo, p.nombre
HAVING COUNT(*) >= 2
ORDER BY media DESC, s.titulo
LIMIT 3;

-- ex3
SELECT u.email, COUNT(DISTINCT pe.id) AS perfiles, COUNT(v.id_serie) AS valoraciones
FROM usuario u
     LEFT JOIN perfil pe ON pe.id_usuario = u.id
     LEFT JOIN valoracion v ON v.id_perfil = pe.id
GROUP BY u.id, u.email
ORDER BY valoraciones DESC, u.email;

-- ex4
SELECT s.titulo, SUM(e.duracion_min) AS minutos_totales
FROM serie s
     JOIN episodio e ON e.id_serie = s.id
GROUP BY s.id, s.titulo
HAVING SUM(e.duracion_min) > (SELECT AVG(t.total)
                              FROM (SELECT SUM(duracion_min) AS total
                                    FROM episodio
                                    GROUP BY id_serie) t)
ORDER BY minutos_totales DESC;

-- ex5
SELECT p.nombre AS productora, ROUND(AVG(v.puntuacion), 1) AS media
FROM productora p
     JOIN serie s ON s.id_productora = p.id
     JOIN valoracion v ON v.id_serie = s.id
GROUP BY p.id, p.nombre
HAVING AVG(v.puntuacion) >= 8
ORDER BY media DESC;

