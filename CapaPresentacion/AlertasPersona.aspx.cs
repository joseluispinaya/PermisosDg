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
    public partial class AlertasPersona : System.Web.UI.Page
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
        public static Respuesta<bool> CambiarEstadoPersona(int idPersona, bool estado, string detalle)
        {
            var usuario = SesionHelper.UsuarioLogueado;
            if (usuario == null)
            {
                return new Respuesta<bool>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Su sesión ha expirado. Recargue la página.",
                    Data = false
                };
            }

            if (!SesionHelper.EsResponsable())
            {
                return new Respuesta<bool>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "No tiene permisos para modificar el estado de las personas.",
                    Data = false
                };
            }

            if (idPersona <= 0)
            {
                return new Respuesta<bool>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "El identificador de la persona no es válido.",
                    Data = false
                };
            }

            if (string.IsNullOrWhiteSpace(detalle))
            {
                return new Respuesta<bool>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Debe ingresar el motivo o justificación del cambio de estado.",
                    Data = false
                };
            }

            string detalleLimpio = detalle.Trim();
            if (detalleLimpio.Length > 500)
            {
                return new Respuesta<bool>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "El motivo no puede superar los 500 caracteres.",
                    Data = false
                };
            }

            try
            {
                return NPersona.GetInstance().CambiarEstadoPersona(idPersona, usuario.IdUsuario, estado, detalleLimpio);
            }
            catch (Exception ex)
            {
                return new Respuesta<bool>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Error interno en el servidor: " + ex.Message,
                    Data = false
                };
            }
        }

        [WebMethod(EnableSession = true)]
        public static Respuesta<List<DtoAlertaPersona>> ListarAlertasPorPersona(int idPersona)
        {
            if (SesionHelper.UsuarioLogueado == null)
            {
                return new Respuesta<List<DtoAlertaPersona>>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Su sesión ha expirado. Recargue la página.",
                    Data = new List<DtoAlertaPersona>()
                };
            }

            if (!SesionHelper.EsResponsable())
            {
                return new Respuesta<List<DtoAlertaPersona>>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "No tiene permisos para consultar el historial de alertas.",
                    Data = new List<DtoAlertaPersona>()
                };
            }

            if (idPersona <= 0)
            {
                return new Respuesta<List<DtoAlertaPersona>>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "El identificador de la persona no es válido.",
                    Data = new List<DtoAlertaPersona>()
                };
            }

            try
            {
                return NPersona.GetInstance().ListarAlertasPorPersona(idPersona);
            }
            catch (Exception ex)
            {
                return new Respuesta<List<DtoAlertaPersona>>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Error interno en el servidor: " + ex.Message,
                    Data = new List<DtoAlertaPersona>()
                };
            }
        }

    }
}