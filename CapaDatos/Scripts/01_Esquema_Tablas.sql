
-- 1. SEGURIDAD Y AUDITORÍA
CREATE TABLE Roles (
    IdRol INT IDENTITY(1,1) PRIMARY KEY,
    NombreRol NVARCHAR(50) NOT NULL UNIQUE -- 'Responsable de Unidad', 'Tecnico'
);
GO

CREATE TABLE Usuarios (
    IdUsuario INT IDENTITY(1,1) PRIMARY KEY,
    IdRol INT NOT NULL FOREIGN KEY REFERENCES Roles(IdRol),
    Nombres NVARCHAR(50) NOT NULL,
    Apellidos NVARCHAR(50) NOT NULL,
    NroCi NVARCHAR(20) NOT NULL UNIQUE,
    Correo NVARCHAR(100) NOT NULL UNIQUE,
    PasswordHash NVARCHAR(255) NOT NULL, -- se usa BCrypt.Net-Next en C# para generar el hash de la contraseña
    Activo BIT NOT NULL DEFAULT 1,
    FechaCreacion DATETIME NOT NULL DEFAULT GETUTCDATE()
);
GO

-- TABLA CONTROL DE ACCESO
CREATE TABLE Control_Acceso (
    IdAcceso INT IDENTITY(1,1) PRIMARY KEY,
    IdUsuario INT NOT NULL FOREIGN KEY REFERENCES Usuarios(IdUsuario),
    FechaHoraAcceso DATETIME NOT NULL DEFAULT GETUTCDATE(),
    DireccionIP NVARCHAR(45) NULL,
    Exitoso BIT NOT NULL DEFAULT 1
);
GO

-- 2. CATÁLOGOS
CREATE TABLE Tipos_Permiso (
    IdTipoPermiso INT IDENTITY(1,1) PRIMARY KEY,
    Nombre NVARCHAR(100) NOT NULL, -- Caso 1: Solo, Caso 2: Con Progenitor, Caso 3: Tercero, Caso 4: Delegacion
    Descripcion NVARCHAR(255) NULL
);
GO

CREATE TABLE Requisitos (
    IdRequisito INT IDENTITY(1,1) PRIMARY KEY,
    Nombre NVARCHAR(150) NOT NULL,
    RequiereOriginal BIT NOT NULL DEFAULT 1,
    CantidadFotocopias INT NOT NULL DEFAULT 0
);
GO

CREATE TABLE TipoPermiso_Requisitos (
    IdTipoPermiso INT NOT NULL FOREIGN KEY REFERENCES Tipos_Permiso(IdTipoPermiso),
    IdRequisito INT NOT NULL FOREIGN KEY REFERENCES Requisitos(IdRequisito),
    EsObligatorio BIT NOT NULL DEFAULT 1,
    PRIMARY KEY (IdTipoPermiso, IdRequisito)
);
GO

CREATE TABLE Tipos_Excepcion (
    IdTipoExcepcion INT IDENTITY(1,1) PRIMARY KEY,
    Nombre NVARCHAR(100) NOT NULL -- Fallecimiento, Certificado Medico, Sentencia, Poder Notariado, Abandono (2 Garantes)
);
GO

-- 3. PERSONAS
CREATE TABLE Personas (
    IdPersona INT IDENTITY(1,1) PRIMARY KEY,
    NroCi NVARCHAR(20) NOT NULL UNIQUE,
    Sexo CHAR(1) NOT NULL CHECK (Sexo IN ('F', 'M')),
    Nombres NVARCHAR(100) NOT NULL,
    Apellidos NVARCHAR(100) NOT NULL,
    FechaNacimiento DATE NULL,
    Celular NVARCHAR(20) NULL,
    Direccion NVARCHAR(200) NULL
);
GO

-- NUEVOS CATÁLOGOS
CREATE TABLE Catalogo_EstadoPermiso (
    IdEstadoPermiso INT IDENTITY(1,1) PRIMARY KEY,
    Nombre NVARCHAR(30) NOT NULL UNIQUE, -- 'Emitido', 'Culminado', 'Anulado'
    Descripcion NVARCHAR(150) NULL
);
GO

CREATE TABLE Correlativos (
    IdCorrelativo INT IDENTITY(1,1) PRIMARY KEY,
    Prefijo NVARCHAR(15) NOT NULL DEFAULT 'DNA-RIB-',
    UltimoNumero INT NOT NULL DEFAULT 0,
    Estado BIT NOT NULL DEFAULT 1
);
GO

