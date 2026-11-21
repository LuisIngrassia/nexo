USE NexoAcademico;
GO

/* ================================================================
   CONSULTAS DE NEGOCIO
   ================================================================ */

-- 1. Estudiantes por carrera
SELECT
    c.nombre AS carrera,
    c.plan_estudios,
    COUNT(ec.id_estudiante) AS cantidad_estudiantes,
    COUNT(CASE WHEN ec.estado = 'ACTIVO' THEN 1 END) AS estudiantes_activos
FROM Carrera c
LEFT JOIN Estudiante_Carrera ec ON ec.id_carrera = c.id_carrera
GROUP BY c.nombre, c.plan_estudios
ORDER BY cantidad_estudiantes DESC;

-- 2. Ofertas publicadas y de pertinencia alta por carrera
SELECT
    c.nombre AS carrera,
    c.plan_estudios,
    COUNT(o.id_oferta) AS cantidad_ofertas,
    COUNT(CASE WHEN o.id_oferta IS NOT NULL AND oc.pertinencia = 'ALTA' THEN 1 END) AS ofertas_pertinencia_alta
FROM Carrera c
LEFT JOIN Oferta_Carrera oc ON oc.id_carrera = c.id_carrera
LEFT JOIN Oferta o ON o.id_oferta = oc.id_oferta AND o.estado = 'PUBLICADA'
GROUP BY c.nombre, c.plan_estudios
ORDER BY cantidad_ofertas DESC;

-- 3. Competencias más solicitadas
SELECT
    c.nombre AS competencia,
    COUNT(oc.id_oferta) AS cantidad_ofertas
FROM Competencia c
LEFT JOIN Oferta_Competencia oc
    ON oc.id_competencia = c.id_competencia
GROUP BY c.nombre
ORDER BY cantidad_ofertas DESC;

-- 4. Competencias declaradas por estudiante y nivel
SELECT
    e.legajo,
    e.nombre,
    e.apellido,
    c.nombre AS competencia,
    ec.nivel_declarado,
    CASE
        WHEN ec.nivel_declarado = 1 THEN 'BASICO'
        WHEN ec.nivel_declarado = 2 THEN 'INTERMEDIO'
        WHEN ec.nivel_declarado = 3 THEN 'AVANZADO'
    END AS nivel
FROM Estudiante e
INNER JOIN Estudiante_Competencia ec
    ON ec.id_estudiante = e.id_estudiante
INNER JOIN Competencia c
    ON c.id_competencia = ec.id_competencia
ORDER BY e.apellido, e.nombre, c.nombre;

-- 5. Embudo acumulativo de postulaciones por oferta
SELECT *
FROM vw_EmbudoPostulaciones
ORDER BY titulo, estado;

-- 6. Postulaciones sin entrevista
SELECT
    p.id_postulacion,
    e.legajo,
    e.nombre,
    e.apellido,
    o.titulo,
    p.estado
FROM Postulacion p
INNER JOIN Estudiante e ON e.id_estudiante = p.id_estudiante
INNER JOIN Oferta o ON o.id_oferta = p.id_oferta
WHERE NOT EXISTS (
    SELECT 1
    FROM Entrevista en
    WHERE en.id_postulacion = p.id_postulacion
);

-- 7. Prácticas activas
SELECT *
FROM vw_PracticasActivas
ORDER BY fecha_inicio;

-- 8. Prácticas que requieren intervención de la facultad
SELECT *
FROM vw_PracticasQueRequierenIntervencion
ORDER BY proxima_revision;

-- 9. Resultados por empresa
SELECT *
FROM vw_ResultadosEmpresa
ORDER BY promedio_satisfaccion DESC;

-- 10. Resultados por carrera
SELECT *
FROM vw_ResultadosCarrera
ORDER BY promedio_satisfaccion DESC;

-- 11. Avance académico por estudiante y carrera
SELECT *
FROM vw_AvanceAcademico
ORDER BY porcentaje_avance DESC;

-- 12. Brecha de competencias
SELECT *
FROM vw_BrechaCompetencias
ORDER BY ofertas_que_la_solicitan DESC;

-- 13. Motivos y responsables de rechazos y retiros
SELECT
    p.id_postulacion,
    e.legajo,
    o.titulo,
    h.estado_nuevo,
    h.motivo,
    h.usuario
FROM Postulacion_Estado_Historial h
INNER JOIN Postulacion p ON p.id_postulacion = h.id_postulacion
INNER JOIN Estudiante e ON e.id_estudiante = p.id_estudiante
INNER JOIN Oferta o ON o.id_oferta = p.id_oferta
WHERE h.estado_nuevo IN ('RECHAZADA', 'RETIRADA')
ORDER BY p.id_postulacion;

-- 14. Empresas sin convenio vigente
SELECT
    e.id_empresa,
    e.razon_social,
    e.sector
FROM Empresa e
WHERE NOT EXISTS (
    SELECT 1
    FROM Convenio c
    WHERE c.id_empresa = e.id_empresa
      AND c.estado = 'VIGENTE'
      AND c.fecha_inicio <= CAST(GETDATE() AS date)
      AND (c.fecha_fin IS NULL OR c.fecha_fin >= CAST(GETDATE() AS date))
);

/* ----------------------------------------------------------------
   CONSULTAS CON FUNCIONES DE VENTANA
   ---------------------------------------------------------------- */

-- 15. Ranking de carreras por satisfacción
SELECT
    RANK() OVER (ORDER BY AVG(ev.puntaje_satisfaccion) DESC) AS puesto,
    c.nombre AS carrera,
    COUNT(DISTINCT pr.id_practica) AS practicas_evaluadas,
    CAST(AVG(ev.puntaje_satisfaccion) AS DECIMAL(3,2)) AS promedio_satisfaccion,
    CAST(AVG(ev.puntaje_desempeno) AS DECIMAL(3,2)) AS promedio_desempeno
