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
    public partial class ControlPermisos : System.Web.UI.Page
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
        public static Respuesta<bool> AnularPermiso(int idPermiso, string motivo)
        {
            var usuario = SesionHelper.UsuarioLogueado;
            if (usuario == null)
            {
                return new Respuesta<bool>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Su sesión ha expirado. Recargue la página."
                };
            }

            if (!SesionHelper.EsResponsable())
            {
                return new Respuesta<bool>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Solo el Responsable de Unidad tiene permisos para anular un permiso."
                };
            }

            if (idPermiso <= 0)
            {
                return new Respuesta<bool>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "El identificador del permiso no es válido."
                };
            }

            if (string.IsNullOrWhiteSpace(motivo) || motivo.Trim().Length < 5)
            {
                return new Respuesta<bool>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Debe ingresar un motivo de anulación válido (mínimo 5 caracteres)."
                };
            }

            try
            {
                return NPermiso.GetInstance().AnularPermiso(idPermiso, usuario.IdUsuario, motivo.Trim());
            }
            catch (Exception ex)
            {
                return new Respuesta<bool>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Error interno en el servidor: " + ex.Message
                };
            }
        }

        [WebMethod(EnableSession = true)]
        public static Respuesta<List<DtoAuditoriaPermiso>> ListarAuditoriaPorPermiso(int idPermiso)
        {
            var usuario = SesionHelper.UsuarioLogueado;
            if (usuario == null)
            {
                return new Respuesta<List<DtoAuditoriaPermiso>>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Su sesión ha expirado. Recargue la página."
                };
            }

            if (idPermiso <= 0)
            {
                return new Respuesta<List<DtoAuditoriaPermiso>>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "El identificador del permiso no es válido."
                };
            }

            try
            {
                return NPermiso.GetInstance().ListarAuditoriaPorPermiso(idPermiso);
            }
            catch (Exception ex)
            {
                return new Respuesta<List<DtoAuditoriaPermiso>>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Error interno en el servidor: " + ex.Message
                };
            }
        }
    }
}