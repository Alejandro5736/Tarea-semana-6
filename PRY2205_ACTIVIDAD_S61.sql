
ALTER SESSION SET NLS_DATE_FORMAT = 'DD/MM/YYYY';


BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE REPORTE_MES';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -942 THEN
            RAISE;
        END IF;
END;
/


CREATE TABLE REPORTE_MES AS
SELECT
    p.id_profesional AS "Identificador del Profesional",
    p.appaterno || ' ' || p.apmaterno || ' ' || p.nombre AS "Nombre Completo",
    pr.nombre_profesion AS "Nombre de la Profesión",
    c.nom_comuna AS "Comuna de Residencia",
    COUNT(a.cod_empresa) AS "Asesorías Realizadas",
    ROUND(SUM(a.honorario)) AS "Monto Total Honorarios",
    ROUND(AVG(a.honorario)) AS "Honorario Promedio",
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
   
    EXTRACT(MONTH FROM a.fin_asesoria) = 4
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


SELECT * FROM REPORTE_MES;


SELECT 
    p.id_profesional,
    p.nombre || ' ' || p.appaterno AS nombre_completo,
    SUM(a.honorario) AS total_honorarios_marzo,
    p.sueldo AS sueldo_actual
FROM PROFESIONAL p
JOIN ASESORIA a ON p.id_profesional = a.id_profesional
WHERE EXTRACT(MONTH FROM a.fin_asesoria) = 3
  AND EXTRACT(YEAR FROM a.fin_asesoria) = EXTRACT(YEAR FROM SYSDATE) - 1
GROUP BY p.id_profesional, p.nombre, p.appaterno, p.sueldo
ORDER BY p.id_profesional;


UPDATE PROFESIONAL p
SET p.sueldo = ROUND(p.sueldo * (
    CASE 
        WHEN (
            SELECT SUM(a.honorario) 
            FROM ASESORIA a 
            WHERE a.id_profesional = p.id_profesional
            AND EXTRACT(MONTH FROM a.fin_asesoria) = 3
            AND EXTRACT(YEAR FROM a.fin_asesoria) = EXTRACT(YEAR FROM SYSDATE) - 1
        ) < 1000000 THEN 1.10
        ELSE 1.15
    END
))
WHERE EXISTS (

    SELECT 1 
    FROM ASESORIA a 
    WHERE a.id_profesional = p.id_profesional
    AND EXTRACT(MONTH FROM a.fin_asesoria) = 3
    AND EXTRACT(YEAR FROM a.fin_asesoria) = EXTRACT(YEAR FROM SYSDATE) - 1
);


COMMIT;



SELECT 
    p.id_profesional,
    p.nombre || ' ' || p.appaterno AS nombre_completo,
  
    (SELECT SUM(a.honorario) 
     FROM ASESORIA a 
     WHERE a.id_profesional = p.id_profesional 
       AND EXTRACT(MONTH FROM a.fin_asesoria) = 3
       AND EXTRACT(YEAR FROM a.fin_asesoria) = EXTRACT(YEAR FROM SYSDATE) - 1
    ) AS total_honorarios_marzo,
    p.sueldo AS sueldo_nuevo
FROM PROFESIONAL p
WHERE EXISTS (
    SELECT 1 FROM ASESORIA a
    WHERE a.id_profesional = p.id_profesional
    AND EXTRACT(MONTH FROM a.fin_asesoria) = 3
    AND EXTRACT(YEAR FROM a.fin_asesoria) = EXTRACT(YEAR FROM SYSDATE) - 1
)
ORDER BY p.id_profesional;