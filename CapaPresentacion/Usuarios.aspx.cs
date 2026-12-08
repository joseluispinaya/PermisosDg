using CapaEntidad.DTOs;
using CapaEntidad.Responses;
using CapaNegocio;
using System;
using System.Collections.Generic;
using System.Web.Services;
using System.Web.UI;

namespace CapaPresentacion
{
    public partial class Usuarios : System.Web.UI.Page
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

        [WebMethod]
        public static Respuesta<List<DtoRol>> ListaRoles()
        {
            return NUsuario.GetInstance().ListaRoles();
        }

        [WebMethod]
        public static Respuesta<List<DtoUsuarioListado>> ListaUsuarios()
        {
            return NUsuario.GetInstance().ListaUsuarios();
        }

        [WebMethod]
        public static Respuesta<int> GuardarOrEditUsuario(DtoGuardarUsuario objeto)
        {
            if (objeto == null)
            {
                return new Respuesta<int>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Debe enviar la información del usuario.",
                    Data = 0
                };
            }

            if (objeto.IdRol <= 0 ||
                string.IsNullOrWhiteSpace(objeto.Nombres) ||
                string.IsNullOrWhiteSpace(objeto.Apellidos) ||
                string.IsNullOrWhiteSpace(objeto.NroCi) ||
                string.IsNullOrWhiteSpace(objeto.Correo))
            {
                return new Respuesta<int>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Complete todos los campos obligatorios del usuario.",
                    Data = 0
                };
            }

            try
            {
                objeto.Nombres = objeto.Nombres.Trim();
                objeto.Apellidos = objeto.Apellidos.Trim();
                objeto.NroCi = objeto.NroCi.Trim();
                objeto.Correo = objeto.Correo.Trim();

                if (objeto.IdUsuario == 0)
                {
                    objeto.PasswordHash = Utilidades.GetInstance().Hash(objeto.NroCi);
                }

                return NUsuario.GetInstance().GuardarOrEditUsuario(objeto);
            }
            catch (Exception)
            {
                return new Respuesta<int>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Ocurrió un error interno al guardar el usuario.",
                    Data = 0
                };
            }
        }
    }
}