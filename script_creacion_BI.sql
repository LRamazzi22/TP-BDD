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
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.BI_Rango_Etario_Alumno;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.BI_Rango_Etario_Profesor;

    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.BI_Migrar_Hecho_Inscripcion;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.BI_Migrar_Hecho_Cursada;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.BI_Migrar_Hecho_Final;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.BI_Migrar_Hecho_Pago;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.BI_Migrar_Hecho_Factura;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.BI_Migrar_Hecho_Satisfaccion;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.BI_Migrar_Hecho_Factura_Detalle;
END
GO

EXEC BASADOS_EN_DATOS.BI_Eliminar_Procedures

--========================================== DROP TABLES =======================================================

GO
    -- DROP HECHOS
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.BI_Hecho_Inscripcion;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.BI_Hechos_Final;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.BI_Hecho_Cursada;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.BI_Hecho_Pago;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.BI_Hecho_Factura;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.BI_Hecho_Factura_Detalle;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.BI_Hecho_Satisfaccion;

    -- DROP DIMENSIONES

    DROP TABLE IF EXISTS BASADOS_EN_DATOS.BI_Dim_Tiempo;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.BI_Dim_Sede;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.BI_Dim_Categoria;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.BI_Dim_Turno;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.BI_Dim_Rango_Etario_Alumno;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.BI_Dim_Rango_Etario_Profesor;

GO

--========================================== DROP VISTAS ===================================================

DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.BI_Borrar_Vistas

GO
CREATE PROCEDURE BASADOS_EN_DATOS.BI_Borrar_Vistas
AS
BEGIN
    DROP VIEW IF EXISTS BASADOS_EN_DATOS.BI_CategoriasTurnos_Solicitados;
    DROP VIEW IF EXISTS BASADOS_EN_DATOS.BI_TasaRechazo_Inscripciones;
    DROP VIEW IF EXISTS BASADOS_EN_DATOS.BI_DesempenioCursada_PorSede;
    DROP VIEW IF EXISTS BASADOS_EN_DATOS.BI_TiempoPromedio_FinalizacionCurso;
    DROP VIEW IF EXISTS BASADOS_EN_DATOS.BI_NotaPromedio_Final;
    DROP VIEW IF EXISTS BASADOS_EN_DATOS.BI_TasaAusentismo_Final;
    DROP VIEW IF EXISTS BASADOS_EN_DATOS.BI_DesvioPagos_Semestre;
    DROP VIEW IF EXISTS BASADOS_EN_DATOS.BI_TasaMorosidad_Mensual;
    DROP VIEW IF EXISTS BASADOS_EN_DATOS.BI_TopIngresos_Categoria;
    DROP VIEW IF EXISTS BASADOS_EN_DATOS.BI_IndiceSatisfaccion;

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
    id_tiempo_inicio INT NOT NULL,
    id_tiempo_fin INT NOT NULL,
    id_sede INT NOT NULL,
    id_rango_etario_alumno INT NOT NULL,
    id_categoria_curso INT NOT NULL,
    id_turno_curso INT NOT NULL,
    aprobado INT,

    CONSTRAINT FK_Cursada_TiempoInicio FOREIGN KEY(id_tiempo_inicio)
        REFERENCES BASADOS_EN_DATOS.BI_Dim_Tiempo(id_tiempo),

    CONSTRAINT FK_Cursada_TiempoFin FOREIGN KEY(id_tiempo_fin)
        REFERENCES BASADOS_EN_DATOS.BI_Dim_Tiempo(id_tiempo),

    CONSTRAINT FK_Cursada_Sede FOREIGN KEY(id_sede)
        REFERENCES BASADOS_EN_DATOS.BI_Dim_Sede(id_sede),

    CONSTRAINT FK_Cursada_RangoEtario FOREIGN KEY(id_rango_etario_alumno)
        REFERENCES BASADOS_EN_DATOS.BI_Dim_Rango_Etario_Alumno(id_rango_etario_alumno),

    CONSTRAINT FK_Cursada_Categoria FOREIGN KEY(id_categoria_curso)
        REFERENCES BASADOS_EN_DATOS.BI_Dim_Categoria(id_categoria),

    CONSTRAINT FK_Cursada_Turno FOREIGN KEY(id_turno_curso)
        REFERENCES BASADOS_EN_DATOS.BI_Dim_Turno(id_turno)
);

