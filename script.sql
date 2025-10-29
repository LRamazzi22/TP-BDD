-- TODO:
--      HACER SCRIPT PARA MIGRACION
--      NORMALIZAR NOMBRES ENTRE TABLAS Y DER (PARA SER CONSISTENTES)
--      CONSIDERAR CLAVES NATURALES EN TABLAS COMO Dia, Turno Y Categoria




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

    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Pago;                             
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Detalle;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Factura;  
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Evaluacion_Final;     
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Evaluacion_Alumno;    
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Evaluacion;           
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Tp_X_Alumno;          
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Tp;                   
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Pregunta_X_Encuesta;  
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Encuesta;             
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Pregunta;             
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Inscripciones_Final;  
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Final;                
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Inscripcion;          
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Curso_X_Modulo;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Curso;                
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Sede;                 
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Alumno;               
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Profesor;             
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Institucion;    
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Localidad;            
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Provincia;  
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Dia;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Turno;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Categoria;
    DROP TABLE IF EXISTS BASADOS_EN_DATOS.Modulo;
END;
GO

EXEC BASADOS_EN_DATOS.Eliminar_Tablas 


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
    DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migrar_Curso_X_Modulo;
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
    cuerpo_pregunta NVARCHAR(MAX) NOT NULL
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
    legajo BIGINT PRIMARY KEY,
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
    id_dia INT IDENTITY(1,1) PRIMARY KEY,
    dia NVARCHAR(15) NOT NULL UNIQUE
);

-- Tabla: Curso
CREATE TABLE BASADOS_EN_DATOS.Curso (
    codigo_curso BIGINT PRIMARY KEY,
    nombre NVARCHAR(100) NOT NULL,
    descripcion NVARCHAR(100),
    fecha_inicio DATE,
    fecha_fin DATE,
    id_profesor INT NOT NULL,
    id_sede INT NOT NULL,
    id_turno INT NOT NULL,
    id_dia INT NOT NULL,
    id_categoria INT NOT NULL,
    duracion INT,
    precio_mensual DECIMAL(10, 2),
    CONSTRAINT FK_Curso_Profesor FOREIGN KEY (id_profesor) REFERENCES BASADOS_EN_DATOS.Profesor(id_profesor),
    CONSTRAINT FK_Curso_Sede FOREIGN KEY (id_sede) REFERENCES BASADOS_EN_DATOS.Sede(id_sede),
    CONSTRAINT FK_Curso_Turno FOREIGN KEY (id_turno) REFERENCES BASADOS_EN_DATOS.Turno(id_turno),
    CONSTRAINT FK_Curso_Categoria FOREIGN KEY (id_categoria) REFERENCES BASADOS_EN_DATOS.Categoria(id_categoria),
    CONSTRAINT FK_Curso_Dia FOREIGN KEY (id_dia) REFERENCES BASADOS_EN_DATOS.Dia(id_dia)
);

-- Tabla de Enlace: Curso_X_Modulo
CREATE TABLE BASADOS_EN_DATOS.Curso_X_Modulo (
id_curso_x_modulo INT IDENTITY(1,1) PRIMARY KEY,
    codigo_curso BIGINT NOT NULL,
    id_modulo INT NOT NULL,
    
    CONSTRAINT FK_CxM_Curso FOREIGN KEY (codigo_curso) 
        REFERENCES BASADOS_EN_DATOS.Curso(codigo_curso),
        
    CONSTRAINT FK_CxM_Modulo FOREIGN KEY (id_modulo) 
        REFERENCES BASADOS_EN_DATOS.Modulo(id_modulo)
);

-- Tabla: Encuesta (Relación muchos a muchos entre Categoria y Pregunta)
CREATE TABLE BASADOS_EN_DATOS.Encuesta (
    id_encuesta INT IDENTITY(1,1) PRIMARY KEY,
    codigo_curso BIGINT NOT NULL,
    fecha_registro DATETIME2(6),
    observaciones NVARCHAR(max),
    CONSTRAINT FK_Codigo_Curso FOREIGN KEY (codigo_curso) REFERENCES BASADOS_EN_DATOS.Curso(codigo_curso)
);

-- Tabla: Pregunta_X_Encuesta intermedia entre pregunta y encuesta

