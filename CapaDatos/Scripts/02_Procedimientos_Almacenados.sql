
-- =========================================================
-- 1. MÓDULO: ROLES
-- =========================================================
CREATE PROCEDURE usp_ListaRoles
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IdRol, NombreRol
    FROM Roles
    ORDER BY IdRol ASC;
END
GO

-- =========================================================
-- 2. MÓDULO: USUARIOS
-- =========================================================
CREATE PROCEDURE usp_LoginUsuario
    @Correo NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 1
        U.IdUsuario,
        U.IdRol,
        R.NombreRol,
        U.Nombres,
        U.Apellidos,
        U.NroCi,
        U.Correo,
        U.PasswordHash,
        U.Activo
    FROM Usuarios U
    INNER JOIN Roles R ON U.IdRol = R.IdRol
    WHERE U.Correo = @Correo;
END
GO

CREATE PROCEDURE usp_ListaUsuarios
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        U.IdUsuario,
        U.IdRol,
        R.NombreRol,
        U.Nombres,
        U.Apellidos,
        U.NroCi,
        U.Correo,
        U.Activo,
        FORMAT(DATEADD(HOUR, -4, U.FechaCreacion), 'dd/MM/yyyy HH:mm') AS FechaCreacionLocal
    FROM Usuarios U
    INNER JOIN Roles R ON U.IdRol = R.IdRol
    ORDER BY U.Apellidos ASC, U.Nombres ASC;
END
GO

CREATE PROCEDURE usp_GuardarOrEditUsuarios
    @IdUsuario INT = 0, -- 0 = Nuevo, >0 = Editar
    @IdRol INT,
    @Nombres NVARCHAR(50),
    @Apellidos NVARCHAR(50),
    @NroCi NVARCHAR(20),
    @Correo NVARCHAR(100),
    @PasswordHash NVARCHAR(255), -- Solo se usa en el INSERT
    @Activo BIT = 1,
    @Resultado INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Resultado = 0;

    BEGIN TRY
        -- 1. Validación de duplicados (Correo o NroCi)
        IF EXISTS (SELECT 1 FROM Usuarios
                   WHERE (Correo = @Correo OR NroCi = @NroCi)
                     AND IdUsuario != @IdUsuario)
        BEGIN
            SET @Resultado = 1; -- 1: Ya existe Correo o NroCi
            RETURN;
        END

        IF @IdUsuario = 0
        BEGIN
            -- INSERTAR NUEVO
            INSERT INTO Usuarios (IdRol, Nombres, Apellidos, NroCi, Correo, PasswordHash, Activo)
            VALUES (@IdRol, @Nombres, @Apellidos, @NroCi, @Correo, @PasswordHash, @Activo);

            SET @Resultado = 2; -- 2: Registrado exitosamente
        END
        ELSE
        BEGIN
            -- ACTUALIZAR EXISTENTE (No se toca PasswordHash)
            UPDATE Usuarios
            SET IdRol = @IdRol,
                Nombres = @Nombres,
                Apellidos = @Apellidos,
                NroCi = @NroCi,
                Correo = @Correo,
                Activo = @Activo
            WHERE IdUsuario = @IdUsuario;

            SET @Resultado = 3; -- 3: Actualizado exitosamente
        END
    END TRY
    BEGIN CATCH
        SET @Resultado = 0; -- 0: Error de Base de Datos
    END CATCH
END
GO

CREATE PROCEDURE usp_CambiarPasswordUsuario
    @IdUsuario INT,
    @PasswordHash NVARCHAR(255),
    @Resultado INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Resultado = 0;

    BEGIN TRY
        UPDATE Usuarios
        SET PasswordHash = @PasswordHash
        WHERE IdUsuario = @IdUsuario;

        SET @Resultado = 1; -- 1: Contraseña actualizada
    END TRY
    BEGIN CATCH
        SET @Resultado = 0;
    END CATCH
END
GO

-- =========================================================
-- 3. MÓDULO: CONTROL DE ACCESO
-- =========================================================
CREATE PROCEDURE usp_RegistrarAcceso
    @IdUsuario INT,
    @DireccionIP NVARCHAR(45) = NULL,
    @Exitoso BIT = 1
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Control_Acceso (IdUsuario, DireccionIP, Exitoso)
    VALUES (@IdUsuario, @DireccionIP, @Exitoso);
END
GO