-- Tabla: Hechos Final
CREATE TABLE BASADOS_EN_DATOS.BI_Hechos_Final(
    id_final INT IDENTITY(1,1) PRIMARY KEY,
    id_tiempo INT,
    id_sede INT,
    id_rango_etario_profesor INT,
    id_rango_etario_alumno INT,
    id_categoria INT,
    nota INT,
    presente INT,
    legajo BIGINT,
    id_final_origen INT,

    CONSTRAINT FK_Final_Dim_Tiempo FOREIGN KEY(id_tiempo) REFERENCES BASADOS_EN_DATOS.BI_Dim_Tiempo(id_tiempo),
    CONSTRAINT FK_Final_Dim_Sede FOREIGN KEY(id_sede) REFERENCES BASADOS_EN_DATOS.BI_Dim_Sede(id_sede),
    CONSTRAINT FK_Final_Dim_Rango_Etario_Alumno FOREIGN KEY(id_rango_etario_alumno) REFERENCES BASADOS_EN_DATOS.BI_Dim_Rango_Etario_Alumno(id_rango_etario_alumno),
    CONSTRAINT FK_Final_Dim_Rango_Etario_Profesor FOREIGN KEY(id_rango_etario_profesor) REFERENCES BASADOS_EN_DATOS.BI_Dim_Rango_Etario_Profesor(id_rango_etario_profesor),
    CONSTRAINT FK_Final_Dim_Categoria FOREIGN KEY(id_categoria) REFERENCES BASADOS_EN_DATOS.BI_Dim_Categoria(id_categoria),
    CONSTRAINT FK_BIHechosFinal_FinalOrigen FOREIGN KEY (id_final_origen) REFERENCES BASADOS_EN_DATOS.Final(id_final)

);

-- Tabla: Hechos Pago
CREATE TABLE BASADOS_EN_DATOS.BI_Hecho_Pago (
    id_pago INT IDENTITY(1,1) PRIMARY KEY,
    id_tiempo INT,
    nro_factura BIGINT,
    fecha_pago DATE,
    importe DECIMAL(10,2),
    fuera_de_termino BIT,
    CONSTRAINT FK_BI_Hecho_Pago_Tiempo FOREIGN KEY (id_tiempo) REFERENCES BASADOS_EN_DATOS.BI_Dim_Tiempo(id_tiempo)
);

-- Tabla: Hechos Factura
CREATE TABLE BASADOS_EN_DATOS.BI_Hecho_Factura (
    id_factura INT IDENTITY(1,1) PRIMARY KEY,
    id_tiempo INT,
    nro_factura BIGINT,
    importe DECIMAL(10,2),
    pagada BIT,
    CONSTRAINT FK_BI_Hecho_Factura_Tiempo FOREIGN KEY (id_tiempo) REFERENCES BASADOS_EN_DATOS.BI_Dim_Tiempo(id_tiempo)
);

-- Tabla: Hechos Detalle Factura
CREATE TABLE BASADOS_EN_DATOS.BI_Hecho_Factura_Detalle(
        id_detalle_factura INT IDENTITY(1,1) PRIMARY KEY,
        id_tiempo INT,
        nro_factura BIGINT,
        codigo_curso NVARCHAR(50),
        id_sede INT,
        id_categoria INT,
        importe_linea DECIMAL(10,2),
        pagada BIT,

        CONSTRAINT FK_FacturaDetalle_Tiempo FOREIGN KEY(id_tiempo) REFERENCES BASADOS_EN_DATOS.BI_Dim_Tiempo(id_tiempo),
        CONSTRAINT FK_FacturaDetalle_Sede FOREIGN KEY(id_sede) REFERENCES BASADOS_EN_DATOS.BI_Dim_Sede(id_sede),
        CONSTRAINT FK_FacturaDetalle_Categoria FOREIGN KEY(id_categoria) REFERENCES BASADOS_EN_DATOS.BI_Dim_Categoria(id_categoria)
    );

