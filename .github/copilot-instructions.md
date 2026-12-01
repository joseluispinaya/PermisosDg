# Instrucciones del Proyecto: Sistema de Permisos de Viaje (PermisosDg)

## 1. Contexto y Propósito del Sistema
Sistema web administrativo para la **Defensoría de la Niñez y Adolescencia de Riberalta** destinado a digitalizar, controlar y auditar la emisión de permisos de viaje para Niñas, Niños y Adolescentes (NNA).

### Objetivos Clave
- Garantizar la **trazabilidad** exacta de qué funcionario emitió cada permiso.
- Exigir el **control obligatorio de requisitos** (checklist verificado por el técnico) antes de permitir la emisión.
- Permitir la **reimpresión fiel** de permisos y el control de vigencia/anulación sin depender únicamente de copias físicas.
- Registrar accesos al sistema (`Control_Acceso`) y acciones críticas sobre cada permiso (`Auditoria_Permisos`).

### Roles de Usuario
1. **Responsable de Unidad (Administrador):** Gestión de usuarios, auditoría, control de accesos, reportes y anulación de permisos.
2. **Técnico:** Registro de personas, validación de requisitos y emisión/impresión de permisos.

### Reglas de Negocio Obligatorias
- **4 Casos de Permiso (`Tipos_Permiso`):**
  1. *Caso 1 - Viaja Solo:* CI NNA (orig. + 2 fotocopias), CI ambos progenitores (orig. + 2 fotocopias), carta de autorización firmada por ambos padres y presencia física de ambos.
  2. *Caso 2 - Con un Progenitor:* CI NNA (orig. + 2 fotocopias), CI ambos progenitores (orig. + 2 fotocopias) y presencia física de ambos para firmar.
  3. *Caso 3 - Con Tercera Persona:* CI NNA, CI acompañante, CI ambos progenitores (orig. + 2 fotocopias c/u) y presencia física del acompañante y ambos progenitores.
  4. *Caso 4 - Delegación:* Carta institucional, nómina en doble ejemplar, respaldo del evento, autorización/CI de padres por cada menor y CI de responsables/entrenadores.
- **Excepciones por ausencia de un progenitor (`Tipos_Excepcion`):** Certificado de Defunción, Certificado Médico, Sentencia Ejecutoriada de guarda/tutela, Poder notariado, o Abandono (**requiere exactamente 2 garantes** con presencia física y CI original + 2 fotocopias).
- **Vigencia:** Todo permiso tiene una validez fija de **90 días** (`FechaVencimiento` es columna calculada en BD). No se pide fecha de retorno.
- **Estados (`Catalogo_EstadoPermiso`):** `1 = Emitido`, `2 = Culminado`, `3 = Anulado`. **NUNCA se elimina físicamente un permiso** de la base de datos.
- **Sin archivos digitales en servidor:** No se guardan imágenes ni PDFs escaneados en BD; `Permiso_Documentos` y `Permiso_Excepciones` funcionan como declaración/checklist verificado por el técnico.

---

## 2. Stack Tecnológico, Entorno y Uso de Plantilla

### Backend y Base de Datos
- **IDE:** Visual Studio 2026.
- **Framework:** .NET Framework 4.8 (ASP.NET WebForms).
- **Base de Datos:** SQL Server con acceso puro mediante ADO.NET (`System.Data.SqlClient`) y Stored Procedures. **NO usar Entity Framework ni Dapper**.
- **Seguridad:** Contraseñas encriptadas con `BCrypt.Net-Next` (login mediante `Correo`).

### Frontend y Plantilla Administrativa ("El_Zero_Byte")
- **IMPORTANTE:** La plantilla administrativa ya está construida e integrada en `PageMaster.Master` y `/assets/`. **NO modificar ni reescribir** `assets/css/app.css`, `assets/js/app.js` ni `assets/js/config.js`, salvo indicación explícita.
- **PROHIBIDO usar enlaces CDN externos.** Todas las librerías y plugins son locales dentro de `/assets/`.
- **Stack UI:** HTML5 puro, Bootstrap 5.3.3, FontAwesome (`all.min.css`), jQuery y Vanilla JS.
- **Modo Oscuro / Claro:** Se controla mediante `data-bs-theme="light"` / `"dark"` en `<html>` (fondo oscuro `#0B0521`). Usar clases adaptables de Bootstrap (`bg-body`, `text-body`) y **evitar `.text-muted`** sobre fondos oscuros.

