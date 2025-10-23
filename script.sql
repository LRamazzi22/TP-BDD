-- Decisiones tomadas: 
    -- id autogenerados para algunas tablas y otras no
    -- le sacamos la pk como nombre a la sede y a el módulo y les otorgamos un id nu 
    -- Vamos a crear procedimientos almacenados para la migración de los datos
    -- como provincias y localidades estan invertidas en la tabla maestra, al realizar la migracion de provincias las tomamos como localidades

-- TODO:
--      HACER SCRIPT PARA MIGRACION
--      NORMALIZAR NOMBRES ENTRE TABLAS Y DER (PARA SER CONSISTENTES)


/* IF NOT EXISTS(SELECT * FROM sys.databases WHERE name = 'BASADOS_EN_DATOS')
  BEGIN
    CREATE DATABASE [BASADOS_EN_DATOS]


    END
    GO
       USE [BASADOS_EN_DATOS]
    GO
 */
--CREATE SCHEMA BASADOS_EN_DATOS AUTHORIZATION dbo;

USE [GD2C2025]
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'BASADOS_EN_DATOS')
BEGIN
    EXEC ('CREATE SCHEMA BASADOS_EN_DATOS')
END
GO

--============================ DROP TABLES ===========================================

DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Eliminar_Tablas

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Eliminar_Tablas
AS 
BEGIN
    SET NOCOUNT ON;

    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Tp_X_Alumno;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Tp;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Pago;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Factura;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Detalle;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Evaluacion_Final;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Evaluacion_Alumno;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Evaluacion;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Inscripciones_Final;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Final;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Inscripcion;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Pregunta_X_Encuesta;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Encuesta;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Curso;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Dia;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Modulo;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Alumno;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Profesor;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Sede;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Institucion;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Pregunta;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Categoria;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Turno;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Localidad;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Provincia;
END;
GO

EXEC BASADOS_EN_DATOS.Eliminar_Tablas
GO

-- ========================== DROP PROCEDURES ===================================================
DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Eliminar_Procedures
GO
CREATE PROCEDURE BASADOS_EN_DATOS.Eliminar_Procedures
AS
BEGIN
    SET NOCOUNT ON;

    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Provincia;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Localidad;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Turno;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Categoria;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Pregunta;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Institucion;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Sede;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Profesor;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Alumno;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Modulo;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Dia;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Curso;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Encuesta;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Pregunta_X_Encuesta;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Inscripcion;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Final;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Inscripciones_Final;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Evaluacion;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Evaluacion_Alumno;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Evaluacion_Final;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Detalle;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Factura;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Pago;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Tp;
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Tp_X_Alumno;
END
GO
EXEC BASADOS_EN_DATOS.Eliminar_Procedures
GO

-- ######################################################################
-- #                     1. TABLAS                                      #
-- ######################################################################

-- Tabla: Provincia
CREATE TABLE BASADOS_EN_DATOS.Provincia (
    id_provincia INT IDENTITY(1,1) PRIMARY KEY,
    provincia NVARCHAR(100) NOT NULL UNIQUE
);

-- Tabla: Localidad
CREATE TABLE BASADOS_EN_DATOS.Localidad (
    id_localidad INT IDENTITY(1,1) PRIMARY KEY,
    localidad NVARCHAR(100) NOT NULL,
    id_provincia INT NOT NULL,
    CONSTRAINT FK_Localidad_Provincia FOREIGN KEY (id_provincia) REFERENCES BASADOS_EN_DATOS.Provincia(id_provincia)
);

-- Tabla: Turno
CREATE TABLE BASADOS_EN_DATOS.Turno (
    id_turno INT IDENTITY(1,1) PRIMARY KEY, 
    turno NVARCHAR(50) NOT NULL UNIQUE
);

-- Tabla: Categoria
CREATE TABLE BASADOS_EN_DATOS.Categoria (
    id_categoria INT IDENTITY(1,1) PRIMARY KEY,
    categoria NVARCHAR(100) NOT NULL UNIQUE
);