-- Tabla: Hechos Satisfaccion
CREATE TABLE BASADOS_EN_DATOS.BI_Hecho_Satisfaccion (
    id_satisfaccion INT IDENTITY(1,1) PRIMARY KEY,
    id_tiempo INT,
    id_sede INT,
    id_rango_etario_profesor INT,
    nota INT,
    
    CONSTRAINT FK_Satisfaccion_Dim_Tiempo FOREIGN KEY(id_tiempo) REFERENCES BASADOS_EN_DATOS.BI_Dim_Tiempo(id_tiempo),
    CONSTRAINT FK_Satisfaccion_Dim_Sede FOREIGN KEY(id_sede) REFERENCES BASADOS_EN_DATOS.BI_Dim_Sede(id_sede),
    CONSTRAINT FK_Satisfaccion_Dim_Rango_Etario_Profesor FOREIGN KEY(id_rango_etario_profesor) REFERENCES BASADOS_EN_DATOS.BI_Dim_Rango_Etario_Profesor(id_rango_etario_profesor)
);

-- ######################################################################
-- #                      CARGA DE TABLAS                               #
-- ######################################################################

--========================================== SP DIMENSIONES ==================================================

-- SP Dim Tiempo:
GO
CREATE OR ALTER PROCEDURE BASADOS_EN_DATOS.BI_Migrar_Dim_Tiempo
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
    FROM BASADOS_EN_DATOS.Inscripcion

    UNION

    SELECT DISTINCT
        YEAR(fecha),
        CASE
            WHEN MONTH(fecha) BETWEEN 1 AND 4 THEN 1
            WHEN MONTH(fecha) BETWEEN 5 AND 8 THEN 2
            ELSE 3
        END AS cuatrimestre,
        MONTH(fecha)
    FROM BASADOS_EN_DATOS.Final;
END
GO

-- SP Dim Sede
GO
CREATE OR ALTER PROCEDURE BASADOS_EN_DATOS.BI_Migrar_Dim_Sede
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
CREATE OR ALTER PROCEDURE BASADOS_EN_DATOS.BI_Migrar_Dim_Categoria
AS
BEGIN
    INSERT INTO BASADOS_EN_DATOS.BI_Dim_Categoria (id_categoria, categoria)
    SELECT id_categoria, categoria
    FROM BASADOS_EN_DATOS.Categoria;
END
GO


-- SP Dim Turno
GO
CREATE OR ALTER PROCEDURE BASADOS_EN_DATOS.BI_Migrar_Dim_Turno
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
    EXEC BASADOS_EN_DATOS.BI_Rango_Etario_Alumno;
    EXEC BASADOS_EN_DATOS.BI_Rango_Etario_Profesor;
END
GO

EXEC BASADOS_EN_DATOS.BI_Migrar_Dimensiones

--========================================== SP HECHOS =======================================================