CREATE TABLE BASADOS_EN_DATOS.Pregunta_X_Encuesta (
    id_pregunta INT NOT NULL,
    id_encuesta INT NOT NULL,
    nota INT NOT NULL,

    CONSTRAINT PK_PreguntaXEncuesta PRIMARY KEY (id_pregunta, id_encuesta),

    CONSTRAINT FK_PreguntaXEncuesta_Pregunta
        FOREIGN KEY (id_pregunta)
        REFERENCES BASADOS_EN_DATOS.Pregunta (id_pregunta)
        ON DELETE CASCADE,

    CONSTRAINT FK_PreguntaXEncuesta_Encuesta
        FOREIGN KEY (id_encuesta)
        REFERENCES BASADOS_EN_DATOS.Encuesta (id_encuesta)
        ON DELETE CASCADE
);

-- Tabla: Inscripcion
CREATE TABLE BASADOS_EN_DATOS.Inscripcion (
    nro_inscripcion INT PRIMARY KEY,
    legajo BIGINT NOT NULL,
    fecha_inscripcion DATE NOT NULL,
    fecha_respuesta DATE,
    estado NVARCHAR(20) NOT NULL,
    codigo_curso BIGINT NOT NULL,
    CONSTRAINT FK_Inscripcion_Alumno FOREIGN KEY (legajo) REFERENCES BASADOS_EN_DATOS.Alumno(legajo),
    CONSTRAINT FK_Inscripcion_Curso FOREIGN KEY (codigo_curso) REFERENCES BASADOS_EN_DATOS.Curso(codigo_curso),
);

-- Tabla: Final 
CREATE TABLE BASADOS_EN_DATOS.Final (
    id_final INT IDENTITY(1,1) PRIMARY KEY,
    codigo_curso BIGINT NOT NULL,
    fecha DATE NOT NULL,
    hora TIME,
    descripcion NVARCHAR(255),
    CONSTRAINT FK_Final_Curso FOREIGN KEY (codigo_curso) REFERENCES BASADOS_EN_DATOS.Curso(codigo_curso)
);

-- Tabla: Inscripciones_Final
CREATE TABLE BASADOS_EN_DATOS.Inscripciones_Final (
    nro_inscripcion INT PRIMARY KEY,
    id_final INT,
    fecha_inscripcion  DATE NOT NULL,
    legajo BIGINT NOT NULL,
    CONSTRAINT FK_InscripcionesFinal_Alumno FOREIGN KEY (legajo) REFERENCES BASADOS_EN_DATOS.Alumno(legajo),
    CONSTRAINT FK_InscripcionesFinal_Final FOREIGN KEY (id_final) REFERENCES BASADOS_EN_DATOS.Final(id_final)
);

-- Tabla: Evaluacion
CREATE TABLE BASADOS_EN_DATOS.Evaluacion (
    id_evaluacion INT IDENTITY(1,1) PRIMARY KEY,
    id_curso_modulo INT NOT NULL,
    fecha DATE,
    instancia NVARCHAR(50),
    CONSTRAINT FK_Evaluacion_CursoModulo FOREIGN KEY (id_curso_modulo) 
    REFERENCES BASADOS_EN_DATOS.Curso_X_Modulo(id_curso_x_modulo)
);

-- Tabla: Evaluacion_Alumno
CREATE TABLE BASADOS_EN_DATOS.Evaluacion_Alumno (
    id_evaluacion_alumno INT IDENTITY(1,1) PRIMARY KEY,
    id_evaluacion INT NOT NULL,
    legajo BIGINT NOT NULL,
    nota DECIMAL(4, 2),
    presente BIT NOT NULL,
    CONSTRAINT FK_EvalAlumno_Evaluacion FOREIGN KEY (id_evaluacion) REFERENCES BASADOS_EN_DATOS.Evaluacion(id_evaluacion),
    CONSTRAINT FK_EvalAlumno_Alumno FOREIGN KEY (legajo) REFERENCES BASADOS_EN_DATOS.Alumno(legajo)
);

-- Tabla: Evaluacion_Final 
CREATE TABLE BASADOS_EN_DATOS.Evaluacion_Final (
    id_evaluacion_final INT IDENTITY(1,1) PRIMARY KEY,
    id_final INT NOT NULL,
    id_profesor INT NOT NULL,
    legajo BIGINT NOT NULL,
    nota DECIMAL(4, 2),
    presente BIT NOT NULL,
    CONSTRAINT FK_EvalFinal_Final FOREIGN KEY (id_final) REFERENCES BASADOS_EN_DATOS.Final(id_final),
    CONSTRAINT FK_EvalFinal_Profesor FOREIGN KEY (id_profesor) REFERENCES BASADOS_EN_DATOS.Profesor(id_profesor),
    CONSTRAINT FK_EvalFinal_Alumno FOREIGN KEY (legajo) REFERENCES BASADOS_EN_DATOS.Alumno(legajo)
);