-- Tabla: Pregunta
CREATE TABLE BASADOS_EN_DATOS.Pregunta (
    id_pregunta INT IDENTITY(1,1) PRIMARY KEY,
    cuerpo_pregunta NVARCHAR(MAX) NOT NULL,
    respuesta INT
);

-- Tabla: Institucion
CREATE TABLE BASADOS_EN_DATOS.Institucion (
    id_institucion INT IDENTITY(1,1) PRIMARY KEY,
    nombre NVARCHAR(255) NOT NULL,
    razon_social NVARCHAR(255) NOT NULL,
    cuit NVARCHAR(255) NOT NULL,
);

-- Tabla: Sede
CREATE TABLE BASADOS_EN_DATOS.Sede (
    id_sede INT IDENTITY(1,1) PRIMARY KEY,
    id_institucion INT NOT NULL,
    nombre NVARCHAR(150) NOT NULL,
    direccion NVARCHAR(255) NOT NULL,
    telefono NVARCHAR(50),
    mail NVARCHAR(100),
    id_localidad INT NOT NULL,
    CONSTRAINT FK_Sede_Institucion FOREIGN KEY (id_institucion) REFERENCES BASADOS_EN_DATOS.Institucion(id_institucion),
    CONSTRAINT FK_Sede_Localidad FOREIGN KEY (id_localidad) REFERENCES BASADOS_EN_DATOS.Localidad(id_localidad)
);

-- Tabla: Profesor
CREATE TABLE BASADOS_EN_DATOS.Profesor (
    id_profesor INT IDENTITY(1,1) PRIMARY KEY,
    nombre NVARCHAR(100) NOT NULL,
    apellido NVARCHAR(100) NOT NULL,
    dni NVARCHAR(20) NOT NULL UNIQUE,
    direccion NVARCHAR(255) NOT NULL,
    id_localidad INT NOT NULL,
    fecha_nacimiento DATE,
    mail NVARCHAR(100),
    telefono NVARCHAR(50),
    CONSTRAINT FK_Profesor_Localidad FOREIGN KEY (id_localidad) REFERENCES BASADOS_EN_DATOS.Localidad(id_localidad)
);

-- Tabla: Alumno
CREATE TABLE BASADOS_EN_DATOS.Alumno (
    legajo INT PRIMARY KEY,
    nombre NVARCHAR(100) NOT NULL,
    apellido NVARCHAR(100) NOT NULL,
    dni NVARCHAR(20) NOT NULL UNIQUE,
    id_localidad INT NOT NULL,
    direccion NVARCHAR(255) NOT NULL,
    fecha_nacimiento DATE,
    telefono NVARCHAR(50),
    CONSTRAINT FK_Alumno_Localidad FOREIGN KEY (id_localidad) REFERENCES BASADOS_EN_DATOS.Localidad(id_localidad)
);


-- Tabla: Modulo
CREATE TABLE BASADOS_EN_DATOS.Modulo (
    id_modulo INT IDENTITY(1,1) PRIMARY KEY,
    nombre_modulo NVARCHAR(100) NOT NULL,
    descripcion NVARCHAR(255)
);

-- Tabla: Dia
CREATE TABLE BASADOS_EN_DATOS.Dia (
    id_dia INT PRIMARY KEY,
    dia NVARCHAR(15) NOT NULL UNIQUE
);

-- Tabla: Curso
CREATE TABLE BASADOS_EN_DATOS.Curso (
    id_codigo_curso INT PRIMARY KEY,
    nombre NVARCHAR(100) NOT NULL,
    descripcion NVARCHAR(100),
    fecha_inicio DATE,
    fecha_fin DATE,
    id_profesor INT NOT NULL,
    id_sede INT NOT NULL,
    id_turno INT NOT NULL,
    id_dia INT NOT NULL,
    id_categoria INT NOT NULL,
    id_modulo INT NOT NULL,
    duracion INT,
    precio_mensual DECIMAL(10, 2),
    CONSTRAINT FK_Curso_Profesor FOREIGN KEY (id_profesor) REFERENCES BASADOS_EN_DATOS.Profesor(id_profesor),
    CONSTRAINT FK_Curso_Sede FOREIGN KEY (id_sede) REFERENCES BASADOS_EN_DATOS.Sede(id_sede),
    CONSTRAINT FK_Curso_Turno FOREIGN KEY (id_turno) REFERENCES BASADOS_EN_DATOS.Turno(id_turno),
    CONSTRAINT FK_Curso_Categoria FOREIGN KEY (id_categoria) REFERENCES BASADOS_EN_DATOS.Categoria(id_categoria),
    CONSTRAINT FK_Curso_Dia FOREIGN KEY (id_dia) REFERENCES BASADOS_EN_DATOS.Dia(id_dia),
    CONSTRAINT FK_Curso_Modulo FOREIGN KEY (id_modulo) REFERENCES BASADOS_EN_DATOS.Modulo(id_modulo)
);