-- SP Hechos Inscripcion
GO
CREATE OR ALTER PROCEDURE BASADOS_EN_DATOS.BI_Migrar_Hecho_Inscripcion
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
CREATE OR ALTER PROCEDURE BASADOS_EN_DATOS.BI_Migrar_Hecho_Cursada
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.BI_Hecho_Cursada (
        id_tiempo_inicio,
        id_tiempo_fin,
        id_sede,
        id_rango_etario_alumno,
        id_categoria,
        id_turno,
        nota_promedio_modulos,
        nota_tp,
        aprobado
    )
    SELECT
        t_ini.id_tiempo,
        t_fin.id_tiempo,
        C.id_sede,

        CASE 
            WHEN DATEDIFF(YEAR, A.fecha_nacimiento, C.fecha_inicio) < 25 THEN 1
            WHEN DATEDIFF(YEAR, A.fecha_nacimiento, C.fecha_inicio) BETWEEN 25 AND 35 THEN 2
            WHEN DATEDIFF(YEAR, A.fecha_nacimiento, C.fecha_inicio) BETWEEN 36 AND 50 THEN 3
            ELSE 4
        END AS id_rango_etario_alumno,

        C.id_categoria,
        C.id_turno,

        -- aprobado: 1 si aprobó todos los módulos del curso y TP >= 4, sino 0
        CASE
            WHEN 
                -- total módulos del curso > 0
                (SELECT COUNT(*) FROM BASADOS_EN_DATOS.Curso_X_Modulo CM2 WHERE CM2.codigo_curso = C.codigo_curso) > 0
                -- módulos aprobados por el alumno para ese curso = total módulos
                AND (
                    SELECT COUNT(DISTINCT EA2.id_evaluacion)
                    FROM BASADOS_EN_DATOS.Evaluacion_Alumno EA2
                    JOIN BASADOS_EN_DATOS.Evaluacion E2 ON EA2.id_evaluacion = E2.id_evaluacion
                    JOIN BASADOS_EN_DATOS.Curso_X_Modulo CM3 ON E2.id_curso_modulo = CM3.id_curso_x_modulo
                    WHERE EA2.legajo = A.legajo
                      AND CM3.codigo_curso = C.codigo_curso
                      AND EA2.nota >= 4
                ) = (
                    SELECT COUNT(*) FROM BASADOS_EN_DATOS.Curso_X_Modulo CM4 WHERE CM4.codigo_curso = C.codigo_curso
                )
                -- nota de TP >= 4 (si no tiene TP se considera 0)
                AND ISNULL((
                    SELECT MAX(tp2.nota)
                    FROM BASADOS_EN_DATOS.Tp tp2
                    JOIN BASADOS_EN_DATOS.Tp_X_Alumno tpa2 ON tpa2.id_tp = tp2.tp_id AND tpa2.legajo = A.legajo
                    WHERE tp2.codigo_curso = C.codigo_curso
                ), 0) >= 4
            THEN 1 ELSE 0
        END AS aprobado

    FROM BASADOS_EN_DATOS.Curso C
    JOIN BASADOS_EN_DATOS.Inscripcion I 
        ON I.codigo_curso = C.codigo_curso 
       AND I.estado = 'Confirmada'
    JOIN BASADOS_EN_DATOS.Alumno A 
        ON A.legajo = I.legajo

    -- Tiempo inicio–fin
    JOIN BASADOS_EN_DATOS.BI_Dim_Tiempo t_ini 
        ON t_ini.anio = YEAR(C.fecha_inicio) 
       AND t_ini.mes = MONTH(C.fecha_inicio)
    JOIN BASADOS_EN_DATOS.BI_Dim_Tiempo t_fin 
        ON t_fin.anio = YEAR(C.fecha_fin) 
       AND t_fin.mes = MONTH(C.fecha_fin)

    GROUP BY 
        t_ini.id_tiempo,
        t_fin.id_tiempo,
        C.id_sede,
        C.id_categoria,
        C.id_turno,
        C.codigo_curso,
        C.fecha_inicio,
        C.fecha_fin,
        A.legajo,
        A.fecha_nacimiento;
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
        id_categoria,
        nota,
        presente,
        legajo,
        id_final_origen
    )
    SELECT
        T.id_tiempo,
        C.id_sede,

        -- Rango etario predominante de PROFESOR
        (
            SELECT TOP 1
                CASE 
                    WHEN DATEDIFF(YEAR, P.fecha_nacimiento, F.fecha) BETWEEN 25 AND 35 THEN 1
                    WHEN DATEDIFF(YEAR, P.fecha_nacimiento, F.fecha) BETWEEN 36 AND 50 THEN 2
                    ELSE 3
                END
            FROM BASADOS_EN_DATOS.Profesor P
            WHERE P.id_profesor = C.id_profesor
            GROUP BY 
                CASE 
                    WHEN DATEDIFF(YEAR, P.fecha_nacimiento, F.fecha) BETWEEN 25 AND 35 THEN 1
                    WHEN DATEDIFF(YEAR, P.fecha_nacimiento, F.fecha) BETWEEN 36 AND 50 THEN 2
                    ELSE 3
                END
            ORDER BY COUNT(*) DESC
        ) AS id_rango_etario_profesor,

        -- Rango etario del alumno (por final)
        (
            SELECT TOP 1
                CASE 
                    WHEN DATEDIFF(YEAR, A2.fecha_nacimiento, F.fecha) < 25 THEN 1
                    WHEN DATEDIFF(YEAR, A2.fecha_nacimiento, F.fecha) BETWEEN 25 AND 35 THEN 2
                    WHEN DATEDIFF(YEAR, A2.fecha_nacimiento, F.fecha) BETWEEN 36 AND 50 THEN 3
                    ELSE 4
                END
            FROM BASADOS_EN_DATOS.Evaluacion_Final EF2
            JOIN BASADOS_EN_DATOS.Alumno A2 ON A2.legajo = EF2.legajo
            WHERE EF2.id_final = F.id_final
            GROUP BY 
                CASE 
                    WHEN DATEDIFF(YEAR, A2.fecha_nacimiento, F.fecha) < 25 THEN 1
                    WHEN DATEDIFF(YEAR, A2.fecha_nacimiento, F.fecha) BETWEEN 25 AND 35 THEN 2
                    WHEN DATEDIFF(YEAR, A2.fecha_nacimiento, F.fecha) BETWEEN 36 AND 50 THEN 3
                    ELSE 4
                END
            ORDER BY COUNT(*) DESC
        ) AS id_rango_etario_alumno,

        -- Categoría del curso
        C.id_categoria,

        -- Nota (puede ser NULL si ausente)
        EF.nota,

        -- Presente (0/1)
        EF.presente,

        -- Legajo del alumno
        EF.legajo,

        -- id_final origen (para diferenciar por final)
        F.id_final

    FROM BASADOS_EN_DATOS.Final F
    JOIN BASADOS_EN_DATOS.Evaluacion_Final EF ON EF.id_final = F.id_final
    JOIN BASADOS_EN_DATOS.Curso C ON C.codigo_curso = F.codigo_curso
    JOIN BASADOS_EN_DATOS.BI_Dim_Tiempo T ON YEAR(F.fecha) = T.anio AND MONTH(F.fecha) = T.mes;
