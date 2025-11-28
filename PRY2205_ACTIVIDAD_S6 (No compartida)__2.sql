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