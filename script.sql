-- Decisiones tomadas: 
    -- id autogenerados para algunas tablas y otras no
    -- le sacamos la pk como nombre a la sede y a el módulo y les otorgamos un id nu 
    -- Vamos a crear procedimientos almacenados para la migración de los datos

-- TODO:
--      HACER SCRIPT PARA MIGRACION
--      NORMALIZAR NOMBRES ENTRE TABLAS Y DER (PARA SER CONSISTENTES)


IF NOT EXISTS(SELECT * FROM sys.databases WHERE name = 'BASADOS_EN_DATOS')
  BEGIN
    CREATE DATABASE [BASADOS_EN_DATOS]


    END
    GO
       USE [BASADOS_EN_DATOS]
    GO


-- ######################################################################
-- #                     1. TABLAS                                      #
-- ######################################################################

-- Tabla: Provincia
CREATE TABLE Provincia (
    id_provincia INT IDENTITY(1,1) PRIMARY KEY,
    provincia NVARCHAR(100) NOT NULL UNIQUE
);

-- Tabla: Localidad
CREATE TABLE Localidad (
    id_localidad INT IDENTITY(1,1) PRIMARY KEY,
    localidad NVARCHAR(100) NOT NULL,
    id_provincia INT NOT NULL,
    CONSTRAINT FK_Localidad_Provincia FOREIGN KEY (id_provincia) REFERENCES Provincia(id_provincia)
);

-- Tabla: Turno
CREATE TABLE Turno (
    id_turno INT IDENTITY(1,1) PRIMARY KEY, 
    turno NVARCHAR(50) NOT NULL UNIQUE
);

-- Tabla: Categoria
CREATE TABLE Categoria (
    id_categoria INT IDENTITY(1,1) PRIMARY KEY,
    categoria NVARCHAR(100) NOT NULL UNIQUE
);

-- Tabla: Pregunta
CREATE TABLE Pregunta (
    id_pregunta INT IDENTITY(1,1) PRIMARY KEY,
    cuerpo_pregunta NVARCHAR(MAX) NOT NULL,
    respuesta NVARCHAR(MAX)
);

-- Tabla: Institucion
CREATE TABLE Institucion (
    id_institucion INT IDENTITY(1,1) PRIMARY KEY,
    nombre NVARCHAR(255) NOT NULL,
    razon_social NVARCHAR(255) NOT NULL,
    cuit NVARCHAR(255) NOT NULL,
);

-- Tabla: Sede
CREATE TABLE Sede (
    id_sede INT IDENTITY(1,1) PRIMARY KEY,
    id_institucion INT NOT NULL,
    nombre NVARCHAR(150) NOT NULL,
    direccion NVARCHAR(255) NOT NULL,
    telefono NVARCHAR(50),
    mail NVARCHAR(100),
    id_localidad INT NOT NULL,
    CONSTRAINT FK_Sede_Institucion FOREIGN KEY (id_institucion) REFERENCES Institucion(id_institucion),
    CONSTRAINT FK_Sede_Localidad FOREIGN KEY (id_localidad) REFERENCES Localidad(id_localidad)
);

-- Tabla: Profesor
CREATE TABLE Profesor (
    id_profesor INT IDENTITY(1,1) PRIMARY KEY,
    nombre NVARCHAR(100) NOT NULL,
    apellido NVARCHAR(100) NOT NULL,
    dni NVARCHAR(20) NOT NULL UNIQUE,
    direccion NVARCHAR(255) NOT NULL,
    id_localidad INT NOT NULL,
    fecha_nacimiento DATE,
    mail NVARCHAR(100),
    telefono NVARCHAR(50),
    CONSTRAINT FK_Profesor_Localidad FOREIGN KEY (id_localidad) REFERENCES Localidad(id_localidad)
);

-- Tabla: Alumno
CREATE TABLE Alumno (
    legajo INT PRIMARY KEY,
    nombre NVARCHAR(100) NOT NULL,
    apellido NVARCHAR(100) NOT NULL,
    dni NVARCHAR(20) NOT NULL UNIQUE,
    id_localidad INT NOT NULL,
    direccion NVARCHAR(255) NOT NULL,
    fecha_nacimiento DATE,
    telefono NVARCHAR(50),
    CONSTRAINT FK_Alumno_Localidad FOREIGN KEY (id_localidad) REFERENCES Localidad(id_localidad)
);


