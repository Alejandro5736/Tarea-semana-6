/* Eliminar la tabla si ya existe para evitar errores al re-ejecutar */
DROP TABLE REPORTE_MES;

/* Creación de la tabla con el reporte */
CREATE TABLE REPORTE_MES AS
SELECT
    p.id_profesional AS "Identificador del Profesional",
    -- Concatenamos Apellido Paterno, Materno y Nombre
    p.appaterno || ' ' || p.apmaterno || ' ' || p.nombre AS "Nombre Completo",
    pr.nombre_profesion AS "Nombre de la Profesión",
    c.nom_comuna AS "Comuna de Residencia",
    -- Contamos las asesorías
    COUNT(a.cod_empresa) AS "Asesorías Realizadas",
    -- Sumamos honorarios
    ROUND(SUM(a.honorario)) AS "Monto Total Honorarios",
    -- Promedio redondeado
    ROUND(AVG(a.honorario)) AS "Honorario Promedio",
    -- Mínimo y Máximo
    ROUND(MIN(a.honorario)) AS "Honorario Mínimo",
    ROUND(MAX(a.honorario)) AS "Honorario Máximo"
FROM
    PROFESIONAL p
JOIN
    PROFESION pr ON p.cod_profesion = pr.cod_profesion
JOIN
    COMUNA c ON p.cod_comuna = c.cod_comuna
JOIN
    ASESORIA a ON p.id_profesional = a.id_profesional
WHERE
    -- Filtramos por el mes 4 (Abril)
    EXTRACT(MONTH FROM a.fin_asesoria) = 4
    -- Filtramos por el año pasado respecto a la fecha actual
    AND EXTRACT(YEAR FROM a.fin_asesoria) = EXTRACT(YEAR FROM SYSDATE) - 1
GROUP BY
    p.id_profesional,
    p.appaterno,
    p.apmaterno,
    p.nombre,
    pr.nombre_profesion,
    c.nom_comuna
ORDER BY
    p.id_profesional ASC;

/* Verificación: Mostrar los datos generados */
SELECT * FROM REPORTE_MES;