-- Tabla: Factura 
CREATE TABLE BASADOS_EN_DATOS.Factura (
    nro_factura BIGINT PRIMARY KEY,
    fecha_emision DATE NOT NULL,
    vencimiento DATE,
    legajo BIGINT NOT NULL,
    importe_final DECIMAL(10, 2) NOT NULL,
    CONSTRAINT FK_Factura_Alumno FOREIGN KEY (legajo) REFERENCES BASADOS_EN_DATOS.Alumno(legajo)
);

-- Tabla: Detalle 
CREATE TABLE BASADOS_EN_DATOS.Detalle (
    id_detalle INT IDENTITY(1,1) PRIMARY KEY,
    nro_factura BIGINT,
    codigo_curso BIGINT NOT NULL,
    periodo_anio NVARCHAR(50),
    periodo_mes NVARCHAR(50),
    importe_detalle DECIMAL(10, 2) NOT NULL 
    CONSTRAINT FK_Detalle_Curso FOREIGN KEY (codigo_curso) REFERENCES BASADOS_EN_DATOS.Curso(codigo_curso),
    CONSTRAINT FK_Detalle_Factura FOREIGN KEY (nro_factura) REFERENCES BASADOS_EN_DATOS.Factura(nro_factura)  
);

-- Tabla: Pago 
CREATE TABLE BASADOS_EN_DATOS.Pago (
    id_pago INT IDENTITY(1,1) PRIMARY KEY,
    nro_factura BIGINT NOT NULL,
    fecha DATE NOT NULL,
    importe DECIMAL(10, 2) NOT NULL,
    medio_pago NVARCHAR(50),

    CONSTRAINT FK_Pago_Factura FOREIGN KEY (nro_factura) REFERENCES BASADOS_EN_DATOS.Factura(nro_factura)
);

-- Tabla: Tp
CREATE TABLE BASADOS_EN_DATOS.Tp(
    tp_id INT IDENTITY(1,1) PRIMARY KEY,
    codigo_curso BIGINT NOT NULL,
    fecha DATE, 
    nota INT NOT NULL,

    CONSTRAINT FK_Tp_Curso FOREIGN KEY (codigo_curso) REFERENCES BASADOS_EN_DATOS.Curso(codigo_curso)
);

-- Tabla: Tp_X_Alumno

CREATE TABLE BASADOS_EN_DATOS.Tp_X_Alumno (
    id_tp INT NOT NULL,
    legajo BIGINT NOT NULL,

    CONSTRAINT PK_TpXAlumno PRIMARY KEY (id_tp, legajo),
    CONSTRAINT FK_Tp_X_Alumno_Alumno FOREIGN KEY (legajo) REFERENCES BASADOS_EN_DATOS.Alumno(legajo),
    CONSTRAINT FK_Tp_X_Alumno_TP FOREIGN KEY (id_tp) REFERENCES BASADOS_EN_DATOS.Tp(tp_id)
);

-- ================================ STORED PROCEDURES ===============================================

-- SP PROVINCIA

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Provincia
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Provincia (provincia)
    SELECT DISTINCT provincia
    FROM (
        
        SELECT Sede_Localidad AS provincia -- CAMBIAR SI SE CORRIGE LA TABLA MAESTRA
        FROM gd_esquema.Maestra WHERE Sede_Localidad IS NOT NULL
        
        UNION
        
        SELECT Alumno_Provincia AS provincia
        FROM gd_esquema.Maestra WHERE Alumno_Provincia IS NOT NULL
        
        UNION
        
        SELECT Profesor_Provincia AS provincia
        FROM gd_esquema.Maestra WHERE Profesor_Provincia IS NOT NULL
    ) AS provincias

END;
GO


-- SP LOCALIDAD

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Localidad
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Localidad (localidad, id_provincia)
    SELECT DISTINCT L.localidad, P.id_provincia
    FROM (
        SELECT Sede_Provincia AS localidad, Sede_Localidad AS provincia -- CAMBIAR SI SE CORRIGE LA TABLA MAESTRA
        FROM gd_esquema.Maestra WHERE Sede_Provincia IS NOT NULL AND Sede_Localidad IS NOT NULL
        
        UNION
        
        SELECT Alumno_Localidad AS localidad, Alumno_Provincia AS provincia
        FROM gd_esquema.Maestra WHERE Alumno_Localidad IS NOT NULL AND Alumno_Provincia IS NOT NULL
        
        UNION
        
        SELECT Profesor_Localidad AS localidad, Profesor_Provincia AS provincia
        FROM gd_esquema.Maestra WHERE Profesor_Localidad IS NOT NULL AND Profesor_Provincia IS NOT NULL
    ) AS L
    INNER JOIN BASADOS_EN_DATOS.Provincia AS P
        ON P.provincia = L.provincia
    WHERE NOT EXISTS (
        SELECT 1 
        FROM BASADOS_EN_DATOS.Localidad T
        WHERE 
            T.localidad = L.localidad 
            AND T.id_provincia = P.id_provincia
    );