FROM Carrera c
INNER JOIN Postulacion po ON po.id_carrera = c.id_carrera
INNER JOIN Practica pr ON pr.id_postulacion = po.id_postulacion
INNER JOIN Evaluacion ev ON ev.id_practica = pr.id_practica
GROUP BY c.id_carrera, c.nombre
ORDER BY puesto, carrera;

-- 16. Vacantes de ofertas publicadas por carrera y pertinencia
SELECT
    c.nombre AS carrera,
    oc.pertinencia,
    COUNT(o.id_oferta) AS ofertas,
    SUM(o.vacantes) AS vacantes,
    SUM(SUM(o.vacantes)) OVER (PARTITION BY c.id_carrera) AS vacantes_carrera,
    CAST(100.0 * SUM(o.vacantes)
         / SUM(SUM(o.vacantes)) OVER (PARTITION BY c.id_carrera)
         AS DECIMAL(5,1)) AS porcentaje_de_la_carrera
FROM Carrera c
INNER JOIN Oferta_Carrera oc ON oc.id_carrera = c.id_carrera
INNER JOIN Oferta o ON o.id_oferta = oc.id_oferta
WHERE o.estado = 'PUBLICADA'
GROUP BY c.id_carrera, c.nombre, oc.pertinencia
ORDER BY c.nombre,
    CASE oc.pertinencia WHEN 'ALTA' THEN 1 WHEN 'MEDIA' THEN 2 ELSE 3 END;

-- 17. Oferta más demandada de cada carrera
WITH demanda AS (
    SELECT
        oc.id_carrera,
        o.id_oferta,
        o.titulo,
        oc.pertinencia,
        COUNT(po.id_postulacion) AS postulaciones,
        ROW_NUMBER() OVER (
            PARTITION BY oc.id_carrera
            ORDER BY COUNT(po.id_postulacion) DESC, o.id_oferta
        ) AS orden
    FROM Oferta_Carrera oc
    INNER JOIN Oferta o ON o.id_oferta = oc.id_oferta
    LEFT JOIN Postulacion po
        ON po.id_oferta = oc.id_oferta AND po.id_carrera = oc.id_carrera
    GROUP BY oc.id_carrera, o.id_oferta, o.titulo, oc.pertinencia
)
SELECT
    c.nombre AS carrera,
    d.titulo AS oferta_mas_demandada,
    d.pertinencia,
    d.postulaciones
FROM demanda d
INNER JOIN Carrera c ON c.id_carrera = d.id_carrera
WHERE d.orden = 1
ORDER BY d.postulaciones DESC, c.nombre;

-- 18. Tiempo promedio entre estados de postulación
WITH h AS (
    SELECT
        estado_anterior,
        estado_nuevo,
        fecha_cambio,
        LAG(fecha_cambio) OVER (
            PARTITION BY id_postulacion
            ORDER BY fecha_cambio, id_historial
        ) AS fecha_previa
    FROM Postulacion_Estado_Historial
)
SELECT
    estado_anterior,
    estado_nuevo,
    COUNT(*) AS transiciones,
    CAST(AVG(CAST(DATEDIFF(HOUR, fecha_previa, fecha_cambio) AS DECIMAL(10,2))) / 24.0
         AS DECIMAL(8,2)) AS dias_promedio
FROM h
WHERE fecha_previa IS NOT NULL
GROUP BY estado_anterior, estado_nuevo
ORDER BY dias_promedio DESC;

-- 19. Tiempo promedio entre estados de práctica
WITH h AS (
    SELECT
        estado_anterior,
        estado_nuevo,
        fecha_cambio,
        LAG(fecha_cambio) OVER (
            PARTITION BY id_practica
            ORDER BY fecha_cambio, id_historial
        ) AS fecha_previa
    FROM Historial_Practica
)
SELECT
    estado_anterior,
    estado_nuevo,
    COUNT(*) AS transiciones,
    CAST(AVG(CAST(DATEDIFF(HOUR, fecha_previa, fecha_cambio) AS DECIMAL(10,2))) / 24.0
         AS DECIMAL(8,2)) AS dias_promedio
FROM h
WHERE fecha_previa IS NOT NULL
GROUP BY estado_anterior, estado_nuevo
ORDER BY dias_promedio DESC;

-- 20. Prácticas en curso con revisión vencida
WITH ultimo AS (
    SELECT
        s.*,
        ROW_NUMBER() OVER (
            PARTITION BY s.id_practica
            ORDER BY s.fecha DESC, s.id_seguimiento DESC
        ) AS orden
    FROM Seguimiento s
)
SELECT
    pr.id_practica,
    e.legajo,
    e.nombre,
    e.apellido,
    em.razon_social AS empresa,
    u.estado_seguimiento,
    u.proxima_revision,
    DATEDIFF(DAY, u.proxima_revision, CAST(GETDATE() AS date)) AS dias_de_atraso
FROM ultimo u
INNER JOIN Practica pr ON pr.id_practica = u.id_practica
INNER JOIN Postulacion po ON po.id_postulacion = pr.id_postulacion
INNER JOIN Estudiante e ON e.id_estudiante = po.id_estudiante
INNER JOIN Oferta o ON o.id_oferta = po.id_oferta
INNER JOIN Empresa em ON em.id_empresa = o.id_empresa
WHERE u.orden = 1
  AND pr.estado = 'EN_CURSO'
  AND u.proxima_revision < CAST(GETDATE() AS date)
ORDER BY dias_de_atraso DESC;