### Estructura de `PageMaster.Master` y Carga de Recursos
Las páginas hijas `.aspx` heredan de `PageMaster.Master`, la cual **ya carga globalmente**:
- **CSS:** `bootstrap.min.css`, `all.min.css`, `sweetalert2.min.css`, `app.css`.
- **JS:** `config.js`, `jquery.min.js`, `bootstrap.bundle.min.js`, `sweetalert2.min.js`, `loadingoverlay.js`, `app.js`.
- **NO volver a importar** ninguna de estas librerías en las páginas hijas.

Cada página `.aspx` debe organizar su contenido usando los 3 `ContentPlaceHolder` del Master:
- **`head`:** Solo hojas de estilo CSS de plugins específicos de esa página (ej. DataTables, Select2, Flatpickr).
- **`body`:** Contenido HTML5 puro (se renderiza automáticamente dentro de `<main id="content"><div class="container-fluid p-4">`).
- **`footer`:** Scripts JS de plugins específicos de esa página y, al final, el archivo `.js` propio de la página.

### Scripts Propios por Página (Carpeta `/js/`)
- Toda la lógica JavaScript de negocio y llamadas AJAX a `[WebMethod]` vive en una carpeta **`/js/` en la raíz de `CapaPresentacion`** (separada de `/assets/js/`, que es exclusiva de la plantilla).
- Cada página `.aspx` tiene su propio archivo `.js` dedicado (ej. `Personas.aspx` -> `js/Personas.js`, `Permisos.aspx` -> `js/Permisos.js`), enlazado en el `ContentPlaceHolder ID="footer"`.

### Plugins Locales Disponibles en `assets/plugins/`
Usar únicamente las rutas locales existentes cuando una página los necesite:
- **Tablas:** `datatables.net`, `datatables.net-bs5`, `datatables.net-responsive`, `datatables.net-responsive-bs5`
- **Selectores:** `select2`
- **Fechas y Horas:** `flatpickr`, `bootstrap-datepicker`, `bootstrap-timepicker`
- **Alertas y Feedback:** `sweetalert2` (ya global), `loadingoverlay` (ya global), `toastr`, `switchery`

---

## 3. Estructura de la Solución (`PermisosDg`)
El proyecto sigue una arquitectura estricta de **4 Capas**:

    PermisosDg/
    |-- CapaEntidad/          (Sin referencias a otras capas)
    |   |-- DTOs/             (Objetos de transferencia para vistas/reportes/consultas compuestas)
    |   |-- Entidades/        (Clases modelo prefijadas con 'E', ej: EUsuario, EPersona, EPermiso)
    |   |-- Responses/        (Clase genérica Respuesta<T>)
    |-- CapaDatos/            (Referencia a: CapaEntidad)
    |   |-- ConexionBD.cs     (Singleton que lee la cadena de conexión desde Web.config)
    |   |-- D*.cs             (Clases de acceso a datos prefijadas con 'D', ej: DUsuario, DPersona)
    |-- CapaNegocio/          (Referencia a: CapaEntidad, CapaDatos)
    |   |-- N*.cs             (Clases puente/lógica prefijadas con 'N', ej: NUsuario, NPersona)
    |-- CapaPresentacion/     (Referencia a: CapaNegocio, CapaEntidad)
        |-- assets/           (Plantilla administrativa Bootstrap, CSS y JS separados)
        |-- js/               (Lógica JavaScript de cada pagina hija)
        |-- PageMaster.Master (Plantilla maestra principal)
        |-- Inicio.aspx       (Página inicial)
        |-- SesionHelper.cs   (Usamos una propiedad estática (get) UsuarioLogueado)
        |-- Utilidades.cs     (Usamos metodos Hash y Verify)
        |-- Web.config        (Cadena de conexión y configuración)
        |-- *.aspx / *.aspx.cs (Páginas hijas con [WebMethod] estáticos)

---

## 4. Convenciones y Patrones de Código (ESTRICTOS)

