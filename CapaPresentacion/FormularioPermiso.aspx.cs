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

        [WebMethod(EnableSession = true)]
        public static Respuesta<DtoPermisoCompleto> ObtenerPermisoCompleto(int idPermiso)
        {
            var usuario = SesionHelper.UsuarioLogueado;
            if (usuario == null)
            {
                return new Respuesta<DtoPermisoCompleto>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Su sesión ha expirado. Recargue la página."
                };
            }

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

        [WebMethod(EnableSession = true)]
        public static Respuesta<bool> RegistrarImpresionPermiso(int idPermiso, string motivo)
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
                    Mensaje = "Debe ingresar un motivo de la impresión válido (mínimo 5 caracteres)."
                };
            }

            try
            {
                NPermiso.GetInstance().RegistrarImpresionPermiso(idPermiso, usuario.IdUsuario, motivo.Trim());
                return new Respuesta<bool>
                {
                    Estado = true,
                    Valor = "success",
                    Mensaje = "Impresión del permiso registrada correctamente."
                };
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

    }
}