/* ================================================================
   NexoAcademico - 04_pruebas_integridad.sql
   ================================================================ */

USE NexoAcademico;
GO

SET NOCOUNT ON;
GO

/* ----------------------------------------------------------------
   1. TIPO DE DATO
   ---------------------------------------------------------------- */

-- Prueba 1: texto en un campo numérico
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE Estudiante_Competencia SET nivel_declarado = 'abc'
    WHERE id_estudiante = 1 AND id_competencia = 1;
    PRINT 'FALLA - Prueba 1: se aceptó el texto abc como nivel';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 1: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Prueba 2: texto en un campo decimal
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE Evaluacion SET puntaje_desempeno = 'alto' WHERE id_evaluacion = 2;
    PRINT 'FALLA - Prueba 2: se aceptó texto en un puntaje';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 2: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Prueba 3: texto que no es una fecha
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE Oferta SET fecha_cierre = 'no-es-una-fecha' WHERE id_oferta = 1;
    PRINT 'FALLA - Prueba 3: se aceptó un texto como fecha';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 3: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Prueba 4: número demasiado grande para DECIMAL(3,1)
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE Evaluacion SET puntaje_desempeno = 100 WHERE id_evaluacion = 2;
    PRINT 'FALLA - Prueba 4: se aceptó el puntaje 100';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 4: ' + ERROR_MESSAGE();
END CATCH;
GO

/* ----------------------------------------------------------------
   2. RANGO Y COHERENCIA (restricciones CHECK)
   ---------------------------------------------------------------- */

-- Prueba 5: nivel_declarado fuera de rango
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO Estudiante_Competencia (id_estudiante, id_competencia, nivel_declarado)
    VALUES (1, 5, 4);
    PRINT 'FALLA - Prueba 5: se aceptó un nivel 4';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 5: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Prueba 6: nivel_requerido fuera de rango
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE Oferta_Competencia SET nivel_requerido = 4
    WHERE id_oferta = 1 AND id_competencia = 1;
    PRINT 'FALLA - Prueba 6: se aceptó un nivel_requerido 4';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 6: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Prueba 7: puntaje_desempeno fuera de rango
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE Evaluacion SET puntaje_desempeno = 6 WHERE id_evaluacion = 2;
    PRINT 'FALLA - Prueba 7: se aceptó un puntaje 6';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 7: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Prueba 8: horas_semanales fuera de rango
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE Practica SET horas_semanales = 60 WHERE id_practica = 1;
    PRINT 'FALLA - Prueba 8: se aceptaron 60 horas semanales';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 8: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Prueba 9: vacantes igual a 0
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE Oferta SET vacantes = 0 WHERE id_oferta = 1;
    PRINT 'FALLA - Prueba 9: se aceptaron 0 vacantes';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 9: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Prueba 10: anio_ingreso fuera de rango
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE Estudiante_Carrera SET anio_ingreso = 1800
    WHERE id_estudiante = 1 AND id_carrera = 1;
    PRINT 'FALLA - Prueba 10: se aceptó el año 1800';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 10: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Prueba 11: práctica FINALIZADA sin fecha_fin_real
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE Practica SET estado = 'FINALIZADA' WHERE id_practica = 1;
    PRINT 'FALLA - Prueba 11: se aceptó una práctica FINALIZADA sin fecha de fin';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 11: ' + ERROR_MESSAGE();
END CATCH;
GO

/* ----------------------------------------------------------------
   3. DOMINIO (valores permitidos)
   ---------------------------------------------------------------- */

-- Prueba 12: estado de postulación inexistente
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE Postulacion SET estado = 'INEXISTENTE' WHERE id_postulacion = 1;
    PRINT 'FALLA - Prueba 12: se aceptó un estado inexistente';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 12: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Prueba 13: estado de oferta inexistente
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE Oferta SET estado = 'INEXISTENTE' WHERE id_oferta = 1;
    PRINT 'FALLA - Prueba 13: se aceptó un estado inexistente';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 13: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Prueba 14: pertinencia fuera de ALTA, MEDIA o BAJA
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE Oferta_Carrera SET pertinencia = 'X'
    WHERE id_oferta = 1 AND id_carrera = 1;
    PRINT 'FALLA - Prueba 14: se aceptó la pertinencia X';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 14: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Prueba 15: origen de postulación inválido
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE Postulacion SET origen = 'X' WHERE id_postulacion = 1;
    PRINT 'FALLA - Prueba 15: se aceptó el origen X';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 15: ' + ERROR_MESSAGE();
END CATCH;
GO

/* ----------------------------------------------------------------
   4. NULL EN COLUMNAS OBLIGATORIAS (NOT NULL)
   ---------------------------------------------------------------- */

