-- DECISIONES:

--COMENTARIOS : EN LA VIEW 1 (TOP 3 CATEGORIAS/TURNOS SOLICITADOS), AL ESTAR EMPATADOS EN EL PRIMER PUESTO CON 90 INSCRIPCIONES DEVUELVE 4 REGISTROS EN LUGAR DE 3
--              CREO QUE ESTA BIEN, DEBERIA CHEQUEARLO MEJOR
USE [GD2C2025]
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'BASADOS_EN_DATOS')
BEGIN
    EXEC ('CREATE SCHEMA BASADOS_EN_DATOS')
END
GO

--========================================== DROP PROCEDURES ===================================================

DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.BI_Eliminar_Procedures

GO
CREATE PROCEDURE BASADOS_EN_DATOS.BI_Eliminar_Procedures
AS
BEGIN
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.BI_Migrar_Dim_Tiempo;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.BI_Migrar_Dim_Sede;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.BI_Migrar_Dim_Categoria;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.BI_Migrar_Dim_Turno;

    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.BI_Migrar_Hecho_Inscripcion;
END
GO

EXEC BASADOS_EN_DATOS.BI_Eliminar_Procedures

--========================================== DROP TABLES =======================================================

GO
    -- DROP HECHOS
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.BI_Hecho_Inscripcion;

    -- DROP DIMENSIONES
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.BI_Dim_Tiempo;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.BI_Dim_Sede;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.BI_Dim_Categoria;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.BI_Dim_Turno;

GO

--========================================== DROP VISTAS ===================================================

DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.BI_Borrar_Vistas

GO
CREATE PROCEDURE BASADOS_EN_DATOS.BI_Borrar_Vistas
AS
BEGIN
    DROP VIEW IF EXISTS BASADOS_EN_DATOS.BI_CategoriasTurnos_Solicitados;
    DROP VIEW IF EXISTS BASADOS_EN_DATOS.BI_TasaRechazo_Inscripciones;
END
GO

EXEC BASADOS_EN_DATOS.BI_Borrar_Vistas

-- ######################################################################
-- #                      TABLAS DIMENSIONES                            #
-- ######################################################################

-- Tabla: dimension tiempo
CREATE TABLE BASADOS_EN_DATOS.BI_Dim_Tiempo(
    id_tiempo INT IDENTITY(1,1) PRIMARY KEY,
    anio INT,
    cuatrimestre INT,
    mes INT
);

-- Tabla: dimension sede
CREATE TABLE BASADOS_EN_DATOS.BI_Dim_Sede(
    id_sede INT PRIMARY KEY,
    nombre NVARCHAR(255) NOT NULL,
    localidad NVARCHAR(255) NOT NULL,
    provincia NVARCHAR(255) NOT NULL,
);

-- Tabla: dimension categoria
CREATE TABLE BASADOS_EN_DATOS.BI_Dim_Categoria(
    id_categoria INT PRIMARY KEY,
    categoria NVARCHAR(100) NOT NULL
);

-- Tabla: dimension turno
CREATE TABLE BASADOS_EN_DATOS.BI_Dim_Turno(
    id_turno INT PRIMARY KEY,
    turno NVARCHAR(50) NOT NULL
);

-- Tabla: dimension rango etario alumno
CREATE TABLE BASADOS_EN_DATOS.BI_Dim_Rango_Etario_Alumno(
    id_rango_etario_alumno INT IDENTITY(1,1) PRIMARY KEY,
    descripcion CHAR(25)
)

-- Tabla: dimension rango etario alumno
CREATE TABLE BASADOS_EN_DATOS.BI_Dim_Rango_Etario_Profesor(
    id_rango_etario_profesor INT IDENTITY(1,1) PRIMARY KEY,
    descripcion CHAR(25)
)


-- ######################################################################
-- #                      TABLAS HECHOS                                 #
-- ######################################################################

