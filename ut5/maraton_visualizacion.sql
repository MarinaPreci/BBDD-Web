-- UT5 · Tabla de pruebas para índices y EXPLAIN (MySQL 8.0)
-- Ejecutar con la base de datos maraton seleccionada: USE maraton;
-- Genera 200.000 filas con una consulta recursiva.

DROP TABLE IF EXISTS visualizacion;
CREATE TABLE visualizacion (
    id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_perfil   INT UNSIGNED NOT NULL,
    id_episodio INT UNSIGNED NOT NULL,
    visto_el    DATE         NOT NULL,
    minutos     TINYINT UNSIGNED NOT NULL,
    FOREIGN KEY (id_perfil)   REFERENCES perfil(id),
    FOREIGN KEY (id_episodio) REFERENCES episodio(id)
);
SET SESSION cte_max_recursion_depth = 200000;
INSERT INTO visualizacion (id_perfil, id_episodio, visto_el, minutos)
WITH RECURSIVE n AS (
    SELECT 1 AS i
    UNION ALL
    SELECT i + 1 FROM n WHERE i < 200000
)
SELECT 1 + MOD(i * 7, 13),
       1 + MOD(i * 11, 16),
       DATE_ADD('2026-01-01', INTERVAL MOD(i, 300) DAY),
       5 + MOD(i * 13, 60)
FROM n;
ANALYZE TABLE visualizacion;