END;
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

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Pregunta
AS
BEGIN
    SET NOCOUNT ON;

    WITH PreguntasConsolidadas AS (
        SELECT Encuesta_Pregunta1 AS cuerpo_pregunta FROM gd_esquema.Maestra WHERE Encuesta_Pregunta1 IS NOT NULL
        UNION 
        SELECT Encuesta_Pregunta2 FROM gd_esquema.Maestra WHERE Encuesta_Pregunta2 IS NOT NULL
        UNION 
        SELECT Encuesta_Pregunta3 FROM gd_esquema.Maestra WHERE Encuesta_Pregunta3 IS NOT NULL
        UNION 
        SELECT Encuesta_Pregunta4 FROM gd_esquema.Maestra WHERE Encuesta_Pregunta4 IS NOT NULL
    )
    INSERT INTO BASADOS_EN_DATOS.Pregunta (cuerpo_pregunta)
    SELECT DISTINCT
        PC.cuerpo_pregunta
    FROM PreguntasConsolidadas PC
END
GO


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
        BASADOS_EN_DATOS.Provincia P
        ON M.Sede_Localidad = P.provincia
    INNER JOIN
        BASADOS_EN_DATOS.Localidad L
        ON M.Sede_Provincia = L.localidad 
        AND P.id_provincia = L.id_provincia 
    WHERE
        M.Sede_Nombre IS NOT NULL
END
GO    

-- SP ENCUESTA

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Encuesta
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Encuesta (
        codigo_curso, fecha_registro, observaciones)
    SELECT DISTINCT
        M.Curso_Codigo, 
        M.Encuesta_FechaRegistro,
        M.Encuesta_Observacion
    FROM gd_esquema.Maestra M
    INNER JOIN BASADOS_EN_DATOS.Curso C 
        ON C.codigo_curso = M.Curso_Codigo
    WHERE 
        M.Encuesta_FechaRegistro IS NOT NULL
END
GO

-- SP PREGUNTA X ENCUESTA

GO
CREATE OR ALTER PROCEDURE BASADOS_EN_DATOS.Migrar_Pregunta_X_Encuesta
AS
BEGIN
    SET NOCOUNT ON;

    WITH ResultadosConsolidados AS (
        SELECT E.id_encuesta, M.Encuesta_Pregunta1 AS pregunta_desc, M.Encuesta_Nota1 AS nota_obtenida
        FROM gd_esquema.Maestra M
        INNER JOIN BASADOS_EN_DATOS.Encuesta E
            ON E.codigo_curso = M.Curso_Codigo AND E.fecha_registro = M.Encuesta_FechaRegistro
        WHERE M.Encuesta_Pregunta1 IS NOT NULL AND M.Encuesta_Nota1 IS NOT NULL

        UNION ALL 

        SELECT E.id_encuesta, M.Encuesta_Pregunta2, M.Encuesta_Nota2
        FROM gd_esquema.Maestra M
        INNER JOIN BASADOS_EN_DATOS.Encuesta E
            ON E.codigo_curso = M.Curso_Codigo AND E.fecha_registro = M.Encuesta_FechaRegistro
        WHERE M.Encuesta_Pregunta2 IS NOT NULL AND M.Encuesta_Nota2 IS NOT NULL
        
        UNION ALL 

        SELECT E.id_encuesta, M.Encuesta_Pregunta3, M.Encuesta_Nota3
        FROM gd_esquema.Maestra M
        INNER JOIN BASADOS_EN_DATOS.Encuesta E
            ON E.codigo_curso = M.Curso_Codigo AND E.fecha_registro = M.Encuesta_FechaRegistro
        WHERE M.Encuesta_Pregunta3 IS NOT NULL AND M.Encuesta_Nota3 IS NOT NULL

        UNION ALL 

        SELECT E.id_encuesta, M.Encuesta_Pregunta4, M.Encuesta_Nota4
        FROM gd_esquema.Maestra M
        INNER JOIN BASADOS_EN_DATOS.Encuesta E
            ON E.codigo_curso = M.Curso_Codigo AND E.fecha_registro = M.Encuesta_FechaRegistro
        WHERE M.Encuesta_Pregunta4 IS NOT NULL AND M.Encuesta_Nota4 IS NOT NULL
    ),
    
    ResultadosUnicos AS (
        SELECT 
            RC.id_encuesta,
            P.id_pregunta,
            MAX(RC.nota_obtenida) AS nota_final
        FROM ResultadosConsolidados RC
        INNER JOIN BASADOS_EN_DATOS.Pregunta P 
            ON P.cuerpo_pregunta = RC.pregunta_desc
        GROUP BY RC.id_encuesta, P.id_pregunta
    )
    
    INSERT INTO BASADOS_EN_DATOS.Pregunta_X_Encuesta (id_encuesta, id_pregunta, nota)
    SELECT 
        RU.id_encuesta,
        RU.id_pregunta,
        RU.nota_final
    FROM ResultadosUnicos RU
    WHERE NOT EXISTS (
        SELECT 1 FROM BASADOS_EN_DATOS.Pregunta_X_Encuesta PXE
        WHERE PXE.id_encuesta = RU.id_encuesta
          AND PXE.id_pregunta = RU.id_pregunta)