-- Tabla: Hechos Inscripcion 
CREATE TABLE BASADOS_EN_DATOS.BI_Hecho_Inscripcion(
    id_inscripcion INT IDENTITY(1,1) PRIMARY KEY,
    id_tiempo INT,
    id_sede INT,
    id_categoria INT,
    id_turno INT,
    estado NVARCHAR(20),
    cantidad_inscriptos INT,

    CONSTRAINT FK_Inscripcion_DimTiempo FOREIGN KEY (id_tiempo) REFERENCES BASADOS_EN_DATOS.BI_Dim_Tiempo(id_tiempo),
    CONSTRAINT FK_Inscripcion_DimSede FOREIGN KEY (id_sede) REFERENCES BASADOS_EN_DATOS.BI_Dim_Sede(id_sede),
    CONSTRAINT FK_Inscripcion_DimCategoria FOREIGN KEY (id_categoria) REFERENCES BASADOS_EN_DATOS.BI_Dim_Categoria(id_categoria),
    CONSTRAINT FK_Inscripcion_DimTurno FOREIGN KEY (id_turno) REFERENCES BASADOS_EN_DATOS.BI_Dim_Turno(id_turno)
);

-- Tabla: Hechos Cursada
CREATE TABLE BASADOS_EN_DATOS.BI_Hecho_Cursada(
    id_cursada INT IDENTITY(1,1) PRIMARY KEY,
    id_tiempo INT,
    id_sede INT ,
    id_rango_etario_alumno INT,
    id_categoria_curso INT,
    id_turno_curso INT,
    nota_promedio_modulos FLOAT,
    nota_tp INT,
    aprobado INT
    
    CONSTRAINT FK_Cursada_Dim_Tiempo FOREIGN KEY(id_tiempo) REFERENCES BASADOS_EN_DATOS.BI_Dim_Tiempo(id_tiempo),
    CONSTRAINT FK_Cursada_Dim_Sede FOREIGN KEY(id_sede) REFERENCES BASADOS_EN_DATOS.BI_Dim_Sede(id_sede),
    CONSTRAINT FK_Cursada_Dim_Rango_Etario_Alumno FOREIGN KEY(id_rango_etario_alumno) REFERENCES BASADOS_EN_DATOS.BI_Dim_Rango_Etario_Alumno(id_rango_etario_alumno),
    CONSTRAINT FK_Cursada_Dim_Categoria_Curso FOREIGN KEY(id_categoria_curso) REFERENCES BASADOS_EN_DATOS.BI_Dim_Categoria(id_categoria),
    CONSTRAINT FK_Cursada_Dim_Turno_Curso FOREIGN KEY(id_turno_curso) REFERENCES BASADOS_EN_DATOS.BI_Dim_Turno(id_turno)
)

CREATE TABLE BASADOS_EN_DATOS.BI_Hechos_Final(
    id_final INT IDENTITY(1,1) PRIMARY KEY,
    id_tiempo INT,
    id_sede INT,
    id_rango_etario_profesor INT,
    id_rango_etario_alumno INT,
    nota INT,
    presente INT

    CONSTRAINT FK_Final_Dim_Tiempo FOREIGN KEY(id_tiempo) REFERENCES BASADOS_EN_DATOS.BI_Dim_Tiempo(id_tiempo),
    CONSTRAINT FK_Final_Dim_Sede FOREIGN KEY(id_sede) REFERENCES BASADOS_EN_DATOS.BI_Dim_Sede(id_sede),
    CONSTRAINT FK_Final_Dim_Rango_Etario_Alumno FOREIGN KEY(id_rango_etario_alumno) REFERENCES BASADOS_EN_DATOS.BI_Dim_Rango_Etario_Alumno(id_rango_etario_alumno),
    CONSTRAINT FK_Final_Dim_Rango_Etario_Profesor FOREIGN KEY(id_rango_etario_profesor) REFERENCES BASADOS_EN_DATOS.BI_Dim_Rango_Etario_Profesor(id_rango_etario_profesor)
)

-- ######################################################################
-- #                      CARGA DE TABLAS                               #
-- ######################################################################

--========================================== SP DIMENSIONES ==================================================

