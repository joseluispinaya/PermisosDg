using CapaEntidad.DTOs;
using CapaEntidad.Responses;
using CapaNegocio;
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CapaPresentacion
{
    public partial class InformePermisos : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {

        }

        [WebMethod(EnableSession = true)]
        public static Respuesta<List<DtoReportePorFuncionario>> ReportePermisosPorFuncionario(string fechaInicio, string fechaFin)
        {
            var usuario = SesionHelper.UsuarioLogueado;
            if (usuario == null)
            {
                return new Respuesta<List<DtoReportePorFuncionario>>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Su sesión ha expirado. Recargue la página."
                };
            }

            if (!DateTime.TryParseExact(fechaInicio?.Trim(), "dd/MM/yyyy", CultureInfo.InvariantCulture, DateTimeStyles.None, out DateTime fInicio))
            {
                return new Respuesta<List<DtoReportePorFuncionario>>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "La fecha de inicio no es válida."
                };
            }

            if (!DateTime.TryParseExact(fechaFin?.Trim(), "dd/MM/yyyy", CultureInfo.InvariantCulture, DateTimeStyles.None, out DateTime fFin))
            {
                return new Respuesta<List<DtoReportePorFuncionario>>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "La fecha fin no es válida."
                };
            }

            if (fInicio > fFin)
            {
                return new Respuesta<List<DtoReportePorFuncionario>>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "La fecha de inicio no puede ser mayor a la fecha fin."
                };
            }

            try
            {
                return NPermiso.GetInstance().ReportePermisosPorFuncionario(usuario.IdUsuario, fInicio, fFin);
            }
            catch (Exception ex)
            {
                return new Respuesta<List<DtoReportePorFuncionario>>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Error interno en el servidor: " + ex.Message
                };
            }
        }

    }
}