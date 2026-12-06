using CapaEntidad.DTOs;
using CapaEntidad.Responses;
using CapaNegocio;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CapaPresentacion
{
    public partial class FormularioPermiso : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {

        }

        [WebMethod]
        public static Respuesta<DtoPermisoCompleto> ObtenerPermisoCompleto(int idPermiso)
        {
            if (idPermiso <= 0)
            {
                return new Respuesta<DtoPermisoCompleto>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "El identificador del permiso no es válido."
                };
            }

            try
            {
                return NPermiso.GetInstance().ObtenerPermisoCompleto(idPermiso, null);
            }
            catch (Exception ex)
            {
                return new Respuesta<DtoPermisoCompleto>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Error interno en el servidor: " + ex.Message
                };
            }
        }
    }
}