END;
GO

-- SP Migrar Hecho Pago
CREATE OR ALTER PROCEDURE BASADOS_EN_DATOS.BI_Migrar_Hecho_Pago
AS
BEGIN
    INSERT INTO BASADOS_EN_DATOS.BI_Hecho_Pago (id_tiempo, nro_factura, fecha_pago, importe, fuera_de_termino)
    SELECT
        t.id_tiempo,
        p.nro_factura,
        p.fecha,
        p.importe,
        CASE WHEN p.fecha > f.vencimiento THEN 1 ELSE 0 END AS fuera_de_termino
    FROM BASADOS_EN_DATOS.Pago p
    JOIN BASADOS_EN_DATOS.Factura f ON p.nro_factura = f.nro_factura
    JOIN BASADOS_EN_DATOS.BI_Dim_Tiempo t ON YEAR(p.fecha) = t.anio AND MONTH(p.fecha) = t.mes
END
GO

-- SP Migrar Hecho Factura
CREATE OR ALTER PROCEDURE BASADOS_EN_DATOS.BI_Migrar_Hecho_Factura
AS
BEGIN
    INSERT INTO BASADOS_EN_DATOS.BI_Hecho_Factura (id_tiempo, nro_factura, importe, pagada)
    SELECT
        t.id_tiempo,
        f.nro_factura,
        f.importe_final,
        CASE WHEN EXISTS (
            SELECT 1 FROM BASADOS_EN_DATOS.Pago p WHERE p.nro_factura = f.nro_factura
        ) THEN 1 ELSE 0 END AS pagada
    FROM BASADOS_EN_DATOS.Factura f
    JOIN BASADOS_EN_DATOS.BI_Dim_Tiempo t ON YEAR(f.fecha_emision) = t.anio AND MONTH(f.fecha_emision) = t.mes
