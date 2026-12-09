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
    public partial class ReporteGeneral : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (SesionHelper.UsuarioLogueado == null)
            {
                Response.Redirect("~/Login.aspx", true);
                return;
            }

            if (!SesionHelper.EsResponsable())
            {
                Response.Redirect("~/AccesoDenegado.aspx", true);
            }
        }

        [WebMethod(EnableSession = true)]
        public static Respuesta<List<DtoReporteGeneralFuncionario>> ReporteGeneralFuncionarios(string fechaInicio, string fechaFin)
        {
            if (SesionHelper.UsuarioLogueado == null)
            {
                return new Respuesta<List<DtoReporteGeneralFuncionario>>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Su sesión ha expirado. Recargue la página."
                };
            }

            if (!SesionHelper.EsResponsable())
            {
                return new Respuesta<List<DtoReporteGeneralFuncionario>>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "No tiene permisos para consultar el reporte general."
                };
            }

            if (!DateTime.TryParseExact(fechaInicio?.Trim(), "dd/MM/yyyy", CultureInfo.InvariantCulture, DateTimeStyles.None, out DateTime fInicio) ||
                !DateTime.TryParseExact(fechaFin?.Trim(), "dd/MM/yyyy", CultureInfo.InvariantCulture, DateTimeStyles.None, out DateTime fFin))
            {
                return new Respuesta<List<DtoReporteGeneralFuncionario>>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Debe ingresar fechas válidas (dd/MM/yyyy)."
                };
            }

            if (fInicio > fFin)
            {
                return new Respuesta<List<DtoReporteGeneralFuncionario>>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "La fecha de inicio no puede ser mayor a la fecha fin."
                };
            }

            try
            {
                return NPermiso.GetInstance().ReporteGeneralFuncionarios(fInicio, fFin);
            }
            catch (Exception ex)
            {
                return new Respuesta<List<DtoReporteGeneralFuncionario>>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Error interno en el servidor: " + ex.Message
                };
            }
        }

        [WebMethod(EnableSession = true)]
        public static Respuesta<List<DtoReportePorFuncionario>> DetallePermisosPorFuncionario(int idUsuario, string fechaInicio, string fechaFin)
        {
            if (SesionHelper.UsuarioLogueado == null)
            {
                return new Respuesta<List<DtoReportePorFuncionario>>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Su sesión ha expirado. Recargue la página."
                };
            }

            if (!SesionHelper.EsResponsable())
            {
                return new Respuesta<List<DtoReportePorFuncionario>>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "No tiene permisos para ver este detalle."
                };
            }

            if (idUsuario <= 0)
            {
                return new Respuesta<List<DtoReportePorFuncionario>>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "El identificador del funcionario no es válido."
                };
            }

            if (!DateTime.TryParseExact(fechaInicio?.Trim(), "dd/MM/yyyy", CultureInfo.InvariantCulture, DateTimeStyles.None, out DateTime fInicio) ||
                !DateTime.TryParseExact(fechaFin?.Trim(), "dd/MM/yyyy", CultureInfo.InvariantCulture, DateTimeStyles.None, out DateTime fFin))
            {
                return new Respuesta<List<DtoReportePorFuncionario>>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "El rango de fechas no es válido."
                };
            }

            try
            {
                return NPermiso.GetInstance().ReportePermisosPorFuncionario(idUsuario, fInicio, fFin);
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