-- Tabla: Modulo
CREATE TABLE Modulo (
    id_modulo INT IDENTITY(1,1) PRIMARY KEY,
    nombre_modulo NVARCHAR(100) NOT NULL,
    descripcion NVARCHAR(255)
);

-- Tabla: Dia
CREATE TABLE Dia (
    id_dia INT PRIMARY KEY,
    dia NVARCHAR(15) NOT NULL UNIQUE
);

-- Tabla: Curso
CREATE TABLE Curso (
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
    CONSTRAINT FK_Curso_Profesor FOREIGN KEY (id_profesor) REFERENCES Profesor(id_profesor),
    CONSTRAINT FK_Curso_Sede FOREIGN KEY (id_sede) REFERENCES Sede(id_sede),
    CONSTRAINT FK_Curso_Turno FOREIGN KEY (id_turno) REFERENCES Turno(id_turno),
    CONSTRAINT FK_Curso_Categoria FOREIGN KEY (id_categoria) REFERENCES Categoria(id_categoria),
    CONSTRAINT FK_Curso_Dia FOREIGN KEY (id_dia) REFERENCES Dia(id_dia),
    CONSTRAINT FK_Curso_Modulo FOREIGN KEY (id_modulo) REFERENCES Modulo(id_modulo)
);

-- Tabla: Encuesta (Relación muchos a muchos entre Categoria y Pregunta)
CREATE TABLE Encuesta (
    id_encuesta INT NOT NULL,
    id_codigo_curso INT NOT NULL,
    observaciones NVARCHAR(MAX),
    PRIMARY KEY (id_encuesta),
    CONSTRAINT FK_Codigo_Curso FOREIGN KEY (id_codigo_curso) REFERENCES Curso(id_codigo_curso)
);

-- Tabla intermedia entre pregunta y encuesta
CREATE TABLE Pregunta_X_Encuesta (
    id_pregunta INT NOT NULL,  -- Clave Foránea a la tabla Pregunta
    id_encuesta INT NOT NULL,  -- Clave Foránea a la tabla Encuesta

    -- Definir la Clave Primaria compuesta
    CONSTRAINT PK_PreguntaXEncuesta PRIMARY KEY (id_pregunta, id_encuesta),

    -- Definir la Clave Foránea hacia la tabla Pregunta
    CONSTRAINT FK_PreguntaXEncuesta_Pregunta
        FOREIGN KEY (id_pregunta)
        REFERENCES Pregunta (id_pregunta)
        ON DELETE CASCADE,

    -- Definir la Clave Foránea hacia la tabla Encuesta
    CONSTRAINT FK_PreguntaXEncuesta_Encuesta
        FOREIGN KEY (id_encuesta)
        REFERENCES Encuesta (id_encuesta)
        ON DELETE CASCADE
);

-- Tabla: Inscripcion
CREATE TABLE Inscripcion (
    id_inscripcion INT PRIMARY KEY,
    legajo INT NOT NULL,
    fecha_inscripcion DATE NOT NULL,
    fecha_respuesta DATE,
    estado NVARCHAR(20) NOT NULL,
    id_codigo_curso INT NOT NULL,
    CONSTRAINT FK_Inscripcion_Alumno FOREIGN KEY (legajo) REFERENCES Alumno(legajo),
    CONSTRAINT FK_Inscripcion_Curso FOREIGN KEY (id_codigo_curso) REFERENCES Curso(id_codigo_curso),
);

-- Tabla: Final 
CREATE TABLE Final (
    id_final INT PRIMARY KEY,
    id_codigo_curso INT NOT NULL,
    fecha DATE NOT NULL,
    hora TIME,
    CONSTRAINT FK_Final_Curso FOREIGN KEY (id_codigo_curso) REFERENCES Curso(id_codigo_curso)
);

-- Tabla: Inscripciones_Final
CREATE TABLE Inscripciones_Final (
    id_inscripcion INT PRIMARY KEY,
    id_final INT,
    fecha_inscripcion  DATE NOT NULL,
    legajo INT NOT NULL,
    CONSTRAINT FK_InscripcionesFinal_Alumno FOREIGN KEY (legajo) REFERENCES Alumno(legajo),
    CONSTRAINT FK_InscripcionesFinal_Final FOREIGN KEY (id_final) REFERENCES Final(id_final)
);