-- SP Dim Tiempo:
GO
CREATE PROCEDURE BASADOS_EN_DATOS.BI_Migrar_Dim_Tiempo
AS
BEGIN
    INSERT INTO BASADOS_EN_DATOS.BI_Dim_Tiempo (anio, cuatrimestre, mes)
    SELECT DISTINCT
        YEAR(fecha_inscripcion),
        CASE
            WHEN MONTH(fecha_inscripcion) BETWEEN 1 AND 4 THEN 1
            WHEN MONTH(fecha_inscripcion) BETWEEN 5 AND 8 THEN 2
            ELSE 3
        END AS cuatrimestre,
        MONTH(fecha_inscripcion)
    FROM BASADOS_EN_DATOS.Inscripcion;
END
GO

-- SP Dim Sede
GO
CREATE PROCEDURE BASADOS_EN_DATOS.BI_Migrar_Dim_Sede
AS
BEGIN
    INSERT INTO BASADOS_EN_DATOS.BI_Dim_Sede (id_sede, nombre, localidad, provincia)
    SELECT
        s.id_sede,
        s.nombre,
        l.localidad,
        p.provincia
    FROM BASADOS_EN_DATOS.Sede s
    JOIN BASADOS_EN_DATOS.Localidad l ON s.id_localidad = l.id_localidad
    JOIN BASADOS_EN_DATOS.Provincia p ON l.id_provincia = p.id_provincia;
END
GO

-- SP Dim Categoria
GO
CREATE PROCEDURE BASADOS_EN_DATOS.BI_Migrar_Dim_Categoria
AS
BEGIN
    INSERT INTO BASADOS_EN_DATOS.BI_Dim_Categoria (id_categoria, categoria)
    SELECT id_categoria, categoria
    FROM BASADOS_EN_DATOS.Categoria;
END
GO


-- SP Dim Turno
GO
CREATE PROCEDURE BASADOS_EN_DATOS.BI_Migrar_Dim_Turno
AS
BEGIN
    INSERT INTO BASADOS_EN_DATOS.BI_Dim_Turno (id_turno, turno)
    SELECT id_turno, turno
    FROM BASADOS_EN_DATOS.Turno;
END
GO

-- SP Dim Rango Etario Alumno
GO
CREATE OR ALTER PROCEDURE BASADOS_EN_DATOS.BI_Rango_Etario_Alumno
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM BASADOS_EN_DATOS.BI_Dim_Rango_Etario_Alumno;

    INSERT INTO BASADOS_EN_DATOS.BI_Dim_Rango_Etario_Alumno (descripcion)
    VALUES 
        ('<25'),
        ('25-35'),
        ('35-50'),
        ('>50');
END;
GO

-- SP Dim Rango Etario Profesor
GO
CREATE OR ALTER PROCEDURE BASADOS_EN_DATOS.BI_Rango_Etario_Profesor
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM BASADOS_EN_DATOS.BI_Dim_Rango_Etario_Profesor;

    INSERT INTO BASADOS_EN_DATOS.BI_Dim_Rango_Etario_Profesor(descripcion)
    VALUES 
        ('25-35'),
        ('35-50'),
        ('>50');
END;
GO

-- ============================================= MIGRACION DIMENSIONES ===========================================================

DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.BI_Migrar_Dimensiones
GO
CREATE PROCEDURE BASADOS_EN_DATOS.BI_Migrar_Dimensiones
AS
BEGIN
    EXEC BASADOS_EN_DATOS.BI_Migrar_Dim_Tiempo;
    EXEC BASADOS_EN_DATOS.BI_Migrar_Dim_Sede;
    EXEC BASADOS_EN_DATOS.BI_Migrar_Dim_Categoria;
    EXEC BASADOS_EN_DATOS.BI_Migrar_Dim_Turno;
END
GO

EXEC BASADOS_EN_DATOS.BI_Migrar_Dimensiones

--========================================== SP HECHOS =======================================================