END
GO

-- SP Migrar Hecho Detalle Factura
CREATE OR ALTER PROCEDURE BASADOS_EN_DATOS.BI_Migrar_Hecho_Factura_Detalle
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.BI_Hecho_Factura_Detalle (
        id_tiempo, nro_factura, codigo_curso, id_sede, id_categoria, importe_linea, pagada
    )
    SELECT
        bf.id_tiempo,
        d.nro_factura,
        d.codigo_curso,
        cu.id_sede,
        cu.id_categoria,
        d.importe_detalle,
        bf.pagada
    FROM BASADOS_EN_DATOS.Detalle d
    JOIN BASADOS_EN_DATOS.BI_Hecho_Factura bf ON bf.nro_factura = d.nro_factura
    JOIN BASADOS_EN_DATOS.Curso cu ON cu.codigo_curso = d.codigo_curso
    WHERE NOT EXISTS (
        SELECT 1 FROM BASADOS_EN_DATOS.BI_Hecho_Factura_Detalle bfd
        WHERE bfd.nro_factura = d.nro_factura AND bfd.codigo_curso = d.codigo_curso AND bfd.importe_linea = d.importe_detalle
    );
END;
GO

-- SP Migrar Hecho Satisfaccion
CREATE OR ALTER PROCEDURE BASADOS_EN_DATOS.BI_Migrar_Hecho_Satisfaccion
AS
BEGIN
    INSERT INTO BASADOS_EN_DATOS.BI_Hecho_Satisfaccion (id_tiempo, id_sede, id_rango_etario_profesor, nota)
    SELECT
        t.id_tiempo,
        c.id_sede,
        CASE 
            WHEN DATEDIFF(YEAR, p.fecha_nacimiento, e.fecha_registro) BETWEEN 25 AND 35 THEN 1
            WHEN DATEDIFF(YEAR, p.fecha_nacimiento, e.fecha_registro) BETWEEN 36 AND 50 THEN 2
            ELSE 3
        END AS id_rango_etario_profesor,
        pxe.nota
    FROM BASADOS_EN_DATOS.Pregunta_X_Encuesta pxe
    JOIN BASADOS_EN_DATOS.Encuesta e ON pxe.id_encuesta = e.id_encuesta
    JOIN BASADOS_EN_DATOS.Curso c ON e.codigo_curso = c.codigo_curso
    JOIN BASADOS_EN_DATOS.Profesor p ON c.id_profesor = p.id_profesor
    JOIN BASADOS_EN_DATOS.BI_Dim_Tiempo t ON YEAR(e.fecha_registro) = t.anio AND MONTH(e.fecha_registro) = t.mes
    WHERE pxe.nota IS NOT NULL
END
GO


-- ============================================= MIGRACION HECHOS ===========================================================

DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.BI_Migrar_Hechos
GO
CREATE PROCEDURE BASADOS_EN_DATOS.BI_Migrar_Hechos
AS
BEGIN
    EXEC BASADOS_EN_DATOS.BI_Migrar_Hecho_Inscripcion;
    EXEC BASADOS_EN_DATOS.BI_Migrar_Hecho_Cursada;
    EXEC BASADOS_EN_DATOS.BI_Migrar_Hecho_Final;
    EXEC BASADOS_EN_DATOS.BI_Migrar_Hecho_Pago;
    EXEC BASADOS_EN_DATOS.BI_Migrar_Hecho_Factura;
    EXEC BASADOS_EN_DATOS.BI_Migrar_Hecho_Factura_Detalle;
    EXEC BASADOS_EN_DATOS.BI_Migrar_Hecho_Satisfaccion;