-- Tabla: Encuesta (Relación muchos a muchos entre Categoria y Pregunta)
CREATE TABLE BASADOS_EN_DATOS.Encuesta (
    id_encuesta INT NOT NULL,
    id_codigo_curso INT NOT NULL,
    fecha_registro DATETIME2(6),
    PRIMARY KEY (id_encuesta),
    CONSTRAINT FK_Codigo_Curso FOREIGN KEY (id_codigo_curso) REFERENCES BASADOS_EN_DATOS.Curso(id_codigo_curso)
);

-------------------------------------------------------------------------------------------------------

-- Tabla intermedia entre pregunta y encuesta
CREATE TABLE BASADOS_EN_DATOS.Pregunta_X_Encuesta (
    id_pregunta INT NOT NULL,  -- Clave Foránea a la tabla Pregunta
    id_encuesta INT NOT NULL,  -- Clave Foránea a la tabla Encuesta

    -- Definir la Clave Primaria compuesta
    CONSTRAINT PK_PreguntaXEncuesta PRIMARY KEY (id_pregunta, id_encuesta),

    -- Definir la Clave Foránea hacia la tabla Pregunta
    CONSTRAINT FK_PreguntaXEncuesta_Pregunta
        FOREIGN KEY (id_pregunta)
        REFERENCES BASADOS_EN_DATOS.Pregunta (id_pregunta)
        ON DELETE CASCADE,

    -- Definir la Clave Foránea hacia la tabla Encuesta
    CONSTRAINT FK_PreguntaXEncuesta_Encuesta
        FOREIGN KEY (id_encuesta)
        REFERENCES BASADOS_EN_DATOS.Encuesta (id_encuesta)
        ON DELETE CASCADE
);

-- Tabla: Inscripcion
CREATE TABLE BASADOS_EN_DATOS.Inscripcion (
    id_inscripcion INT PRIMARY KEY,
    legajo INT NOT NULL,
    fecha_inscripcion DATE NOT NULL,
    fecha_respuesta DATE,
    estado NVARCHAR(20) NOT NULL,
    id_codigo_curso INT NOT NULL,
    CONSTRAINT FK_Inscripcion_Alumno FOREIGN KEY (legajo) REFERENCES BASADOS_EN_DATOS.Alumno(legajo),
    CONSTRAINT FK_Inscripcion_Curso FOREIGN KEY (id_codigo_curso) REFERENCES BASADOS_EN_DATOS.Curso(id_codigo_curso),
);

-- Tabla: Final 
CREATE TABLE BASADOS_EN_DATOS.Final (
    id_final INT PRIMARY KEY,
    id_codigo_curso INT NOT NULL,
    fecha DATE NOT NULL,
    hora TIME,
    CONSTRAINT FK_Final_Curso FOREIGN KEY (id_codigo_curso) REFERENCES BASADOS_EN_DATOS.Curso(id_codigo_curso)
);

-- Tabla: Inscripciones_Final
CREATE TABLE BASADOS_EN_DATOS.Inscripciones_Final (
    id_inscripcion INT PRIMARY KEY,
    id_final INT,
    fecha_inscripcion  DATE NOT NULL,
    legajo INT NOT NULL,
    CONSTRAINT FK_InscripcionesFinal_Alumno FOREIGN KEY (legajo) REFERENCES BASADOS_EN_DATOS.Alumno(legajo),
    CONSTRAINT FK_InscripcionesFinal_Final FOREIGN KEY (id_final) REFERENCES BASADOS_EN_DATOS.Final(id_final)
);