CREATE PROCEDURE usp_ListarControlAcceso
    @IdUsuario INT = 0, -- 0 = Todos los usuarios
    @FechaInicio DATE = NULL,
    @FechaFin DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 200
        CA.IdAcceso,
        CA.IdUsuario,
        (U.Nombres + ' ' + U.Apellidos) AS Usuario,
        R.NombreRol,
        FORMAT(DATEADD(HOUR, -4, CA.FechaHoraAcceso), 'dd/MM/yyyy HH:mm:ss') AS FechaHoraLocal,
        ISNULL(CA.DireccionIP, 'No registrada') AS DireccionIP,
        CA.Exitoso
    FROM Control_Acceso CA
    INNER JOIN Usuarios U ON CA.IdUsuario = U.IdUsuario
    INNER JOIN Roles R ON U.IdRol = R.IdRol
    WHERE (@IdUsuario = 0 OR CA.IdUsuario = @IdUsuario)
      AND (@FechaInicio IS NULL OR CAST(DATEADD(HOUR, -4, CA.FechaHoraAcceso) AS DATE) >= @FechaInicio)
      AND (@FechaFin IS NULL OR CAST(DATEADD(HOUR, -4, CA.FechaHoraAcceso) AS DATE) <= @FechaFin)
    ORDER BY CA.FechaHoraAcceso DESC;
END
GO

-- =========================================================
-- 4. MÓDULO: CATÁLOGOS
-- =========================================================
CREATE PROCEDURE usp_ListaTiposPermiso
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IdTipoPermiso, Nombre, Descripcion
    FROM Tipos_Permiso
    ORDER BY IdTipoPermiso ASC;
END
GO

-- Trae el checklist exacto de requisitos según el Caso seleccionado (1, 2, 3 o 4)
CREATE PROCEDURE usp_ListaRequisitosPorTipoPermiso
    @IdTipoPermiso INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        R.IdRequisito,
        R.Nombre,
        R.RequiereOriginal,
        R.CantidadFotocopias,
        TPR.EsObligatorio
    FROM TipoPermiso_Requisitos TPR
    INNER JOIN Requisitos R ON TPR.IdRequisito = R.IdRequisito
    WHERE TPR.IdTipoPermiso = @IdTipoPermiso
    ORDER BY R.IdRequisito ASC;
END
GO

CREATE PROCEDURE usp_ListaTiposExcepcion
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IdTipoExcepcion, Nombre
    FROM Tipos_Excepcion
    ORDER BY IdTipoExcepcion ASC;
END
GO

CREATE PROCEDURE usp_ListaEstadosPermiso
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IdEstadoPermiso, Nombre, Descripcion
    FROM Catalogo_EstadoPermiso
    ORDER BY IdEstadoPermiso ASC;
END
GO

CREATE PROCEDURE usp_ListaRolesParticipante
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IdRolParticipante, Nombre
    FROM Catalogo_RolParticipante
    ORDER BY IdRolParticipante ASC;
END
GO

-- =========================================================
-- 5. MÓDULO: PERSONAS
-- =========================================================
CREATE PROCEDURE usp_GuardarOrEditPersona
    @IdPersona INT = 0, -- 0 = Nuevo, >0 = Editar
    @NroCi NVARCHAR(20),
    @Nombres NVARCHAR(100),
    @Apellidos NVARCHAR(100),
    @Sexo CHAR(1), -- 'F' o 'M'
    @FechaNacimiento DATE = NULL,
    @Celular NVARCHAR(20) = NULL,
    @Direccion NVARCHAR(200) = NULL,
    @Resultado INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Resultado = 0;

    BEGIN TRY
        -- 1. Validación de duplicado por NroCi
        IF EXISTS (SELECT 1 FROM Personas
                   WHERE NroCi = @NroCi
                     AND IdPersona != @IdPersona)
        BEGIN
            SET @Resultado = 1; -- 1: Ya existe una persona con ese NroCi
            RETURN;
        END

        IF @IdPersona = 0
        BEGIN
            INSERT INTO Personas (NroCi, Nombres, Apellidos, Sexo, FechaNacimiento, Celular, Direccion)
            VALUES (@NroCi, @Nombres, @Apellidos, @Sexo, @FechaNacimiento, @Celular, @Direccion);

            SET @Resultado = 2; -- 2: Registrado exitosamente
        END
        ELSE
        BEGIN
            UPDATE Personas
            SET NroCi = @NroCi,
                Nombres = @Nombres,
                Apellidos = @Apellidos,
                Sexo = @Sexo,
                FechaNacimiento = @FechaNacimiento,
                Celular = @Celular,
                Direccion = @Direccion
            WHERE IdPersona = @IdPersona;

            SET @Resultado = 3; -- 3: Actualizado exitosamente
        END
    END TRY
    BEGIN CATCH
        SET @Resultado = 0; -- 0: Error de Base de Datos
    END CATCH