-- 4. NÚCLEO DE PERMISOS
CREATE TABLE Permisos (
    IdPermiso INT IDENTITY(1,1) PRIMARY KEY,
    CodigoCorrelativo NVARCHAR(30) NOT NULL UNIQUE, -- Ej: DNA-RIB-2026-0001
    IdTipoPermiso INT NOT NULL FOREIGN KEY REFERENCES Tipos_Permiso(IdTipoPermiso),
    IdUsuarioEmisor INT NOT NULL FOREIGN KEY REFERENCES Usuarios(IdUsuario),
    FechaEmision DATETIME NOT NULL DEFAULT GETUTCDATE(),
    FechaVencimiento AS DATEADD(DAY, 90, FechaEmision) PERSISTED,
    Origen NVARCHAR(100) NOT NULL DEFAULT 'Riberalta',
    Destino NVARCHAR(150) NOT NULL,
    FechaViaje DATE NOT NULL,
    MotivoViaje NVARCHAR(250) NOT NULL,
    InstitucionSolicitante NVARCHAR(150) NULL, -- Para Caso 4 (Delegaciones)
    IdEstadoPermiso INT NOT NULL DEFAULT 1 FOREIGN KEY REFERENCES Catalogo_EstadoPermiso(IdEstadoPermiso),
    Observaciones NVARCHAR(500) NULL
);
GO

CREATE TABLE Catalogo_RolParticipante (
    IdRolParticipante INT IDENTITY(1,1) PRIMARY KEY,
    Nombre NVARCHAR(30) NOT NULL UNIQUE -- 'Menor', 'Progenitor', 'Acompañante', 'Delegado', 'Garante'
);
GO

CREATE TABLE Permiso_Participantes (
    IdParticipante INT IDENTITY(1,1) PRIMARY KEY,
    IdPermiso INT NOT NULL FOREIGN KEY REFERENCES Permisos(IdPermiso),
    IdPersona INT NOT NULL FOREIGN KEY REFERENCES Personas(IdPersona),
    IdRolParticipante INT NOT NULL FOREIGN KEY REFERENCES Catalogo_RolParticipante(IdRolParticipante),
    IdMenorAsociado INT NULL FOREIGN KEY REFERENCES Personas(IdPersona),
    FirmoPresencialmente BIT NOT NULL DEFAULT 0
);
GO

CREATE TABLE Permiso_Documentos (
    IdPermisoDocumento INT IDENTITY(1,1) PRIMARY KEY,
    IdPermiso INT NOT NULL FOREIGN KEY REFERENCES Permisos(IdPermiso),
    IdRequisito INT NOT NULL FOREIGN KEY REFERENCES Requisitos(IdRequisito),
    IdPersona INT NULL FOREIGN KEY REFERENCES Personas(IdPersona), -- A quién pertenece el documento
    OriginalVerificado BIT NOT NULL DEFAULT 0,
    FotocopiasEntregadas BIT NOT NULL DEFAULT 0
);
GO

CREATE TABLE Permiso_Excepciones (
    IdPermisoExcepcion INT IDENTITY(1,1) PRIMARY KEY,
    IdPermiso INT NOT NULL FOREIGN KEY REFERENCES Permisos(IdPermiso),
    IdTipoExcepcion INT NOT NULL FOREIGN KEY REFERENCES Tipos_Excepcion(IdTipoExcepcion),
    DetalleRespaldo NVARCHAR(300) NOT NULL -- Nro de poder, juzgado, observación de abandono
);
GO

CREATE TABLE Auditoria_Permisos (
    IdAuditoria INT IDENTITY(1,1) PRIMARY KEY,
    IdPermiso INT NOT NULL FOREIGN KEY REFERENCES Permisos(IdPermiso),
    IdUsuario INT NOT NULL FOREIGN KEY REFERENCES Usuarios(IdUsuario),
    Accion NVARCHAR(50) NOT NULL, -- 'EMISION', 'IMPRESION', 'ANULACION', 'MODIFICACION'
    Detalle NVARCHAR(500) NULL,
    FechaHora DATETIME NOT NULL DEFAULT GETUTCDATE()
);
GO

-- Registro inicial (ejecutar una sola vez)
INSERT INTO Correlativos (Prefijo, UltimoNumero, Estado)
VALUES ('DNA-RIB-', 0, 1);
GO

-- =========================================================
-- 1. ROLES DE USUARIO
-- =========================================================
INSERT INTO Roles (NombreRol) VALUES
('Responsable de Unidad'),
('Tecnico');
GO

