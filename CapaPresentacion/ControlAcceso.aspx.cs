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
    public partial class ControlAcceso : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {

        }

        [WebMethod]
        public static Respuesta<List<DtoControlAcceso>> ListarControlAcceso(string fechaInicio, string fechaFin, int idUsuario)
        {
            DateTime? fInicio = null;
            DateTime? fFin = null;

            if (!string.IsNullOrWhiteSpace(fechaInicio))
            {
                if (!DateTime.TryParseExact(fechaInicio.Trim(), "dd/MM/yyyy", CultureInfo.InvariantCulture, DateTimeStyles.None, out DateTime dtIni))
                {
                    return new Respuesta<List<DtoControlAcceso>>
                    {
                        Estado = false,
                        Valor = "warning",
                        Mensaje = "La fecha de inicio no tiene un formato válido (dd/MM/yyyy)."
                    };
                }
                fInicio = dtIni;
            }

            if (!string.IsNullOrWhiteSpace(fechaFin))
            {
                if (!DateTime.TryParseExact(fechaFin.Trim(), "dd/MM/yyyy", CultureInfo.InvariantCulture, DateTimeStyles.None, out DateTime dtFin))
                {
                    return new Respuesta<List<DtoControlAcceso>>
                    {
                        Estado = false,
                        Valor = "warning",
                        Mensaje = "La fecha fin no tiene un formato válido (dd/MM/yyyy)."
                    };
                }
                fFin = dtFin;
            }

            if (fInicio.HasValue && fFin.HasValue && fInicio.Value > fFin.Value)
            {
                return new Respuesta<List<DtoControlAcceso>>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "La fecha de inicio no puede ser mayor a la fecha fin."
                };
            }

            try
            {
                return NUsuario.GetInstance().ListarControlAcceso(fInicio, fFin, idUsuario);
            }
            catch (Exception ex)
            {
                return new Respuesta<List<DtoControlAcceso>>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Error interno en el servidor: " + ex.Message
                };
            }
        }

    }
}