END
GO

-- Paginado para DataTables Server-Side
CREATE PROCEDURE usp_ListarPersonasPaginado
    @Omitir INT,
    @TamanoPagina INT,
    @Buscar NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @TotalRegistros INT = (SELECT COUNT(*) FROM Personas);

    SELECT
        IdPersona,
        NroCi,
        Nombres,
        Apellidos,
        Sexo,
        CONVERT(VARCHAR(10), FechaNacimiento, 103) AS FechaNacimientoStr,
        FechaNacimiento,
        ISNULL(Celular, '') AS Celular,
        ISNULL(Direccion, '') AS Direccion,
        @TotalRegistros AS TotalRegistros,
        COUNT(1) OVER() AS TotalFiltrados
    FROM Personas
    WHERE
        (@Buscar IS NULL OR @Buscar = '')
        OR
        (
            Nombres LIKE '%' + @Buscar + '%' OR
            Apellidos LIKE '%' + @Buscar + '%' OR
            NroCi LIKE '%' + @Buscar + '%'
        )
    ORDER BY IdPersona DESC
    OFFSET @Omitir ROWS
    FETCH NEXT @TamanoPagina ROWS ONLY;
END
GO

-- Buscador rápido TOP 20 para Select2 (al armar un permiso)
CREATE PROCEDURE usp_FiltroPersonas
    @Busqueda NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    SET @Busqueda = TRIM(@Busqueda);

    SELECT TOP 20
        IdPersona,
        NroCi,
        Nombres,
        Apellidos,
        Sexo,
        FechaNacimiento,
        ISNULL(Celular, '') AS Celular
    FROM Personas
    WHERE
        (Nombres LIKE '%' + @Busqueda + '%') OR
        (Apellidos LIKE '%' + @Busqueda + '%') OR
        (NroCi LIKE @Busqueda + '%')
    ORDER BY Apellidos ASC, Nombres ASC;
END
GO

-- Búsqueda exacta por CI (útil para validar si ya existe antes de registrar)
CREATE PROCEDURE usp_ObtenerPersonaPorCi
    @NroCi NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 1
        IdPersona,
        NroCi,
        Nombres,
        Apellidos,
        Sexo,
        FechaNacimiento,
        ISNULL(Celular, '') AS Celular,
        ISNULL(Direccion, '') AS Direccion
    FROM Personas
    WHERE NroCi = TRIM(@NroCi);
END
GO

-- =========================================================
-- TIPOS DE TABLA (TVP) PARA REGISTRO EN UNA SOLA PETICIÓN
-- =========================================================
CREATE TYPE dbo.typ_PermisoParticipante AS TABLE (
    IdPersona INT,
    IdRolParticipante INT,       -- 1: Menor, 2: Progenitor, 3: Acompañante, 4: Delegado, 5: Garante
    IdMenorAsociado INT NULL,    -- Para Caso 4 (Delegaciones), vincular padre con su hijo
    FirmoPresencialmente BIT
);
GO

CREATE TYPE dbo.typ_PermisoDocumento AS TABLE (
    IdRequisito INT,
    IdPersona INT NULL,
    OriginalVerificado BIT,
    FotocopiasEntregadas BIT
);
GO

CREATE TYPE dbo.typ_PermisoExcepcion AS TABLE (
    IdTipoExcepcion INT,
    DetalleRespaldo NVARCHAR(300)
);
GO

