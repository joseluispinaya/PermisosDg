using CapaEntidad.DTOs;
using CapaEntidad.Entidades;
using CapaEntidad.Responses;
using CapaNegocio;
using System;
using System.Collections.Generic;
using System.Data;
using System.Globalization;
using System.Linq;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CapaPresentacion
{
    public partial class Permisos : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {

        }

        [WebMethod]
        public static Respuesta<List<ETipoPermiso>> ListaTiposPermiso()
            => NCatalogos.GetInstance().ListaTiposPermiso();

        [WebMethod]
        public static Respuesta<List<ERequisitoTipoPermiso>> ListaRequisitosPorTipoPermiso(int idTipoPermiso)
            => NCatalogos.GetInstance().ListaRequisitosPorTipoPermiso(idTipoPermiso);

        [WebMethod]
        public static Respuesta<List<ETipoExcepcion>> ListaTiposExcepcion()
            => NCatalogos.GetInstance().ListaTiposExcepcion();

        [WebMethod]
        public static Respuesta<List<ERolParticipante>> ListaRolesParticipante()
            => NCatalogos.GetInstance().ListaRolesParticipante();

        [WebMethod]
        public static Respuesta<List<EEstadoPermiso>> ListaEstadosPermiso()
            => NCatalogos.GetInstance().ListaEstadosPermiso();

        // 2. WEBMETHOD DE PERSONAS (BUSCADOR SELECT2)

        [WebMethod]
        public static Respuesta<List<DtoPersonaFiltro>> FiltroPersonas(string busqueda)
            => NPersona.GetInstance().FiltroPersonas(busqueda);

        // 3. WEBMETHOD DE REGISTRO DE PERMISO (CON 3 TVPs)
        [WebMethod(EnableSession = true)]
        public static Respuesta<DtoPermisoRegistrado> RegistrarPermiso(DtoPermisoRegistro request)
        {
            var usuario = SesionHelper.UsuarioLogueado;
            if (usuario == null)
            {
                return new Respuesta<DtoPermisoRegistrado>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Su sesión ha expirado. Recargue la página."
                };
            }

            if (request == null)
            {
                return new Respuesta<DtoPermisoRegistrado>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "No se recibieron los datos del permiso."
                };
            }

            if (request.Participantes == null || request.Participantes.Count == 0)
            {
                return new Respuesta<DtoPermisoRegistrado>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Debe agregar al menos un participante al permiso."
                };
            }

            if (request.Documentos == null || request.Documentos.Count == 0)
            {
                return new Respuesta<DtoPermisoRegistrado>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Debe verificar los requisitos obligatorios del permiso."
                };
            }

            if (!DateTime.TryParseExact(request.FechaViaje, "dd/MM/yyyy", CultureInfo.InvariantCulture, DateTimeStyles.None, out DateTime fechaViajeConvertida))
            {
                return new Respuesta<DtoPermisoRegistrado>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "El formato de la fecha de viaje no es válido (dd/MM/yyyy)."
                };
            }

            try
            {
                // TVP 1: dbo.typ_PermisoParticipante
                DataTable dtParticipantes = new DataTable();
                dtParticipantes.Columns.Add("IdPersona", typeof(int));
                dtParticipantes.Columns.Add("IdRolParticipante", typeof(int));
                dtParticipantes.Columns.Add("IdMenorAsociado", typeof(int));
                dtParticipantes.Columns.Add("FirmoPresencialmente", typeof(bool));

                foreach (var p in request.Participantes)
                {
                    object valMenor = (p.IdMenorAsociado.HasValue && p.IdMenorAsociado.Value > 0)
                        ? (object)p.IdMenorAsociado.Value
                        : DBNull.Value;

                    dtParticipantes.Rows.Add(p.IdPersona, p.IdRolParticipante, valMenor, p.FirmoPresencialmente);
                }

                // TVP 2: dbo.typ_PermisoDocumento
                DataTable dtDocumentos = new DataTable();
                dtDocumentos.Columns.Add("IdRequisito", typeof(int));
                dtDocumentos.Columns.Add("IdPersona", typeof(int));
                dtDocumentos.Columns.Add("OriginalVerificado", typeof(bool));
                dtDocumentos.Columns.Add("FotocopiasEntregadas", typeof(bool));

                foreach (var d in request.Documentos)
                {
                    object valPersona = (d.IdPersona.HasValue && d.IdPersona.Value > 0)
                        ? (object)d.IdPersona.Value
                        : DBNull.Value;

                    dtDocumentos.Rows.Add(d.IdRequisito, valPersona, d.OriginalVerificado, d.FotocopiasEntregadas);
                }

                // TVP 3: dbo.typ_PermisoExcepcion (si no hay excepciones, se envía vacío)
                DataTable dtExcepciones = new DataTable();
                dtExcepciones.Columns.Add("IdTipoExcepcion", typeof(int));
                dtExcepciones.Columns.Add("DetalleRespaldo", typeof(string));

                if (request.Excepciones != null && request.Excepciones.Count > 0)
                {
                    foreach (var e in request.Excepciones)
                    {
                        dtExcepciones.Rows.Add(e.IdTipoExcepcion, string.IsNullOrWhiteSpace(e.DetalleRespaldo) ? string.Empty : e.DetalleRespaldo.Trim());
                    }
                }

                // Envío a CapaNegocio
                return NPermiso.GetInstance().RegistrarPermiso(
                    request,
                    usuario.IdUsuario,
                    fechaViajeConvertida,
                    dtParticipantes,
                    dtDocumentos,
                    dtExcepciones
                );
            }
            catch (Exception ex)
            {
                return new Respuesta<DtoPermisoRegistrado>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Error interno en el servidor: " + ex.Message
                };
            }
        }
    }
}