-- SP Hechos Inscripcion
GO
CREATE PROCEDURE BASADOS_EN_DATOS.BI_Migrar_Hecho_Inscripcion
AS
BEGIN
    INSERT INTO BASADOS_EN_DATOS.BI_Hecho_Inscripcion (
        id_tiempo, id_sede, id_turno, id_categoria, estado, cantidad_inscriptos
    )
    SELECT
        t.id_tiempo,
        c.id_sede,
        c.id_turno,
        c.id_categoria,
        i.estado,
        COUNT(*) AS cantidad_inscriptos
    FROM BASADOS_EN_DATOS.Inscripcion i
    JOIN BASADOS_EN_DATOS.Curso c ON i.codigo_curso = c.codigo_curso
    JOIN BASADOS_EN_DATOS.BI_Dim_Tiempo t
        ON YEAR(i.fecha_inscripcion) = t.anio AND MONTH(i.fecha_inscripcion) = t.mes
    GROUP BY t.id_tiempo, c.id_sede, c.id_turno, c.id_categoria, i.estado;
END
GO

-- SP Hechos Cursada
GO
CREATE OR ALTER PROCEDURE BASADOS_EN_DATOS.BI_Migrar_Hecho_Cursada
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.BI_Hecho_Cursada (
        id_tiempo,
        id_sede,
        id_rango_etario_alumno,
        id_categoria_curso,
        id_turno_curso,
        nota_promedio_modulos,
        nota_tp,
        aprobado
    )
    SELECT
        --Tiempo
        T.id_tiempo,
        --Sede
        C.id_sede,
        --Rango etario predominante en la cursada
        (
            SELECT TOP 1
                CASE 
                    WHEN DATEDIFF(YEAR, A2.fecha_nacimiento, GETDATE()) < 25 THEN 1
                    WHEN DATEDIFF(YEAR, A2.fecha_nacimiento, GETDATE()) BETWEEN 25 AND 35 THEN 2
                    WHEN DATEDIFF(YEAR, A2.fecha_nacimiento, GETDATE()) BETWEEN 36 AND 50 THEN 3
                    ELSE 4
                END
            FROM BASADOS_EN_DATOS.Inscripcion I2
            JOIN BASADOS_EN_DATOS.Alumno A2 ON A2.legajo = I2.legajo
            WHERE I2.codigo_curso = C.codigo_curso
            GROUP BY 
                CASE 
                    WHEN DATEDIFF(YEAR, A2.fecha_nacimiento, GETDATE()) < 25 THEN 1
                    WHEN DATEDIFF(YEAR, A2.fecha_nacimiento, GETDATE()) BETWEEN 25 AND 35 THEN 2
                    WHEN DATEDIFF(YEAR, A2.fecha_nacimiento, GETDATE()) BETWEEN 36 AND 50 THEN 3
                    ELSE 4
                END
            ORDER BY COUNT(*) DESC
        ) AS id_rango_etario_alumno,
        --Categoria del curso
        C.id_categoria AS id_categoria_curso,
        --Turno del curso
        C.id_turno AS id_turno_curso,
        --Nota promedio de los cursos
        AVG(EA.nota) AS nota_promedio_modulos,
        --Nota promedio de los tp
        AVG(TP.nota) AS nota_tp,
        --Promedio de aprobacion de la cursada
        CAST(
            SUM(CASE 
                    WHEN EA.nota >= 4 
                         AND TP.nota >= 4 
                    THEN 1 ELSE 0 END) * 100.0 / 
            NULLIF(COUNT(DISTINCT A.legajo), 0)
        AS DECIMAL(5,2)) AS aprobado
    FROM BASADOS_EN_DATOS.Curso C
    JOIN BASADOS_EN_DATOS.Inscripcion I 
        ON I.codigo_curso = C.codigo_curso
    JOIN BASADOS_EN_DATOS.Alumno A 
        ON A.legajo = I.legajo
    JOIN BASADOS_EN_DATOS.Evaluacion_Alumno EA 
        ON EA.legajo = A.legajo
    JOIN BASADOS_EN_DATOS.Evaluacion E 
        ON EA.id_evaluacion = E.id_evaluacion
    JOIN BASADOS_EN_DATOS.Curso_X_Modulo CM 
        ON E.id_curso_modulo = CM.id_curso_x_modulo 
        AND CM.codigo_curso = C.codigo_curso
    LEFT JOIN BASADOS_EN_DATOS.Tp_X_Alumno TPA 
        ON TPA.legajo = A.legajo
    LEFT JOIN BASADOS_EN_DATOS.Tp TP 
        ON TP.tp_id = TPA.id_tp 
        AND TP.codigo_curso = C.codigo_curso
    JOIN BASADOS_EN_DATOS.BI_Dim_Tiempo T 
        ON YEAR(C.fecha_inicio) = T.anio 
       AND MONTH(C.fecha_inicio) = T.mes
    WHERE EA.nota IS NOT NULL
    GROUP BY 
        T.id_tiempo, 
        C.id_sede, 
        C.id_categoria, 
        C.id_turno, 
        C.codigo_curso;