-- =========================================================
-- 1. REGISTRAR EMISIÓN DE PERMISO (TRANSACCIONAL COMPLETO)
-- Códigos de @Resultado:
-- 0 = Error de Base de Datos
-- 1 = Éxito (Retorna @IdPermisoGenerado y @CodigoGenerado)
-- 2 = Faltan requisitos obligatorios para el tipo de permiso
-- 3 = Excepción por Abandono requiere exactamente 2 garantes con firma presencial
-- 4 = Debe registrar al menos un Menor en el permiso
-- =========================================================
CREATE PROCEDURE usp_RegistrarPermiso
    -- Datos de Cabecera
    @IdTipoPermiso INT,
    @IdUsuarioEmisor INT,
    @Origen NVARCHAR(100) = 'Riberalta',
    @Destino NVARCHAR(150),
    @FechaViaje DATE,
    @MotivoViaje NVARCHAR(250),
    @InstitucionSolicitante NVARCHAR(150) = NULL,
    @Observaciones NVARCHAR(500) = NULL,

    -- Detalles en bloque (TVPs desde C#)
    @Participantes dbo.typ_PermisoParticipante READONLY,
    @Documentos dbo.typ_PermisoDocumento READONLY,
    @Excepciones dbo.typ_PermisoExcepcion READONLY,

    -- Parámetros de Salida
    @IdPermisoGenerado INT OUTPUT,
    @CodigoGenerado NVARCHAR(30) OUTPUT,
    @Resultado INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @IdPermisoGenerado = 0;
    SET @CodigoGenerado = NULL;
    SET @Resultado = 0;

    BEGIN TRY
        -- =====================================================
        -- VALIDACIÓN 1: Debe existir al menos 1 Menor (Rol = 1)
        -- =====================================================
        IF NOT EXISTS (SELECT 1 FROM @Participantes WHERE IdRolParticipante = 1)
        BEGIN
            SET @Resultado = 4;
            RETURN;
        END

        -- =====================================================
        -- VALIDACIÓN 2: Todos los requisitos obligatorios del Caso
        -- deben venir marcados en @Documentos
        -- =====================================================
        IF EXISTS (
            SELECT 1
            FROM TipoPermiso_Requisitos TPR
            INNER JOIN Requisitos R ON TPR.IdRequisito = R.IdRequisito
            WHERE TPR.IdTipoPermiso = @IdTipoPermiso
              AND TPR.EsObligatorio = 1
              AND NOT EXISTS (
                  SELECT 1
                  FROM @Documentos D
                  WHERE D.IdRequisito = TPR.IdRequisito
                    AND (R.RequiereOriginal = 0 OR D.OriginalVerificado = 1)
                    AND (R.CantidadFotocopias = 0 OR D.FotocopiasEntregadas = 1)
              )
        )
        BEGIN
            SET @Resultado = 2;
            RETURN;
        END

        -- =====================================================
        -- VALIDACIÓN 3: Si hay Excepción por Abandono (Id = 5),
        -- exigir exactamente 2 Garantes (Rol = 5) con firma presencial
        -- =====================================================
        IF EXISTS (SELECT 1 FROM @Excepciones WHERE IdTipoExcepcion = 5)
        BEGIN
            DECLARE @CantidadGarantes INT;
            SELECT @CantidadGarantes = COUNT(*)
            FROM @Participantes
            WHERE IdRolParticipante = 5
              AND FirmoPresencialmente = 1;

            IF @CantidadGarantes < 2
            BEGIN
                SET @Resultado = 3;
                RETURN;
            END
        END

        -- =====================================================
        -- INICIO DE TRANSACCIÓN (TODO O NADA)
        -- =====================================================
        BEGIN TRAN;

            -- 1. Generar Código Correlativo con candado de concurrencia
            DECLARE @Ultimo INT;
            DECLARE @Prefijo NVARCHAR(15);

            SELECT TOP 1
                @Ultimo = UltimoNumero,
                @Prefijo = Prefijo
            FROM Correlativos WITH (UPDLOCK, ROWLOCK)
            WHERE Estado = 1;

            SET @Ultimo = @Ultimo + 1;

            UPDATE Correlativos
            SET UltimoNumero = @Ultimo
            WHERE Estado = 1;

            SET @CodigoGenerado = @Prefijo + RIGHT('00000000' + CAST(@Ultimo AS NVARCHAR(10)), 8);

            -- 2. Insertar Cabecera del Permiso
            INSERT INTO Permisos (
                CodigoCorrelativo, IdTipoPermiso, IdUsuarioEmisor,
                Origen, Destino, FechaViaje, MotivoViaje,
                InstitucionSolicitante, IdEstadoPermiso, Observaciones
            )
            VALUES (
                @CodigoGenerado, @IdTipoPermiso, @IdUsuarioEmisor,
                @Origen, @Destino, @FechaViaje, @MotivoViaje,
                @InstitucionSolicitante, 1, @Observaciones
            );

            SET @IdPermisoGenerado = SCOPE_IDENTITY();

            -- 3. Insertar Participantes
            INSERT INTO Permiso_Participantes (
                IdPermiso, IdPersona, IdRolParticipante, IdMenorAsociado, FirmoPresencialmente
            )
            SELECT
                @IdPermisoGenerado, IdPersona, IdRolParticipante, IdMenorAsociado, FirmoPresencialmente
            FROM @Participantes;

            -- 4. Insertar Checklist de Documentos Verificados
            INSERT INTO Permiso_Documentos (
                IdPermiso, IdRequisito, IdPersona, OriginalVerificado, FotocopiasEntregadas
            )
            SELECT
                @IdPermisoGenerado, IdRequisito, IdPersona, OriginalVerificado, FotocopiasEntregadas
            FROM @Documentos;

            -- 5. Insertar Excepciones (si aplica)
            IF EXISTS (SELECT 1 FROM @Excepciones)
            BEGIN
                INSERT INTO Permiso_Excepciones (IdPermiso, IdTipoExcepcion, DetalleRespaldo)
                SELECT @IdPermisoGenerado, IdTipoExcepcion, DetalleRespaldo
                FROM @Excepciones;
            END

            -- 6. Registrar huella inicial en Auditoría
            INSERT INTO Auditoria_Permisos (IdPermiso, IdUsuario, Accion, Detalle)
            VALUES (
                @IdPermisoGenerado,
                @IdUsuarioEmisor,
                'EMISION',
                'Permiso emitido con correlativo ' + @CodigoGenerado
            );

        COMMIT TRAN;
        SET @Resultado = 1; -- Éxito

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;

        SET @IdPermisoGenerado = 0;
        SET @CodigoGenerado = NULL;
        SET @Resultado = 0;
    END CATCH
END
GO

-- =========================================================
-- 2. LISTAR PERMISOS PAGINADO (PARA DATATABLES SERVER-SIDE)
-- =========================================================
CREATE PROCEDURE usp_ListarPermisosPaginado
    @Omitir INT,
    @TamanoPagina INT,
    @IdTipoPermiso INT = 0,     -- 0 = Todos
    @IdEstadoPermiso INT = 0,   -- 0 = Todos
    @FechaInicio DATE = NULL,
    @FechaFin DATE = NULL,
    @Buscar NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @TotalRegistros INT = (SELECT COUNT(*) FROM Permisos);

    SELECT
        P.IdPermiso,
        P.CodigoCorrelativo,
        P.IdTipoPermiso,
        TP.Nombre AS TipoPermiso,
        (U.Nombres + ' ' + U.Apellidos) AS UsuarioEmisor,
        FORMAT(DATEADD(HOUR, -4, P.FechaEmision), 'dd/MM/yyyy HH:mm') AS FechaEmisionLocal,
        FORMAT(DATEADD(HOUR, -4, P.FechaVencimiento), 'dd/MM/yyyy') AS FechaVencimientoLocal,
        P.Destino,
        CONVERT(VARCHAR(10), P.FechaViaje, 103) AS FechaViajeStr,
        -- Si está Emitido (1) pero ya pasaron los 90 días, lo mostramos como Culminado (2)
        CASE
            WHEN P.IdEstadoPermiso = 1 AND GETUTCDATE() > P.FechaVencimiento THEN 2
            ELSE P.IdEstadoPermiso
        END AS IdEstadoEfectivo,
        CASE
            WHEN P.IdEstadoPermiso = 1 AND GETUTCDATE() > P.FechaVencimiento THEN 'Culminado'
            ELSE EP.Nombre
        END AS EstadoPermiso,
        -- Cantidad de menores en el permiso
        (SELECT COUNT(*) FROM Permiso_Participantes PP WHERE PP.IdPermiso = P.IdPermiso AND PP.IdRolParticipante = 1) AS CantidadMenores,
        @TotalRegistros AS TotalRegistros,
        COUNT(1) OVER() AS TotalFiltrados
    FROM Permisos P
    INNER JOIN Tipos_Permiso TP ON P.IdTipoPermiso = TP.IdTipoPermiso
    INNER JOIN Usuarios U ON P.IdUsuarioEmisor = U.IdUsuario
    INNER JOIN Catalogo_EstadoPermiso EP ON P.IdEstadoPermiso = EP.IdEstadoPermiso
    WHERE
        (@IdTipoPermiso = 0 OR P.IdTipoPermiso = @IdTipoPermiso)
        AND (@IdEstadoPermiso = 0 OR P.IdEstadoPermiso = @IdEstadoPermiso)
        AND (@FechaInicio IS NULL OR CAST(DATEADD(HOUR, -4, P.FechaEmision) AS DATE) >= @FechaInicio)
        AND (@FechaFin IS NULL OR CAST(DATEADD(HOUR, -4, P.FechaEmision) AS DATE) <= @FechaFin)
        AND (
            @Buscar IS NULL OR @Buscar = '' OR
            P.CodigoCorrelativo LIKE '%' + @Buscar + '%' OR
            P.Destino LIKE '%' + @Buscar + '%' OR
            EXISTS (
                SELECT 1
                FROM Permiso_Participantes PP
                INNER JOIN Personas PER ON PP.IdPersona = PER.IdPersona
                WHERE PP.IdPermiso = P.IdPermiso
                  AND (PER.NroCi LIKE '%' + @Buscar + '%' OR PER.Nombres LIKE '%' + @Buscar + '%' OR PER.Apellidos LIKE '%' + @Buscar + '%')
            )
        )
    ORDER BY P.IdPermiso DESC
    OFFSET @Omitir ROWS
    FETCH NEXT @TamanoPagina ROWS ONLY;
END
GO

-- =========================================================
-- 3. OBTENER PERMISO COMPLETO POR ID (PARA REPORTE PDF Y DETALLE)
-- Devuelve 4 tablas (leer con dr.NextResult() en CapaDatos)
-- =========================================================
CREATE PROCEDURE usp_ObtenerPermisoCompleto
    @IdPermiso INT
AS
BEGIN
    SET NOCOUNT ON;

    -- RESULTADO 1: Cabecera del Permiso
    SELECT
        P.IdPermiso,
        P.CodigoCorrelativo,
        P.IdTipoPermiso,
        TP.Nombre AS TipoPermiso,
        P.IdUsuarioEmisor,
        (U.Nombres + ' ' + U.Apellidos) AS UsuarioEmisor,
        U.NroCi AS CiUsuarioEmisor,
        FORMAT(DATEADD(HOUR, -4, P.FechaEmision), 'dd/MM/yyyy HH:mm') AS FechaEmisionLocal,
        FORMAT(DATEADD(HOUR, -4, P.FechaVencimiento), 'dd/MM/yyyy') AS FechaVencimientoLocal,
        P.Origen,
        P.Destino,
        CONVERT(VARCHAR(10), P.FechaViaje, 103) AS FechaViajeStr,
        P.MotivoViaje,
        ISNULL(P.InstitucionSolicitante, '') AS InstitucionSolicitante,
        CASE
            WHEN P.IdEstadoPermiso = 1 AND GETUTCDATE() > P.FechaVencimiento THEN 2
            ELSE P.IdEstadoPermiso
        END AS IdEstadoEfectivo,
        CASE
            WHEN P.IdEstadoPermiso = 1 AND GETUTCDATE() > P.FechaVencimiento THEN 'Culminado'
            ELSE EP.Nombre
        END AS EstadoPermiso,
        ISNULL(P.Observaciones, '') AS Observaciones
    FROM Permisos P
    INNER JOIN Tipos_Permiso TP ON P.IdTipoPermiso = TP.IdTipoPermiso
    INNER JOIN Usuarios U ON P.IdUsuarioEmisor = U.IdUsuario
    INNER JOIN Catalogo_EstadoPermiso EP ON P.IdEstadoPermiso = EP.IdEstadoPermiso
    WHERE P.IdPermiso = @IdPermiso;

    -- RESULTADO 2: Participantes (Menores, Progenitores, Acompañantes, Delegados, Garantes)
    SELECT
        PP.IdParticipante,
        PP.IdPersona,
        PER.NroCi,
        PER.Nombres,
        PER.Apellidos,
        PER.Sexo,
        CONVERT(VARCHAR(10), PER.FechaNacimiento, 103) AS FechaNacimientoStr,
        ISNULL(PER.Celular, '') AS Celular,
        ISNULL(PER.Direccion, '') AS Direccion,
        PP.IdRolParticipante,
        RP.Nombre AS RolEnPermiso,
        ISNULL(PP.IdMenorAsociado, 0) AS IdMenorAsociado,
        PP.FirmoPresencialmente
    FROM Permiso_Participantes PP
    INNER JOIN Personas PER ON PP.IdPersona = PER.IdPersona
    INNER JOIN Catalogo_RolParticipante RP ON PP.IdRolParticipante = RP.IdRolParticipante
    WHERE PP.IdPermiso = @IdPermiso
    ORDER BY PP.IdRolParticipante ASC, PER.Apellidos ASC;

    -- RESULTADO 3: Documentos / Requisitos Verificados
    SELECT
        PD.IdPermisoDocumento,
        PD.IdRequisito,
        R.Nombre AS NombreRequisito,
        ISNULL(PD.IdPersona, 0) AS IdPersona,
        PD.OriginalVerificado,
        PD.FotocopiasEntregadas
    FROM Permiso_Documentos PD
    INNER JOIN Requisitos R ON PD.IdRequisito = R.IdRequisito
    WHERE PD.IdPermiso = @IdPermiso
    ORDER BY PD.IdRequisito ASC;

    -- RESULTADO 4: Excepciones Registradas (si existen)
    SELECT
        PE.IdPermisoExcepcion,
        PE.IdTipoExcepcion,
        TE.Nombre AS TipoExcepcion,
        PE.DetalleRespaldo
    FROM Permiso_Excepciones PE
    INNER JOIN Tipos_Excepcion TE ON PE.IdTipoExcepcion = TE.IdTipoExcepcion
    WHERE PE.IdPermiso = @IdPermiso;
END
GO

-- =========================================================
-- 4. ANULAR PERMISO (SOLO RESPONSABLE DE UNIDAD)
-- Códigos de @Resultado:
-- 0 = Error de Servidor
-- 1 = Anulado exitosamente
-- 2 = El motivo de anulación es obligatorio
-- 3 = El permiso no existe o ya se encuentra anulado
-- =========================================================
CREATE PROCEDURE usp_AnularPermiso
    @IdPermiso INT,
    @IdUsuario INT,
    @Motivo NVARCHAR(500),
    @Resultado INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Resultado = 0;

    BEGIN TRY
        IF LTRIM(RTRIM(ISNULL(@Motivo, ''))) = ''
        BEGIN
            SET @Resultado = 2;
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM Permisos WHERE IdPermiso = @IdPermiso AND IdEstadoPermiso != 3)
        BEGIN
            SET @Resultado = 3;
            RETURN;
        END

        BEGIN TRAN;

            UPDATE Permisos
            SET IdEstadoPermiso = 3 -- 3: Anulado
            WHERE IdPermiso = @IdPermiso;

            INSERT INTO Auditoria_Permisos (IdPermiso, IdUsuario, Accion, Detalle)
            VALUES (@IdPermiso, @IdUsuario, 'ANULACION', @Motivo);

        COMMIT TRAN;
        SET @Resultado = 1;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;

        SET @Resultado = 0;
    END CATCH