-- Tabla: Evaluacion
CREATE TABLE BASADOS_EN_DATOS.Evaluacion (
    id_evaluacion INT IDENTITY(1,1) PRIMARY KEY,
    fecha DATE,
    id_modulo INT NOT NULL,
    CONSTRAINT FK_Evaluacion_Modulo FOREIGN KEY (id_modulo) REFERENCES BASADOS_EN_DATOS.Modulo(id_modulo)
);

-- Tabla: Evaluacion_Alumno (El resultado de la evaluación de un alumno)
CREATE TABLE BASADOS_EN_DATOS.Evaluacion_Alumno (
    id_evaluacion_alumno INT IDENTITY(1,1) PRIMARY KEY,
    id_evaluacion INT NOT NULL,
    legajo INT NOT NULL,
    nota DECIMAL(4, 2),
    instancia NVARCHAR(50),
    presente BIT NOT NULL,
    CONSTRAINT FK_EvalAlumno_Evaluacion FOREIGN KEY (id_evaluacion) REFERENCES BASADOS_EN_DATOS.Evaluacion(id_evaluacion),
    CONSTRAINT FK_EvalAlumno_Alumno FOREIGN KEY (legajo) REFERENCES BASADOS_EN_DATOS.Alumno(legajo)
);

-- Tabla: Evaluacion_Final (Resultado de la evaluación final)
CREATE TABLE BASADOS_EN_DATOS.Evaluacion_Final (
    id_final INT PRIMARY KEY,
    id_profesor INT NOT NULL,
    legajo INT NOT NULL,
    nota DECIMAL(4, 2),
    CONSTRAINT FK_EvalFinal_Final FOREIGN KEY (id_final) REFERENCES BASADOS_EN_DATOS.Final(id_final),
    CONSTRAINT FK_EvalFinal_Profesor FOREIGN KEY (id_profesor) REFERENCES BASADOS_EN_DATOS.Profesor(id_profesor),
    CONSTRAINT FK_EvalFinal_Alumno FOREIGN KEY (legajo) REFERENCES BASADOS_EN_DATOS.Alumno(legajo)
);

-- Tabla: Detalle (Detalle de la factura - Relación 1 a muchos con Factura)
CREATE TABLE BASADOS_EN_DATOS.Detalle (
    id_detalle INT PRIMARY KEY,
    id_codigo_curso INT NOT NULL,
    periodo NVARCHAR(50),

    CONSTRAINT FK_Detalle_Curso FOREIGN KEY (id_codigo_curso) REFERENCES BASADOS_EN_DATOS.Curso(id_codigo_curso)
);

-- Tabla: Factura (Cabecera de la factura)
CREATE TABLE BASADOS_EN_DATOS.Factura (
    nro_factura INT PRIMARY KEY,
    fecha_emision DATE NOT NULL,
    vencimiento DATE,
    legajo INT NOT NULL,
    id_detalle INT NOT NULL,
    importe_final DECIMAL(10, 2) NOT NULL,
    CONSTRAINT FK_Factura_Detalle FOREIGN KEY (id_detalle) REFERENCES BASADOS_EN_DATOS.Detalle(id_detalle),
    CONSTRAINT FK_Factura_Alumno FOREIGN KEY (legajo) REFERENCES BASADOS_EN_DATOS.Alumno(legajo)
);

-- Tabla: Pago (Cabecera del pago)
CREATE TABLE BASADOS_EN_DATOS.Pago (
    id_pago INT IDENTITY(1,1) PRIMARY KEY,
    nro_factura INT NOT NULL,
    fecha DATE NOT NULL,
    importe DECIMAL(10, 2) NOT NULL,
    medio_pago NVARCHAR(50),

    CONSTRAINT FK_Pago_Factura FOREIGN KEY (nro_factura) REFERENCES BASADOS_EN_DATOS.Factura(nro_factura)
);