-- =========================================================
-- 2. ESTADOS DEL PERMISO
-- =========================================================
INSERT INTO Catalogo_EstadoPermiso (Nombre, Descripcion) VALUES
('Emitido', 'Permiso vigente y válido dentro de los 90 días desde su emisión.'),
('Culminado', 'Permiso cuyo plazo de validez de 90 días ha vencido.'),
('Anulado', 'Permiso revocado o invalidado por denuncia, fraude o error administrativo.');
GO

-- =========================================================
-- 3. ROLES DE PARTICIPANTES EN EL PERMISO
-- =========================================================
INSERT INTO Catalogo_RolParticipante (Nombre) VALUES
('Menor'),
('Progenitor'),
('Acompañante'),
('Delegado'),
('Garante');
GO

-- =========================================================
-- 4. TIPOS DE PERMISO (LOS 4 CASOS)
-- =========================================================
INSERT INTO Tipos_Permiso (Nombre, Descripcion) VALUES
('Caso 1 - Viaja Solo', 'Cuando la Niña, Niño y/o Adolescente viaja solo.'),
('Caso 2 - Con un Progenitor', 'Cuando la Niña, Niño y/o Adolescente viaja acompañado por uno de los progenitores.'),
('Caso 3 - Con Tercera Persona', 'Cuando la Niña, Niño y/o Adolescente viaja acompañado por una tercera persona.'),
('Caso 4 - Delegación', 'Viaje colectivo de una delegación de Niñas, Niños y/o Adolescentes.');
GO

-- =========================================================
-- 5. CATÁLOGO DE REQUISITOS
-- =========================================================
INSERT INTO Requisitos (Nombre, RequiereOriginal, CantidadFotocopias) VALUES
('Cédula de Identidad de la Niña, Niño y/o Adolescente', 1, 2),                                      -- ID 1
('Cédula de Identidad de ambos progenitores', 1, 2),                                                 -- ID 2
('Carta de autorización de viaje solo dirigida a la Defensoría (firmada por ambos padres)', 1, 0),   -- ID 3
('Presencia física de ambos progenitores para firma del formulario', 0, 0),                          -- ID 4
('Cédula de Identidad de la tercera persona acompañante', 1, 2),                                     -- ID 5
('Presencia física del acompañante para firma del formulario', 0, 0),                                -- ID 6
('Carta de solicitud institucional dirigida a la Defensoría detallando motivo del viaje', 1, 0),     -- ID 7
('Nómina de la delegación (doble ejemplar con lista detallada de menores)', 1, 1),                   -- ID 8
('Respaldo del evento (Convocatoria, invitación oficial o aval institucional)', 1, 0),               -- ID 9
('Autorización firmada y fotocopias de CI de ambos progenitores por cada menor', 0, 2),              -- ID 10
('Cédula de Identidad de los responsables del grupo (entrenador y delegados)', 1, 2);                -- ID 11
GO

-- =========================================================
-- 6. RELACIÓN TIPO DE PERMISO -> REQUISITOS OBLIGATORIOS
-- =========================================================
-- Caso 1: Viaja Solo (IDs 1, 2, 3, 4)
INSERT INTO TipoPermiso_Requisitos (IdTipoPermiso, IdRequisito, EsObligatorio) VALUES
(1, 1, 1),
(1, 2, 1),
(1, 3, 1),
(1, 4, 1);
GO

-- Caso 2: Con un Progenitor (IDs 1, 2, 4)
INSERT INTO TipoPermiso_Requisitos (IdTipoPermiso, IdRequisito, EsObligatorio) VALUES
(2, 1, 1),
(2, 2, 1),
(2, 4, 1);
GO

-- Caso 3: Con Tercera Persona (IDs 1, 2, 4, 5, 6)
INSERT INTO TipoPermiso_Requisitos (IdTipoPermiso, IdRequisito, EsObligatorio) VALUES
(3, 1, 1),
(3, 2, 1),
(3, 4, 1),
(3, 5, 1),
(3, 6, 1);
GO

-- Caso 4: Delegación (IDs 7, 8, 9, 10, 11)
INSERT INTO TipoPermiso_Requisitos (IdTipoPermiso, IdRequisito, EsObligatorio) VALUES
(4, 7, 1),
(4, 8, 1),
(4, 9, 1),
(4, 10, 1),
(4, 11, 1);
GO

-- =========================================================
-- 7. TIPOS DE EXCEPCIÓN (AUSENCIA DE UN PROGENITOR)
-- =========================================================
INSERT INTO Tipos_Excepcion (Nombre) VALUES
('Certificado de Defunción'),
('Certificado Médico'),
('Sentencia Ejecutoriada de guarda o tutela'),
('Poder notariado amplio y suficiente o específico para viajes nacionales'),
('Abandono de progenitor (Dos garantes con CI original y 2 fotocopias)');
GO