-- Prueba 16: título de oferta en NULL
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE Oferta SET titulo = NULL WHERE id_oferta = 1;
    PRINT 'FALLA - Prueba 16: se aceptó un título NULL';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 16: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Prueba 17: nombre de estudiante en NULL
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE Estudiante SET nombre = NULL WHERE id_estudiante = 1;
    PRINT 'FALLA - Prueba 17: se aceptó un nombre NULL';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 17: ' + ERROR_MESSAGE();
END CATCH;
GO

/* ----------------------------------------------------------------
   5. UNICIDAD (UNIQUE y PRIMARY KEY)
   ---------------------------------------------------------------- */

-- Prueba 18: legajo repetido
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO Estudiante (legajo, nombre, apellido, email)
    VALUES ('10001', 'Prueba', 'Repetido', 'prueba.repetido@ejemplo.edu');
    PRINT 'FALLA - Prueba 18: se aceptó un legajo repetido';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 18: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Prueba 19: postulación repetida del mismo estudiante a la misma oferta
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO Postulacion (id_estudiante, id_oferta, id_carrera, estado, origen)
    VALUES (1, 1, 1, 'RECIBIDA', 'CV');
    PRINT 'FALLA - Prueba 19: se aceptó una postulación repetida';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 19: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Prueba 20: clave primaria repetida en Estudiante_Carrera
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO Estudiante_Carrera (id_estudiante, id_carrera, anio_ingreso, estado)
    VALUES (1, 1, 2024, 'ACTIVO');
    PRINT 'FALLA - Prueba 20: se aceptó una clave primaria repetida';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 20: ' + ERROR_MESSAGE();
END CATCH;
GO

/* ----------------------------------------------------------------
   6. CLAVES FORÁNEAS
   ---------------------------------------------------------------- */

-- Prueba 21: estudiante inexistente
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO Estudiante_Competencia (id_estudiante, id_competencia, nivel_declarado)
    VALUES (9999, 1, 1);
    PRINT 'FALLA - Prueba 21: se aceptó un estudiante inexistente';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 21: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Prueba 22: convenio de otra empresa en una oferta
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE Oferta SET id_convenio = 2 WHERE id_oferta = 1;
    PRINT 'FALLA - Prueba 22: se aceptó el convenio de otra empresa';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 22: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Prueba 23: postulación a una carrera que el estudiante no cursa
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO Postulacion (id_estudiante, id_oferta, id_carrera, estado, origen)
    VALUES (1, 3, 3, 'RECIBIDA', 'CV');
    PRINT 'FALLA - Prueba 23: se aceptó una carrera que el estudiante no cursa';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'OK - Prueba 23: ' + ERROR_MESSAGE();
END CATCH;
GO

/* ----------------------------------------------------------------
   7. CASOS FELICES (deben funcionar)
   ---------------------------------------------------------------- */

-- Prueba 24: registrar una postulación válida
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC usp_RegistrarPostulacion @id_estudiante = 4, @id_oferta = 10, @id_carrera = 5,
        @origen = 'PORTAL', @observaciones = 'Prueba';
    IF EXISTS (
    SELECT 1 FROM Postulacion WHERE id_estudiante = 4 AND id_oferta = 10 AND estado = 'RECIBIDA'
    )
        PRINT 'OK - Prueba 24: registrar una postulación válida';
    ELSE
        PRINT 'FALLA - Prueba 24: la postulación no quedó registrada';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FALLA - Prueba 24: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Prueba 25: transición legal RECIBIDA -> EN_REVISION
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC usp_CambiarEstadoPostulacion @id_postulacion = 16, @estado_nuevo = 'EN_REVISION', @motivo = 'Prueba';
    IF EXISTS (
    SELECT 1 FROM Postulacion WHERE id_postulacion = 16 AND estado = 'EN_REVISION'
    )
        PRINT 'OK - Prueba 25: transición legal RECIBIDA -> EN_REVISION';
    ELSE
        PRINT 'FALLA - Prueba 25: la postulación no pasó a EN_REVISION';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FALLA - Prueba 25: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Prueba 26: cerrar una práctica que tiene las evaluaciones FINAL
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO Evaluacion (id_practica, tipo_evaluador, instancia, resultado)
    VALUES (1, 'ESTUDIANTE', 'FINAL', 'SATISFACTORIA'),
           (1, 'EMPRESA', 'FINAL', 'SATISFACTORIA');
    EXEC usp_CerrarPractica @id_practica = 1, @fecha_fin_real = '2027-01-15', @motivo_cierre = 'Prueba';
    IF EXISTS (
    SELECT 1 FROM Practica WHERE id_practica = 1 AND estado = 'FINALIZADA'
    )
        PRINT 'OK - Prueba 26: cerrar una práctica que tiene las evaluaciones FINAL';
    ELSE
        PRINT 'FALLA - Prueba 26: la práctica no quedó FINALIZADA';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FALLA - Prueba 26: ' + ERROR_MESSAGE();
END CATCH;
GO