END
GO

EXEC BASADOS_EN_DATOS.BI_Migrar_Hechos

-- ######################################################################
-- #                        VIEWS                                       #
-- ######################################################################

-- VIEW 1: CATEGORIAS Y TURNOS MAS SOLICITADOS

GO
CREATE OR ALTER VIEW BASADOS_EN_DATOS.BI_CategoriasTurnos_Solicitados AS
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
CREATE OR ALTER VIEW BASADOS_EN_DATOS.BI_TasaRechazo_Inscripciones AS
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
    TI.anio AS anio,
    CAST(
        SUM(H.aprobado) * 100.0 /
        NULLIF(COUNT(*), 0)
    AS DECIMAL(5,2)) AS porcentaje_aprobacion
FROM BASADOS_EN_DATOS.BI_Hecho_Cursada H
JOIN BASADOS_EN_DATOS.BI_Dim_Sede S 
    ON H.id_sede = S.id_sede
JOIN BASADOS_EN_DATOS.BI_Dim_Tiempo TI 
    ON H.id_tiempo_inicio = TI.id_tiempo
GROUP BY 
    S.nombre, 
    TI.anio;
GO

-- VIEW 4: Tiempo promedio final
GO
CREATE OR ALTER VIEW BASADOS_EN_DATOS.BI_TiempoPromedio_FinalizacionCurso AS
SELECT 
    cat.categoria,
    ti.anio AS anio_inicio,

    AVG(
        DATEDIFF(
            DAY,
            DATEFROMPARTS(ti.anio, ti.mes, 1),
            DATEFROMPARTS(tf.anio, tf.mes, 1)
        )
    ) AS promedio_dias_finalizacion

FROM BASADOS_EN_DATOS.BI_Hecho_Cursada h
JOIN BASADOS_EN_DATOS.BI_Dim_Categoria cat 
    ON h.id_categoria_curso = cat.id_categoria
JOIN BASADOS_EN_DATOS.BI_Dim_Tiempo ti 
    ON h.id_tiempo_inicio = ti.id_tiempo
JOIN BASADOS_EN_DATOS.BI_Dim_Tiempo tf 
    ON h.id_tiempo_fin = tf.id_tiempo
GROUP BY 
    cat.categoria,
    ti.anio;
GO

-- VIEW 5: Nota promedio finales
GO
CREATE OR ALTER VIEW BASADOS_EN_DATOS.BI_NotaPromedio_Final AS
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

    COUNT(DISTINCT CAST(hf.id_final_origen AS VARCHAR(20)) + '|' + CAST(hf.legajo AS VARCHAR(20))) AS inscriptos,
    COUNT(DISTINCT CASE 
                      WHEN hf.presente = 0 THEN CAST(hf.id_final_origen AS VARCHAR(20)) + '|' + CAST(hf.legajo AS VARCHAR(20))
                    END) AS ausentes,

    CASE 
        WHEN COUNT(DISTINCT CAST(hf.id_final_origen AS VARCHAR(20)) + '|' + CAST(hf.legajo AS VARCHAR(20))) = 0 THEN 0
        ELSE CAST(
                COUNT(DISTINCT CASE 
                                 WHEN hf.presente = 0 THEN CAST(hf.id_final_origen AS VARCHAR(20)) + '|' + CAST(hf.legajo AS VARCHAR(20))
                               END) 
                AS FLOAT
             ) 
             / NULLIF(COUNT(DISTINCT CAST(hf.id_final_origen AS VARCHAR(20)) + '|' + CAST(hf.legajo AS VARCHAR(20))),0) * 100
    END AS tasa_ausentismo

FROM BASADOS_EN_DATOS.BI_Hechos_Final hf
JOIN BASADOS_EN_DATOS.BI_Dim_Sede s ON hf.id_sede = s.id_sede
JOIN BASADOS_EN_DATOS.BI_Dim_Tiempo t ON hf.id_tiempo = t.id_tiempo
GROUP BY s.nombre, t.anio, t.cuatrimestre;
GO