END
GO

-- SP PROFESOR

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Profesor
AS
BEGIN

    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Profesor(nombre, apellido, dni, direccion, id_localidad, fecha_nacimiento, mail, telefono)
    SELECT DISTINCT
        M.Profesor_nombre AS nombre,
        M.Profesor_Apellido AS apellido,
        M.Profesor_Dni AS dni,
        M.Profesor_Direccion AS direccion,
        L.id_localidad AS id_localidad,
        M.Profesor_FechaNacimiento AS fecha_nacimiento,
        M.Profesor_Mail AS mail,
        M.Profesor_Telefono AS telefono
    FROM 
        gd_esquema.Maestra M
    INNER JOIN
        BASADOS_EN_DATOS.Provincia P
        ON P.provincia = M.Profesor_Provincia
    INNER JOIN
        BASADOS_EN_DATOS.Localidad L
        ON L.localidad = M.Profesor_Localidad
        AND L.id_provincia = P.id_provincia
    WHERE M.Profesor_Dni IS NOT NULL
        
END
GO    

-- SP ALUMNO

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Alumno
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Alumno (
        legajo,
        nombre,
        apellido,
        dni,
        id_localidad,
        direccion,
        fecha_nacimiento,
        telefono
    )
    SELECT DISTINCT
        M.Alumno_Legajo,
        M.Alumno_Nombre,
        M.Alumno_Apellido,
        M.Alumno_Dni,
        L.id_localidad,
        M.Alumno_Direccion,
        M.Alumno_FechaNacimiento,
        M.Alumno_Telefono
    FROM gd_esquema.Maestra M
    INNER JOIN BASADOS_EN_DATOS.Provincia P 
        ON P.provincia = M.Alumno_Provincia
    INNER JOIN BASADOS_EN_DATOS.Localidad L 
        ON L.localidad = M.Alumno_Localidad
        AND L.id_provincia = P.id_provincia
        
    WHERE M.Alumno_Legajo IS NOT NULL
END
GO  

-- SP MODULO

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Modulo
AS
BEGIN

    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Modulo(nombre_modulo, descripcion)
    SELECT DISTINCT
        M.Modulo_Nombre,
        M.Modulo_Descripcion
    FROM 
        gd_esquema.Maestra M
    WHERE M.Modulo_Nombre IS NOT NULL
END
GO  

-- SP DIA

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Dia
AS
BEGIN

    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Dia(dia)
    SELECT DISTINCT
        M.Curso_Dia
    FROM 
        gd_esquema.Maestra M
    WHERE M.Curso_Dia IS NOT NULL   
 
END
GO 

-- SP CURSO

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Curso
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Curso (
        codigo_curso,
        nombre,
        descripcion,
        fecha_inicio,
        fecha_fin,
        id_profesor,
        id_sede,
        id_turno,
        id_dia,
        id_categoria,
        duracion,
        precio_mensual
    )
     SELECT DISTINCT
        M.Curso_Codigo,
        M.Curso_Nombre,
        M.Curso_Descripcion,
        M.Curso_FechaInicio,
        M.Curso_FechaFin,
        P.id_profesor,
        S.id_sede,
        T.id_turno,
        D.id_dia,
        C.id_categoria,
        M.Curso_DuracionMeses,
        M.Curso_PrecioMensual
    FROM 
        gd_esquema.Maestra M
    INNER JOIN 
        BASADOS_EN_DATOS.Profesor P ON M.Profesor_Dni = P.dni
    INNER JOIN 
        BASADOS_EN_DATOS.Sede S ON M.Sede_Direccion = S.direccion
    INNER JOIN 
        BASADOS_EN_DATOS.Turno T ON M.Curso_Turno = T.turno
    INNER JOIN 
        BASADOS_EN_DATOS.Dia D ON M.Curso_Dia = D.dia
    INNER JOIN 
        BASADOS_EN_DATOS.Categoria C ON M.Curso_Categoria = C.categoria