END
GO

-- =========================================================
-- 5. AUDITORÍA: REGISTRAR IMPRESIÓN / REIMPRESIÓN Y LISTAR HISTORIAL
-- =========================================================
CREATE PROCEDURE usp_RegistrarImpresionPermiso
    @IdPermiso INT,
    @IdUsuario INT,
    @Detalle NVARCHAR(200) = 'Impresión / descarga de documento PDF'
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Auditoria_Permisos (IdPermiso, IdUsuario, Accion, Detalle)
    VALUES (@IdPermiso, @IdUsuario, 'IMPRESION', @Detalle);
END
GO

CREATE PROCEDURE usp_ListarAuditoriaPorPermiso
    @IdPermiso INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        A.IdAuditoria,
        (U.Nombres + ' ' + U.Apellidos) AS Usuario,
        R.NombreRol,
        A.Accion,
        ISNULL(A.Detalle, '') AS Detalle,
        FORMAT(DATEADD(HOUR, -4, A.FechaHora), 'dd/MM/yyyy HH:mm:ss') AS FechaHoraLocal
    FROM Auditoria_Permisos A
    INNER JOIN Usuarios U ON A.IdUsuario = U.IdUsuario
    INNER JOIN Roles R ON U.IdRol = R.IdRol
    WHERE A.IdPermiso = @IdPermiso
    ORDER BY A.FechaHora DESC;
END
GO