END;
GO

--SP Hechos Final
GO
CREATE OR ALTER PROCEDURE BASADOS_EN_DATOS.BI_Migrar_Hecho_Final
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO BASADOS_EN_DATOS.BI_Hechos_Final (
        id_tiempo,
        id_sede,
        id_rango_etario_profesor,
        id_rango_etario_alumno,
        nota,
        presente
    )
    SELECT
        --Tiempo del final
        T.id_tiempo,

        --Sede
        C.id_sede,

        --Rango etario predominante de PROFESOR
        (
            SELECT TOP 1
                CASE 
                    WHEN DATEDIFF(YEAR, P.fecha_nacimiento, GETDATE()) BETWEEN 25 AND 35 THEN 1
                    WHEN DATEDIFF(YEAR, P.fecha_nacimiento, GETDATE()) BETWEEN 36 AND 50 THEN 2
                    ELSE 3
                END
            FROM BASADOS_EN_DATOS.Profesor P
            JOIN BASADOS_EN_DATOS.Curso C ON C.id_profesor = P.id_profesor
            WHERE C.codigo_curso = C.codigo_curso
            GROUP BY 
                CASE 
                    WHEN DATEDIFF(YEAR, P.fecha_nacimiento, GETDATE()) BETWEEN 25 AND 35 THEN 1
                    WHEN DATEDIFF(YEAR, P.fecha_nacimiento, GETDATE()) BETWEEN 36 AND 50 THEN 2
                    ELSE 3
                END
            ORDER BY COUNT(*) DESC
        ) AS id_rango_etario_profesor,

        --Rango etario predominante de ALUMNO
        (
            SELECT TOP 1
                CASE 
                    WHEN DATEDIFF(YEAR, A2.fecha_nacimiento, GETDATE()) < 25 THEN 1
                    WHEN DATEDIFF(YEAR, A2.fecha_nacimiento, GETDATE()) BETWEEN 25 AND 35 THEN 2
                    WHEN DATEDIFF(YEAR, A2.fecha_nacimiento, GETDATE()) BETWEEN 36 AND 50 THEN 3
                    ELSE 4
                END
            FROM BASADOS_EN_DATOS.Evaluacion_Final EF2
            JOIN BASADOS_EN_DATOS.Final F2 ON F2.id_final = EF2.id_final
            JOIN BASADOS_EN_DATOS.Alumno A2 ON A2.legajo = EF2.legajo
            WHERE F2.codigo_curso = C.codigo_curso
            GROUP BY 
                CASE 
                    WHEN DATEDIFF(YEAR, A2.fecha_nacimiento, GETDATE()) < 25 THEN 1
                    WHEN DATEDIFF(YEAR, A2.fecha_nacimiento, GETDATE()) BETWEEN 25 AND 35 THEN 2
                    WHEN DATEDIFF(YEAR, A2.fecha_nacimiento, GETDATE()) BETWEEN 36 AND 50 THEN 3
                    ELSE 4
                END
            ORDER BY COUNT(*) DESC
        ) AS id_rango_etario_alumno,

        --Nota promedio del final
        AVG(EF.nota) AS nota,

        --Porcentaje de presentes
        CAST(
            SUM(CASE WHEN EF.presente = 1 THEN 1 ELSE 0 END) * 100.0 /
            NULLIF(COUNT(*), 0)
        AS DECIMAL(5,2)) AS presente

    FROM BASADOS_EN_DATOS.Final F
    JOIN BASADOS_EN_DATOS.Evaluacion_Final EF ON EF.id_final = F.id_final
    JOIN BASADOS_EN_DATOS.Curso C ON C.codigo_curso = F.codigo_curso
    JOIN BASADOS_EN_DATOS.BI_Dim_Tiempo T 
        ON YEAR(F.fecha) = T.anio AND MONTH(F.fecha) = T.mes
    WHERE EF.nota IS NOT NULL
    GROUP BY 
        T.id_tiempo, 
        C.id_sede, 
        C.codigo_curso;