-- VIEW 7: Desvio de pagos
CREATE OR ALTER VIEW BASADOS_EN_DATOS.BI_DesvioPagos_Semestre AS
SELECT 
    t.anio,
    t.cuatrimestre,
    COUNT(CASE WHEN p.fuera_de_termino = 1 THEN 1 END) * 100.0 / NULLIF(COUNT(*), 0) AS porcentaje_fuera_termino
FROM BASADOS_EN_DATOS.BI_Hecho_Pago p
JOIN BASADOS_EN_DATOS.BI_Dim_Tiempo t ON p.id_tiempo = t.id_tiempo
GROUP BY t.anio, t.cuatrimestre;
GO

-- VIEW 8: Tasa de morosidad financiera mensual
CREATE OR ALTER VIEW BASADOS_EN_DATOS.BI_TasaMorosidad_Mensual AS
SELECT 
    t.anio,
    t.mes,
    SUM(CASE WHEN f.pagada = 0 THEN f.importe ELSE 0 END) * 100.0 / NULLIF(SUM(f.importe), 0) AS tasa_morosidad
FROM BASADOS_EN_DATOS.BI_Hecho_Factura f
JOIN BASADOS_EN_DATOS.BI_Dim_Tiempo t ON f.id_tiempo = t.id_tiempo
GROUP BY t.anio, t.mes;
GO

-- VIEW 9: Top 3 categorias con mayores ingresos por sede y año
CREATE OR ALTER VIEW BASADOS_EN_DATOS.BI_TopIngresos_Categoria AS
WITH ingresos AS (
    SELECT
        s.nombre AS sede,
        t.anio,
        c.categoria,
        SUM(d.importe_linea) AS total_ingresos
    FROM BASADOS_EN_DATOS.BI_Hecho_Factura_Detalle d
    JOIN BASADOS_EN_DATOS.BI_Dim_Tiempo t ON d.id_tiempo = t.id_tiempo
    JOIN BASADOS_EN_DATOS.BI_Dim_Sede s ON d.id_sede = s.id_sede
    JOIN BASADOS_EN_DATOS.BI_Dim_Categoria c ON d.id_categoria = c.id_categoria
    WHERE d.pagada = 1
    GROUP BY s.nombre, t.anio, c.categoria
)
SELECT sede, anio, categoria, total_ingresos
FROM (
    SELECT *,
        ROW_NUMBER() OVER (PARTITION BY sede, anio ORDER BY total_ingresos DESC) AS rn
    FROM ingresos
) x
WHERE rn <= 3;
GO

-- VIEW 10: Indice de satisfaccion
CREATE OR ALTER VIEW BASADOS_EN_DATOS.BI_IndiceSatisfaccion AS
SELECT 
    s.nombre AS sede,
    t.anio,
    rep.descripcion AS rango_etario_profesor,
    (
      (
        CAST(SUM(CASE WHEN hs.nota BETWEEN 7 AND 10 THEN 1 ELSE 0 END) AS FLOAT) / NULLIF(COUNT(*),0)
      ) * 100
      -
      (
        CAST(SUM(CASE WHEN hs.nota BETWEEN 1 AND 4 THEN 1 ELSE 0 END) AS FLOAT) / NULLIF(COUNT(*),0)
      ) * 100
      + 100
    ) / 2 AS indice_satisfaccion
FROM BASADOS_EN_DATOS.BI_Hecho_Satisfaccion hs
JOIN BASADOS_EN_DATOS.BI_Dim_Tiempo t ON hs.id_tiempo = t.id_tiempo
JOIN BASADOS_EN_DATOS.BI_Dim_Sede s ON hs.id_sede = s.id_sede
JOIN BASADOS_EN_DATOS.BI_Dim_Rango_Etario_Profesor rep ON hs.id_rango_etario_profesor = rep.id_rango_etario_profesor
GROUP BY s.nombre, t.anio, rep.descripcion;
GO