-- Tabla: Tp
CREATE TABLE BASADOS_EN_DATOS.Tp(
    tp_id INT PRIMARY KEY,
    id_codigo_curso INT NOT NULL,
    fecha DATE, 
    nota INT NOT NULL,

    CONSTRAINT FK_Tp_Curso FOREIGN KEY (id_codigo_curso) REFERENCES BASADOS_EN_DATOS.Curso(id_codigo_curso)
);

-- Tabla: Tp_X_Alumno
CREATE TABLE BASADOS_EN_DATOS.Tp_X_Alumno(
    id_tp INT PRIMARY KEY,
    legajo INT NOT NULL
    
    CONSTRAINT FK_Tp_X_Alumno_Alumno FOREIGN KEY (legajo) REFERENCES BASADOS_EN_DATOS.Alumno(legajo),
    CONSTRAINT FK_Tp_X_Alumno_TP FOREIGN KEY (id_tp) REFERENCES BASADOS_EN_DATOS.Tp(tp_id)
)

-- ================================ STORED PROCEDURES ===============================================
-- SP PROVINCIA
GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Provincia
AS
BEGIN
    INSERT INTO BASADOS_EN_DATOS.Provincia
    SELECT DISTINCT Sede_Localidad
    FROM gd_esquema.Maestra
    WHERE Sede_Localidad IS NOT NULL

END
GO

-- SP LOCALIDAD

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Localidad
AS
BEGIN
    INSERT INTO BASADOS_EN_DATOS.Localidad (localidad, id_provincia)
    SELECT DISTINCT M.Sede_Provincia, P.id_provincia
    FROM gd_esquema.Maestra M
    JOIN BASADOS_EN_DATOS.Provincia P ON P.provincia = M.Sede_Localidad
    WHERE Sede_Provincia IS NOT NULL

END
GO

-- SP TURNO

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Turno
AS
BEGIN
    INSERT INTO BASADOS_EN_DATOS.Turno
    SELECT DISTINCT Curso_Turno
    FROM gd_esquema.Maestra
    WHERE Curso_Turno IS NOT NULL

END
GO

-- SP CATEGORIA

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Categoria
AS
BEGIN
    INSERT INTO BASADOS_EN_DATOS.Categoria
    SELECT DISTINCT Curso_Categoria
    FROM gd_esquema.Maestra
    WHERE Curso_Categoria IS NOT NULL

END
GO

-- SP PREGUNTA
/* GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Pregunta
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Pregunta (cuerpo_pregunta, respuesta)
    SELECT DISTINCT cuerpo_pregunta, respuesta
    FROM (
        SELECT Encuesta_Pregunta1 AS cuerpo_pregunta, CAST(Encuesta_Nota1 AS NVARCHAR) AS respuesta FROM gd_esquema.Maestra WHERE Encuesta_Pregunta1 IS NOT NULL
        UNION ALL
        SELECT Encuesta_Pregunta2, CAST(Encuesta_Nota2 AS NVARCHAR) FROM gd_esquema.Maestra WHERE Encuesta_Pregunta2 IS NOT NULL
        UNION ALL
        SELECT Encuesta_Pregunta3, CAST(Encuesta_Nota3 AS NVARCHAR) FROM gd_esquema.Maestra WHERE Encuesta_Pregunta3 IS NOT NULL
        UNION ALL
        SELECT Encuesta_Pregunta4, CAST(Encuesta_Nota4 AS NVARCHAR) FROM gd_esquema.Maestra WHERE Encuesta_Pregunta4 IS NOT NULL
    ) AS PreguntasUnificadas
    WHERE NOT EXISTS (
        SELECT 1
        FROM BASADOS_EN_DATOS.Pregunta P
        WHERE P.cuerpo_pregunta = PreguntasUnificadas.cuerpo_pregunta
    );
END
GO */


-- SP INSTITUCION

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Institucion
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Institucion (nombre, razon_social, cuit)
    SELECT DISTINCT 
        Institucion_Nombre,
        Institucion_RazonSocial,
        Institucion_Cuit
    FROM gd_esquema.Maestra
    WHERE 
        (Institucion_Nombre IS NOT NULL 
         OR Institucion_RazonSocial IS NOT NULL 
         OR Institucion_Cuit IS NOT NULL)
    AND NOT EXISTS (
            SELECT 1 
            FROM BASADOS_EN_DATOS.Institucion AS i 
            WHERE i.cuit = Institucion_Cuit
        );