END
GO

-- SP CURSO_X_MODULO

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Curso_X_Modulo
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Curso_X_Modulo (codigo_curso, id_modulo)
    SELECT DISTINCT
        M.Curso_Codigo,
        MO.id_modulo
    FROM
        gd_esquema.Maestra M
    INNER JOIN
        BASADOS_EN_DATOS.Modulo MO
        ON M.Modulo_Nombre = MO.nombre_modulo
    WHERE
        M.Curso_Codigo IS NOT NULL
        AND M.Modulo_Nombre IS NOT NULL
        AND EXISTS (SELECT 1 FROM BASADOS_EN_DATOS.Curso C WHERE C.codigo_curso = M.Curso_Codigo)
        AND NOT EXISTS (
            SELECT 1
            FROM BASADOS_EN_DATOS.Curso_X_Modulo CXM
            WHERE
                CXM.codigo_curso = M.Curso_Codigo
                AND CXM.id_modulo = MO.id_modulo
        );
END
GO

-- SP INSCRIPCION

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Inscripcion
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Inscripcion (
        nro_inscripcion,
        legajo,
        fecha_inscripcion,
        fecha_respuesta,
        estado,
        codigo_curso
    )
    SELECT DISTINCT
        M.Inscripcion_Numero,
        M.Alumno_Legajo,
        M.Inscripcion_Fecha,
        M.Inscripcion_FechaRespuesta,
        M.Inscripcion_Estado,
        M.Curso_Codigo
    FROM gd_esquema.Maestra M

    INNER JOIN BASADOS_EN_DATOS.Alumno A ON A.legajo = M.Alumno_Legajo
    INNER JOIN BASADOS_EN_DATOS.Curso C ON C.codigo_curso = M.Curso_Codigo
    WHERE
        M.Inscripcion_Numero IS NOT NULL AND
        M.Inscripcion_Fecha IS NOT NULL 
        AND M.Inscripcion_Estado IS NOT NULL
END
GO

-- SP FINAL
GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Final
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Final (codigo_curso, fecha, hora, descripcion)
    SELECT DISTINCT
        C.codigo_curso,
        TRY_CAST(M.Examen_Final_Fecha AS DATETIME) AS fecha, 
        TRY_CAST(M.Examen_Final_Hora AS TIME) AS hora,
        M.Examen_Final_Descripcion AS descripcion
    FROM 
        gd_esquema.Maestra AS M
    INNER JOIN 
        BASADOS_EN_DATOS.Curso AS C 
        ON M.Curso_Nombre = C.nombre
    WHERE 
        M.Examen_Final_Fecha IS NOT NULL
        AND TRY_CAST(M.Examen_Final_Fecha AS DATETIME) IS NOT NULL;
END
GO
-- SP INSCRIPCIONES FINAL

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Inscripciones_Final
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Inscripciones_Final (nro_inscripcion, id_final, fecha_inscripcion, legajo)
    SELECT DISTINCT
        M.Inscripcion_Final_Nro,
        F.id_final,
        TRY_CAST(M.Inscripcion_Final_Fecha AS DATE) AS fecha_inscripcion,
        M.Alumno_Legajo
    FROM gd_esquema.Maestra M
    INNER JOIN BASADOS_EN_DATOS.Curso C
        ON M.Curso_Nombre = C.nombre
    INNER JOIN BASADOS_EN_DATOS.Final F
        ON F.codigo_curso = C.codigo_curso
        AND TRY_CAST(M.Examen_Final_Fecha AS DATE) = F.fecha
    WHERE 
        M.Examen_Final_Fecha IS NOT NULL
        AND M.Inscripcion_Final_Fecha IS NOT NULL
        AND M.Alumno_Legajo IS NOT NULL
        AND TRY_CAST(M.Inscripcion_Final_Fecha AS DATE) IS NOT NULL;
END
GO

-- SP EVALUACION


GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Evaluacion 
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Evaluacion (
        id_curso_modulo, 
        fecha, 
        instancia
    )
    SELECT DISTINCT
        CXM.id_curso_x_modulo,
        M.Evaluacion_Curso_fechaEvaluacion,
        M.Evaluacion_Curso_Instancia
    FROM gd_esquema.Maestra M
    INNER JOIN BASADOS_EN_DATOS.Curso C
        ON M.Curso_Codigo = C.codigo_curso
    INNER JOIN BASADOS_EN_DATOS.Modulo MO
        ON M.Modulo_Nombre = MO.nombre_modulo
    INNER JOIN BASADOS_EN_DATOS.Curso_X_Modulo CXM
        ON CXM.codigo_curso = C.codigo_curso
        AND CXM.id_modulo = MO.id_modulo
    WHERE M.Evaluacion_Curso_fechaEvaluacion IS NOT NULL
END
GO 

-- SP EVALUACION ALUMNO

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Evaluacion_Alumno
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Evaluacion_Alumno (id_evaluacion, legajo, nota, presente)
    SELECT DISTINCT
        E.id_evaluacion,
        A.legajo,
        M.Evaluacion_Curso_Nota,
        M.Evaluacion_Curso_Presente
    FROM gd_esquema.Maestra M
    INNER JOIN BASADOS_EN_DATOS.Alumno A
        ON A.legajo = M.Alumno_Legajo
    INNER JOIN BASADOS_EN_DATOS.Curso C
        ON C.codigo_curso = M.Curso_Codigo
    INNER JOIN BASADOS_EN_DATOS.Modulo MO
        ON MO.nombre_modulo = M.Modulo_Nombre
    INNER JOIN BASADOS_EN_DATOS.Curso_X_Modulo CM
        ON CM.codigo_curso = C.codigo_curso 
       AND CM.id_modulo = MO.id_modulo
    INNER JOIN BASADOS_EN_DATOS.Evaluacion E
        ON E.id_curso_modulo = CM.id_curso_x_modulo
       AND E.fecha = M.Evaluacion_Curso_fechaEvaluacion
       AND E.instancia = M.Evaluacion_Curso_Instancia
    WHERE M.Evaluacion_Curso_fechaEvaluacion IS NOT NULL
      AND M.Evaluacion_Curso_Instancia IS NOT NULL
      AND M.Modulo_Nombre IS NOT NULL
END
GO

-- SP EVALUACION FINAL


GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Evaluacion_Final
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Evaluacion_Final
        (id_final, id_profesor, legajo, nota, presente)
    SELECT DISTINCT
        F.id_final,
        P.id_profesor,
        A.legajo,
        M.Evaluacion_Final_Nota,
        M.Evaluacion_Final_Presente
    FROM gd_esquema.Maestra M
    INNER JOIN BASADOS_EN_DATOS.Alumno A ON A.legajo = M.Alumno_Legajo
    INNER JOIN BASADOS_EN_DATOS.Profesor P ON P.dni = M.Profesor_Dni
    INNER JOIN BASADOS_EN_DATOS.Final F 
        ON F.fecha = M.Examen_Final_Fecha AND F.hora = M.Examen_Final_Hora
    INNER JOIN BASADOS_EN_DATOS.Inscripciones_Final I 
        ON I.id_final = F.id_final AND I.legajo = A.legajo
    WHERE M.Examen_Final_Fecha IS NOT NULL
        AND M.Evaluacion_Final_Presente IS NOT NULL
END
GO


-- SP DETALLE

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Detalle
AS
BEGIN

    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Detalle(
        nro_factura, codigo_curso, periodo_anio, periodo_mes, importe_detalle
    )
    SELECT DISTINCT
        M.Factura_Numero,
        M.Curso_Codigo,
        M.Periodo_Anio,
        M.Periodo_Mes,
        M.Detalle_Factura_Importe
    FROM 
        gd_esquema.Maestra M
    INNER JOIN BASADOS_EN_DATOS.Factura F ON F.nro_factura = M.Factura_Numero
    INNER JOIN BASADOS_EN_DATOS.Curso C ON C.codigo_curso = M.Curso_Codigo
    WHERE 
        M.Factura_Numero IS NOT NULL
        AND M.Curso_Codigo IS NOT NULL
        AND M.Detalle_Factura_Importe IS NOT NULL
        AND M.Periodo_Anio IS NOT NULL
        AND M.Periodo_Mes IS NOT NULL
END
GO 


-- SP FACTURA

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Factura
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Factura (
        nro_factura,
        fecha_emision,
        vencimiento,
        legajo,
        importe_final
    )
    SELECT DISTINCT
        M.Factura_Numero,
        M.Factura_FechaEmision,
        M.Factura_FechaVencimiento,
        A.legajo,
        M.Factura_Total
    FROM gd_esquema.Maestra M
    INNER JOIN BASADOS_EN_DATOS.Alumno A 
        ON M.Alumno_Legajo = A.legajo
    WHERE M.Factura_Numero IS NOT NULL