### A. Clase de Respuesta Estándar (`CapaEntidad.Responses`)
Todos los métodos entre capas y los `[WebMethod]` devuelven `Respuesta<T>`:
- `Estado` (`bool`): `true` si la operación fue exitosa, `false` en caso de error o validación.
- `Data` (`T`): Objeto, lista o código numérico retornado.
- `Valor` (`string`): Tipo de alerta para SweetAlert2 (`"success"`, `"warning"`, `"error"`, `"info"`).
- `Mensaje` (`string`): Mensaje claro para el usuario.

### B. Patrón Singleton en `CapaDatos` y `CapaNegocio`
Todas las clases `D*` y `N*` deben implementar el patrón Singleton:

    #region "PATRON SINGLETON"
    private static DPersona instancia = null;
    private DPersona() { }
    public static DPersona GetInstance()
    {
        if (instancia == null)
        {
            instancia = new DPersona();
        }
        return instancia;
    }
    #endregion

### C. Acceso a Datos (`CapaDatos`)
- Usar siempre `using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())` y `CommandType.StoredProcedure`.
- Manejar siempre `try / catch` devolviendo `Respuesta<T>`.
- Para inserciones maestro-detalle (como participantes y documentos de un permiso), usar **Table-Valued Parameters (TVP)** con `SqlDbType.Structured` y `DataTable`.
- Interpretar el parámetro `@Resultado INT OUTPUT` de los SPs según la convención:
  - `0`: Error de base de datos (`Valor = "error"`).
  - `1`: Registro duplicado o regla de validación incumplida (`Valor = "warning"`).
  - `2`: Registrado exitosamente (`Valor = "success"`).
  - `3`: Actualizado exitosamente (`Valor = "success"`).

### D. Capa de Negocio (`CapaNegocio`)
- Actúa como puente limpio delegando a `CapaDatos` (usando expresiones lambda `=>` cuando no requiera lógica adicional).

### E. Capa de Presentación (`CapaPresentacion`)
- **NO usar controles de servidor ASP.NET** (`<asp:TextBox>`, `<asp:GridView>`, `<asp:Button>`, etc.) en las páginas `.aspx`. Usar exclusivamente **etiquetas HTML5 puras** (`<input>`, `<table>`, `<button>`, `<select>`).
- **Separación de archivos:** Mantener CSS y JavaScript en archivos dedicados dentro de `assets/` (no escribir bloques grandes de `<style>` o `<script>` inline en el `.aspx`).
- **Modo oscuro / contraste:** Evitar la clase `.text-muted` de Bootstrap sobre fondos oscuros.
- **Comunicación AJAX:** Toda interacción con el servidor se hace desde archivos `.js` consumiendo métodos `[WebMethod]` en el `.aspx.cs`.
- **Manejo de Sesión:** En todos los `[WebMethod]` que requieran usuario autenticado, usar `[WebMethod(EnableSession = true)]` y validar siempre la sesión usando `SesionHelper.UsuarioLogueado` al inicio del método. **Nunca confiar en un `IdUsuario` enviado desde el frontend**:

    [WebMethod(EnableSession = true)]
    public static Respuesta<int> GuardarEjemplo(EEntidad objeto)
    {

        var usuario = SesionHelper.UsuarioLogueado;

        if (usuario == null)
        {
            return new Respuesta<int>
            {
                Estado = false,
                Valor = "error",
                Mensaje = "Su sesión ha expirado. Recargue la página."
            };
        }

        try
        {
            return NEntidad.GetInstance().Guardar(objeto, usuario.IdUsuario);
        }
        catch (Exception)
        {
            return new Respuesta<int>
            {
                Estado = false,
                Valor = "error",
                Mensaje = "Ocurrió un error interno en el servidor. Intente nuevamente."
            };
        }
    }

---

## 5. Convenciones de Base de Datos (SQL Server)
- **Fechas:** Se guardan en UTC usando `GETUTCDATE()`. Al consultarlas para mostrar en pantalla o PDF, convertir a hora local de Bolivia (**UTC-4**) usando `DATEADD(HOUR, -4, CampoFecha)`.
- **Fuente de Verdad del Esquema y SPs:** Antes de crear entidades en `CapaEntidad` o métodos en `CapaDatos`, consultar siempre los archivos reales de base de datos en:
  - `CapaDatos/Scripts/01_Esquema_Tablas.sql` (Tablas, llaves foráneas y catálogos).
  - `CapaDatos/Scripts/02_Procedimientos_Almacenados.sql` (Stored Procedures y Table-Valued Parameters).