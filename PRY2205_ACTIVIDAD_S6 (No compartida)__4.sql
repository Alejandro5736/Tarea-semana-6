SELECT 
    p.id_profesional,
    p.nombre || ' ' || p.appaterno AS nombre_completo,
    p.sueldo AS sueldo_nuevo
FROM PROFESIONAL p
WHERE EXISTS (
    SELECT 1 FROM ASESORIA a
    WHERE a.id_profesional = p.id_profesional
    AND EXTRACT(MONTH FROM a.fin_asesoria) = 3
    AND EXTRACT(YEAR FROM a.fin_asesoria) = EXTRACT(YEAR FROM SYSDATE) - 1
)
ORDER BY p.id_profesional;