END
GO

-- SP PAGO

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Pago
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Pago (
        nro_factura,
        fecha,
        importe,
        medio_pago
    )
    SELECT DISTINCT
        F.nro_factura,
        M.Pago_Fecha,
        M.Pago_Importe,
        M.Pago_MedioPago
    FROM gd_esquema.Maestra M
    INNER JOIN BASADOS_EN_DATOS.Factura F
        ON F.nro_factura = M.Factura_Numero
    WHERE M.Pago_Fecha IS NOT NULL
      AND M.Pago_Importe IS NOT NULL
      AND M.Factura_Numero IS NOT NULL
END
GO


-- SP TP

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Tp
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Tp(codigo_curso, fecha, nota)
    SELECT DISTINCT 
        C.codigo_curso,
        M.Trabajo_Practico_FechaEvaluacion,
        M.Trabajo_Practico_Nota
    FROM gd_esquema.Maestra M
    JOIN BASADOS_EN_DATOS.Curso C ON C.codigo_curso = M.Curso_Codigo
    WHERE M.Trabajo_Practico_FechaEvaluacion IS NOT NULL
END
GO

-- SP TP X ALUMNO

GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migrar_Tp_X_Alumno
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO BASADOS_EN_DATOS.Tp_X_Alumno(id_tp, legajo)
    SELECT DISTINCT
        T.tp_id,
        M.Alumno_Legajo
    FROM gd_esquema.Maestra M
    INNER JOIN BASADOS_EN_DATOS.Tp T 
        ON T.codigo_curso = M.Curso_Codigo
        AND T.fecha = M.Trabajo_Practico_FechaEvaluacion
        AND T.nota = M.Trabajo_Practico_Nota
    INNER JOIN BASADOS_EN_DATOS.Alumno A 
        ON A.legajo = M.Alumno_Legajo
    WHERE 
        M.Alumno_Legajo IS NOT NULL 
END
GO

-- ================== MIGRACION =======================================

DROP PROCEDURE IF EXISTS BASADOS_EN_DATOS.Migracion 
GO
CREATE PROCEDURE BASADOS_EN_DATOS.Migracion
AS 
BEGIN

    EXEC BASADOS_EN_DATOS.Migrar_Provincia;
    EXEC BASADOS_EN_DATOS.Migrar_Localidad;
    EXEC BASADOS_EN_DATOS.Migrar_Turno;
    EXEC BASADOS_EN_DATOS.Migrar_Categoria;
    EXEC BASADOS_EN_DATOS.Migrar_Institucion;
    EXEC BASADOS_EN_DATOS.Migrar_Modulo;
    EXEC BASADOS_EN_DATOS.Migrar_Dia;
    EXEC BASADOS_EN_DATOS.Migrar_Sede;
    EXEC BASADOS_EN_DATOS.Migrar_Profesor;
    EXEC BASADOS_EN_DATOS.Migrar_Alumno;
    EXEC BASADOS_EN_DATOS.Migrar_Curso;
    EXEC BASADOS_EN_DATOS.Migrar_Curso_X_Modulo;
    EXEC BASADOS_EN_DATOS.Migrar_Pregunta;
    EXEC BASADOS_EN_DATOS.Migrar_Encuesta;
    EXEC BASADOS_EN_DATOS.Migrar_Pregunta_X_Encuesta;
    EXEC BASADOS_EN_DATOS.Migrar_Inscripcion;
    EXEC BASADOS_EN_DATOS.Migrar_Final;
    EXEC BASADOS_EN_DATOS.Migrar_Inscripciones_Final;
    EXEC BASADOS_EN_DATOS.Migrar_Evaluacion;
    EXEC BASADOS_EN_DATOS.Migrar_Evaluacion_Alumno;
    EXEC BASADOS_EN_DATOS.Migrar_Evaluacion_Final;  
    EXEC BASADOS_EN_DATOS.Migrar_Tp; 
    EXEC BASADOS_EN_DATOS.Migrar_Tp_X_Alumno; 
    EXEC BASADOS_EN_DATOS.Migrar_Factura;
    EXEC BASADOS_EN_DATOS.Migrar_Detalle;
    EXEC BASADOS_EN_DATOS.Migrar_Pago;
END
GO

--Comentar para no correr
EXEC BASADOS_EN_DATOS.Migracion