END
GO


-- SP SEDE

GO 
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Sede
AS
BEGIN

    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Sede (id_institucion, nombre, direccion, telefono, mail, id_localidad)
    SELECT DISTINCT
        I.id_institucion,
        M.Sede_Nombre,
        M.Sede_Direccion,
        M.Sede_Telefono,
        M.Sede_Mail,
        L.id_localidad
    FROM 
        gd_esquema.Maestra M 
    INNER JOIN 
        BASADOS_EN_DATOS.Institucion I 
        ON M.Institucion_Nombre = I.nombre 
    INNER JOIN
        BASADOS_EN_DATOS.Localidad L
        ON M.Sede_Provincia = L.localidad
        
END
GO        

-- SP ENCUESTA
GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Encuestas
AS
BEGIN 

    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Encuesta(id_codigo_curso, fecha_registro)
    SELECT 

END
GO

-- SP PREGUNTA X ENCUESTA
GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Pregunta_X_Encuesta
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Pregunta_X_Encuesta (id_pregunta, id_encuesta)
    SELECT 
        p.id_pregunta,
        e.id_encuesta
    FROM BASADOS_EN_DATOS.Pregunta AS p
    CROSS JOIN BASADOS_EN_DATOS.Encuesta AS e;
END
GO


-- SP PROFESOR
-- SP ALUMNO
-- SP MODULO
-- SP DIA
-- SP CURSO
-- SP INSCRIPCION
-- SP FINAL
-- SP ISCRIPIONES FINAL
-- SP EVALUACION
-- SP EVALUACION ALUMNO
-- SP EVALUACION FINAL
-- SP DETALLE
-- SP FACTURA
-- SP PAGO
-- SP TP
-- SP TP X ALUMNO


DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS_Migracion 
GO 
CREATE PROCEDURE BASADOS_EN_DATOS_Migracion
AS 
BEGIN
    EXEC BASADOS_EN_DATOS.Migrar_Provincia;
    EXEC BASADOS_EN_DATOS.Migrar_Localidad;
    EXEC BASADOS_EN_DATOS.Migrar_Turno;
    EXEC BASADOS_EN_DATOS.Migrar_Categoria;
    --EXEC BASADOS_EN_DATOS.Migrar_Pregunta;
    --EXEC BASADOS_EN_DATOS.Migrar_Institucion;
    --EXEC BASADOS_EN_DATOS.Migrar_Sede;
    --EXEC BASADOS_EN_DATOS.Migrar_Profesor;
    --EXEC BASADOS_EN_DATOS.Migrar_Alumno;
    --EXEC BASADOS_EN_DATOS.Migrar_Modulo;
    --EXEC BASADOS_EN_DATOS.Migrar_Dia;
    --EXEC BASADOS_EN_DATOS.Migrar_Curso;
    --EXEC BASADOS_EN_DATOS.Migrar_Encuesta;
    --EXEC BASADOS_EN_DATOS.Migrar_Pregunta_X_Encuesta;
    --EXEC BASADOS_EN_DATOS.Migrar_Inscripcion;
    --EXEC BASADOS_EN_DATOS.Migrar_Final;
    --EXEC BASADOS_EN_DATOS.Migrar_Inscripciones_Final;
    --EXEC BASADOS_EN_DATOS.Migrar_Evaluacion;
    --EXEC BASADOS_EN_DATOS.Migrar_Evaluacion_Alumno;
    --EXEC BASADOS_EN_DATOS.Migrar_Evaluacion_Final;
    --EXEC BASADOS_EN_DATOS.Migrar_Detalle;
    --EXEC BASADOS_EN_DATOS.Migrar_Factura;
    --EXEC BASADOS_EN_DATOS.Migrar_Pago;
    --EXEC BASADOS_EN_DATOS.Migrar_Tp;
    --EXEC BASADOS_EN_DATOS.Migrar_Tp_X_Alumno;
END
GO