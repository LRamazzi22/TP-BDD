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
