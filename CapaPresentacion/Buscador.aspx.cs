using CapaEntidad.DTOs;
using CapaEntidad.Entidades;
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
    public partial class Buscador : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {

        }

        [WebMethod]
        public static Respuesta<List<EEstadoPermiso>> ListaEstadosPermiso()
            => NCatalogos.GetInstance().ListaEstadosPermiso();

        [WebMethod]
        public static Respuesta<List<DtoPermisoBusqueda>> BuscarPermisos(
            string tipoBusqueda,
            string fechaInicio,
            string fechaFin,
            string filtro,
            int idEstadoPermiso)
        {
            DateTime? fInicio = null;
            DateTime? fFin = null;

            if (tipoBusqueda == "fecha")
            {
                if (!string.IsNullOrWhiteSpace(fechaInicio))
                {
                    if (!DateTime.TryParseExact(fechaInicio, "dd/MM/yyyy", CultureInfo.InvariantCulture, DateTimeStyles.None, out DateTime dtIni))
                        return new Respuesta<List<DtoPermisoBusqueda>> { Estado = false, Valor = "warning", Mensaje = "La fecha de inicio no es válida." };
                    fInicio = dtIni;
                }

                if (!string.IsNullOrWhiteSpace(fechaFin))
                {
                    if (!DateTime.TryParseExact(fechaFin, "dd/MM/yyyy", CultureInfo.InvariantCulture, DateTimeStyles.None, out DateTime dtFin))
                        return new Respuesta<List<DtoPermisoBusqueda>> { Estado = false, Valor = "warning", Mensaje = "La fecha fin no es válida." };
                    fFin = dtFin;
                }
            }

            return NPermiso.GetInstance().BuscarPermisos(tipoBusqueda, fInicio, fFin, filtro, idEstadoPermiso);
        }

    }
}