END;
GO


-- ============================================= MIGRACION HECHOS ===========================================================

DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.BI_Migrar_Hechos
GO
CREATE PROCEDURE BASADOS_EN_DATOS.BI_Migrar_Hechos
AS
BEGIN
    EXEC BASADOS_EN_DATOS.BI_Migrar_Hecho_Inscripcion
END
GO

EXEC BASADOS_EN_DATOS.BI_Migrar_Hechos

-- ######################################################################
-- #                        VIEWS                                       #
-- ######################################################################

-- VIEW 1: CATEGORIAS Y TURNOS MAS SOLICITADOS

GO
CREATE VIEW BASADOS_EN_DATOS.BI_CategoriasTurnos_Solicitados AS
SELECT TOP 3 WITH TIES
    cat.categoria,
    tur.turno,
    sede.nombre AS sede,
    tiempo.anio,
    SUM(h.cantidad_inscriptos) AS total_inscriptos
FROM BASADOS_EN_DATOS.BI_Hecho_Inscripcion h
JOIN BASADOS_EN_DATOS.BI_Dim_Categoria cat ON h.id_categoria = cat.id_categoria
JOIN BASADOS_EN_DATOS.BI_Dim_Turno tur ON h.id_turno = tur.id_turno
JOIN BASADOS_EN_DATOS.BI_Dim_Sede sede ON h.id_sede = sede.id_sede
JOIN BASADOS_EN_DATOS.BI_Dim_Tiempo tiempo ON h.id_tiempo = tiempo.id_tiempo
WHERE h.estado = 'Confirmada'
GROUP BY cat.categoria, tur.turno, sede.nombre, tiempo.anio
ORDER BY total_inscriptos DESC;
GO

-- VIEW 2: TASA DE RECHAZO DE INSCRIPCIONES

GO
CREATE VIEW BASADOS_EN_DATOS.BI_TasaRechazo_Inscripciones AS
SELECT
    sede.nombre AS sede,
    tiempo.anio,
    tiempo.mes,
    CAST(SUM(CASE WHEN h.estado = 'Rechazada' THEN h.cantidad_inscriptos ELSE 0 END) * 100.0 /
         NULLIF(SUM(h.cantidad_inscriptos), 0) AS DECIMAL(5,2)) AS tasa_rechazo
FROM BASADOS_EN_DATOS.BI_Hecho_Inscripcion h
JOIN BASADOS_EN_DATOS.BI_Dim_Sede sede ON h.id_sede = sede.id_sede
JOIN BASADOS_EN_DATOS.BI_Dim_Tiempo tiempo ON h.id_tiempo = tiempo.id_tiempo
GROUP BY sede.nombre, tiempo.anio, tiempo.mes;
GO

-- VIEW 3: Desempenio cursada por sede
GO
CREATE OR ALTER VIEW BASADOS_EN_DATOS.BI_DesempenioCursada_PorSede AS
SELECT 
    S.nombre AS sede,
    T.anio AS anio,
    CAST(
        SUM(CASE 
                WHEN H.nota_promedio_modulos >= 4 AND H.nota_tp >= 4 THEN 1 ELSE 0 
            END) * 100.0 /
        NULLIF(COUNT(*), 0)
    AS DECIMAL(5,2)) AS porcentaje_aprobacion
