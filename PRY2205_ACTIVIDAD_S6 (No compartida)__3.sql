UPDATE PROFESIONAL p
SET p.sueldo = p.sueldo * (
    CASE 
        -- Subconsulta para calcular el total de honorarios de ese profesional en Marzo
        WHEN (SELECT SUM(a.honorario) 
              FROM ASESORIA a 
              WHERE a.id_profesional = p.id_profesional
              AND EXTRACT(MONTH FROM a.fin_asesoria) = 3
              AND EXTRACT(YEAR FROM a.fin_asesoria) = EXTRACT(YEAR FROM SYSDATE) - 1
             ) < 1000000 THEN 1.10  -- Aumento del 10%
        ELSE 1.15                   -- Aumento del 15% (si es >= 1.000.000)
    END
)
WHERE EXISTS (
    -- Solo actualizamos a quienes tuvieron asesorías en Marzo del año pasado
    SELECT 1 
    FROM ASESORIA a 
    WHERE a.id_profesional = p.id_profesional
    AND EXTRACT(MONTH FROM a.fin_asesoria) = 3
    AND EXTRACT(YEAR FROM a.fin_asesoria) = EXTRACT(YEAR FROM SYSDATE) - 1
);

COMMIT;