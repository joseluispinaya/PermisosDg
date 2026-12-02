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

        }

        [WebMethod(EnableSession = true)]
        public static Respuesta<List<DtoRol>> ListaRoles()
        {
            var usuario = SesionHelper.UsuarioLogueado;

            if (usuario == null)
            {
                return new Respuesta<List<DtoRol>>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Su sesión ha expirado. Recargue la página.",
                    Data = new List<DtoRol>()
                };
            }

            try
            {
                return NUsuario.GetInstance().ListaRoles();
            }
            catch (Exception)
            {
                return new Respuesta<List<DtoRol>>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Ocurrió un error interno al listar los roles.",
                    Data = new List<DtoRol>()
                };
            }
        }

        [WebMethod(EnableSession = true)]
        public static Respuesta<List<DtoUsuarioListado>> ListaUsuarios()
        {
            var usuario = SesionHelper.UsuarioLogueado;

            if (usuario == null)
            {
                return new Respuesta<List<DtoUsuarioListado>>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Su sesión ha expirado. Recargue la página.",
                    Data = new List<DtoUsuarioListado>()
                };
            }

            try
            {
                return NUsuario.GetInstance().ListaUsuarios();
            }
            catch (Exception)
            {
                return new Respuesta<List<DtoUsuarioListado>>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Ocurrió un error interno al listar los usuarios.",
                    Data = new List<DtoUsuarioListado>()
                };
            }
        }

        [WebMethod(EnableSession = true)]
        public static Respuesta<int> GuardarOrEditUsuario(DtoGuardarUsuario objeto)
        {
            var usuario = SesionHelper.UsuarioLogueado;

            if (usuario == null)
            {
                return new Respuesta<int>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Su sesión ha expirado. Recargue la página.",
                    Data = 0
                };
            }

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