FROM BASADOS_EN_DATOS.BI_Hecho_Cursada H
JOIN BASADOS_EN_DATOS.BI_Dim_Sede S 
    ON H.id_sede = S.id_sede
JOIN BASADOS_EN_DATOS.BI_Dim_Tiempo T 
    ON H.id_tiempo = T.id_tiempo
GROUP BY 
    S.nombre, 
    T.anio;
GO

-- VIEW 4: Tiempo promedio final
GO
CREATE OR ALTER VIEW BASADOS_EN_DATOS.BI_TiempoPromedio_FinalizacionCurso AS
SELECT 
    CAT.categoria AS categoria_curso,
    YEAR(C.fecha_inicio) AS anio_inicio,
    AVG(DATEDIFF(DAY, C.fecha_inicio, F.fecha)) AS promedio_dias_finalizacion
FROM BASADOS_EN_DATOS.Curso C
JOIN BASADOS_EN_DATOS.Categoria CAT 
    ON C.id_categoria = CAT.id_categoria
JOIN BASADOS_EN_DATOS.Final F 
    ON F.codigo_curso = C.codigo_curso
JOIN BASADOS_EN_DATOS.Evaluacion_Final EF 
    ON EF.id_final = F.id_final
WHERE EF.nota >= 4   -- Solo los alumnos que aprobaron el final
GROUP BY 
    CAT.categoria, 
    YEAR(C.fecha_inicio);
GO

-- VIEW 5: Nota promedio finales
GO
CREATE VIEW BASADOS_EN_DATOS.BI_NotaPromedio_Final AS
SELECT 
    t.cuatrimestre AS semestre,
    ra.descripcion AS rango_etario,
    cc.categoria AS categoria_curso,
    AVG(f.nota) AS nota_promedio_final
    FROM BASADOS_EN_DATOS.BI_Hechos_Final f
    JOIN BASADOS_EN_DATOS.BI_Dim_Tiempo t ON f.id_tiempo = t.id_tiempo
    JOIN BASADOS_EN_DATOS.BI_Dim_Rango_Etario_Alumno ra ON f.id_rango_etario_alumno = ra.id_rango_etario_alumno
    JOIN BASADOS_EN_DATOS.BI_Dim_Categoria cc ON f.id_categoria = cc.id_categoria
    GROUP BY t.cuatrimestre,ra.descripcion,cc.categoria;
GO

-- VIEW 6: Tasa de ausentismo a finales por semestre por sede
GO
CREATE OR ALTER VIEW BASADOS_EN_DATOS.BI_TasaAusentismo_Final AS
SELECT  
    s.nombre AS sede,
    t.anio,
    t.cuatrimestre AS semestre,

    COUNT(DISTINCT i.legajo) AS inscriptos,
    COUNT(CASE WHEN ef.presente = 0 THEN 1 END) AS ausentes,

    CASE 
        WHEN COUNT(DISTINCT i.legajo) = 0 THEN 0
        ELSE CAST(COUNT(CASE WHEN ef.presente = 0 THEN 1 END) AS FLOAT) / COUNT(DISTINCT i.legajo)
    END AS tasa_ausentismo

FROM BASADOS_EN_DATOS.Final f
JOIN BASADOS_EN_DATOS.Curso c ON f.codigo_curso = c.codigo_curso
JOIN BASADOS_EN_DATOS.Sede s  ON c.id_sede = s.id_sede
JOIN BASADOS_EN_DATOS.BI_Dim_Tiempo t ON YEAR(f.fecha) = t.anio AND MONTH(f.fecha) = t.mes
LEFT JOIN BASADOS_EN_DATOS.Inscripciones_Final i  ON f.id_final = i.id_final
LEFT JOIN BASADOS_EN_DATOS.Evaluacion_Final ef ON f.id_final = ef.id_final
GROUP BY  s.nombre,t.anio,t.cuatrimestre;
GO