-- Tabla: Evaluacion
CREATE TABLE Evaluacion (
    id_evaluacion INT IDENTITY(1,1) PRIMARY KEY,
    fecha DATE,
    id_modulo INT NOT NULL,
    CONSTRAINT FK_Evaluacion_Modulo FOREIGN KEY (id_modulo) REFERENCES Modulo(id_modulo)
);

-- Tabla: Evaluacion_Alumno (El resultado de la evaluación de un alumno)
CREATE TABLE Evaluacion_Alumno (
    id_evaluacion_alumno INT IDENTITY(1,1) PRIMARY KEY,
    id_evaluacion INT NOT NULL,
    legajo INT NOT NULL,
    nota DECIMAL(4, 2),
    instancia NVARCHAR(50),
    presente BIT NOT NULL,
    CONSTRAINT FK_EvalAlumno_Evaluacion FOREIGN KEY (id_evaluacion) REFERENCES Evaluacion(id_evaluacion),
    CONSTRAINT FK_EvalAlumno_Alumno FOREIGN KEY (legajo) REFERENCES Alumno(legajo)
);

-- Tabla: Evaluacion_Final (Resultado de la evaluación final)
CREATE TABLE Evaluacion_Final (
    id_final INT PRIMARY KEY,
    id_profesor INT NOT NULL,
    legajo INT NOT NULL,
    nota DECIMAL(4, 2),
    CONSTRAINT FK_EvalFinal_Final FOREIGN KEY (id_final) REFERENCES Final(id_final),
    CONSTRAINT FK_EvalFinal_Profesor FOREIGN KEY (id_profesor) REFERENCES Profesor(id_profesor),
    CONSTRAINT FK_EvalFinal_Alumno FOREIGN KEY (legajo) REFERENCES Alumno(legajo)
);

-- Tabla: Detalle (Detalle de la factura - Relación 1 a muchos con Factura)
CREATE TABLE Detalle (
    id_detalle INT PRIMARY KEY,
    id_codigo_curso INT NOT NULL,
    periodo NVARCHAR(50),

    CONSTRAINT FK_Detalle_Curso FOREIGN KEY (id_codigo_curso) REFERENCES Curso(id_codigo_curso)
);

-- Tabla: Factura (Cabecera de la factura)
CREATE TABLE Factura (
    nro_factura INT PRIMARY KEY,
    fecha_emision DATE NOT NULL,
    vencimiento DATE,
    legajo INT NOT NULL,
    id_detalle INT NOT NULL,
    importe_final DECIMAL(10, 2) NOT NULL,
    CONSTRAINT FK_Factura_Detalle FOREIGN KEY (id_detalle) REFERENCES Detalle(id_detalle),
    CONSTRAINT FK_Factura_Alumno FOREIGN KEY (legajo) REFERENCES Alumno(legajo)
);

-- Tabla: Pago (Cabecera del pago)
CREATE TABLE Pago (
    id_pago INT IDENTITY(1,1) PRIMARY KEY,
    nro_factura INT NOT NULL,
    fecha DATE NOT NULL,
    importe DECIMAL(10, 2) NOT NULL,
    medio_pago NVARCHAR(50),

    CONSTRAINT FK_Pago_Factura FOREIGN KEY (nro_factura) REFERENCES Factura(nro_factura)
);

-- Tabla: Tp
CREATE TABLE Tp(
    tp_id INT PRIMARY KEY,
    id_codigo_curso INT NOT NULL,
    fecha DATE, 
    nota INT NOT NULL,

    CONSTRAINT FK_Tp_Curso FOREIGN KEY (id_codigo_curso) REFERENCES Curso(id_codigo_curso)
);

-- Tabla: Tp_X_Alumno
CREATE TABLE Tp_X_Alumno(
    id_tp INT PRIMARY KEY,
    legajo INT NOT NULL
    
    CONSTRAINT FK_Tp_X_Alumno_Alumno FOREIGN KEY (legajo) REFERENCES Alumno(legajo),
    CONSTRAINT FK_Tp_X_Alumno_TP FOREIGN KEY (id_tp) REFERENCES Tp(tp_id)
)

GO
