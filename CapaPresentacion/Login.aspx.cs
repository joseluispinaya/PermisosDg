using CapaEntidad.DTOs;
using CapaEntidad.Responses;
using CapaNegocio;
using System;
using System.Web;
using System.Web.Services;
using System.Web.UI;

namespace CapaPresentacion
{
    public partial class Login : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Response.AppendHeader("Cache-Control", "no-store");
        }

        [WebMethod(EnableSession = true)]
        public static Respuesta<DtoUsuarioLogin> InicioSesion(string Correo, string Clave)
        {
            if (string.IsNullOrWhiteSpace(Correo) || string.IsNullOrWhiteSpace(Clave))
            {
                return new Respuesta<DtoUsuarioLogin>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Ingrese su correo y contraseña."
                };
            }

            try
            {
                var utilidades = Utilidades.GetInstance();
                var correo = Correo.Trim().ToLowerInvariant();
                var clave = Clave.Trim();
                string ipCliente = utilidades.ObtenerIpCliente();

                var resp = NUsuario.GetInstance().LoginUsuario(correo);

                if (!resp.Estado || resp.Data == null)
                {
                    return new Respuesta<DtoUsuarioLogin>
                    {
                        Estado = false,
                        Valor = "warning",
                        Mensaje = string.IsNullOrWhiteSpace(resp.Mensaje)
                            ? "Usuario o contraseña incorrectos."
                            : resp.Mensaje
                    };
                }

                var objUser = resp.Data;

                if (!objUser.Activo)
                {
                    NUsuario.GetInstance().RegistrarAcceso(objUser.IdUsuario, ipCliente, false);
                    return new Respuesta<DtoUsuarioLogin>
                    {
                        Estado = false,
                        Valor = "warning",
                        Mensaje = "Su cuenta se encuentra inactiva."
                    };
                }

                // Verificamos la contraseña (BCrypt)
                bool passCorrecta = Utilidades.GetInstance().Verify(clave, objUser.PasswordHash);

                if (!passCorrecta)
                {
                    NUsuario.GetInstance().RegistrarAcceso(objUser.IdUsuario, ipCliente, false);

                    return new Respuesta<DtoUsuarioLogin>
                    {
                        Estado = false,
                        Valor = "warning",
                        Mensaje = "Usuario o contraseña incorrectos."
                    };
                }

                // Limpiamos la clave antes de guardarla en sesión
                objUser.PasswordHash = "";

                // Guardamos en sesión el objeto limpio
                SesionHelper.SetUsuarioLogueado(objUser);
                NUsuario.GetInstance().RegistrarAcceso(objUser.IdUsuario, ipCliente, true);

                if (objUser.IdRol == 1)
                {
                    SesionHelper.SetTipoUsuario("Responsable");
                }
                else
                {
                    SesionHelper.SetTipoUsuario("Tecnico");
                }

                return new Respuesta<DtoUsuarioLogin>
                {
                    Estado = true,
                    Data = objUser, // Mandamos datos del usuario para tambien guardarlo en sessionStorage o localStorage
                    Valor = "Inicio.aspx", // Mandamos la ruta al JS
                    Mensaje = "Bienvenido al sistema"
                };
            }
            catch (Exception)
            {
                return new Respuesta<DtoUsuarioLogin>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Ocurrió un error interno al iniciar sesión. Intente nuevamente."
                };
            }
        }

        [WebMethod(EnableSession = true)]
        public static Respuesta<int> CerrarSesion()
        {
            try
            {
                SesionHelper.CerrarSesion();

                return new Respuesta<int>
                {
                    Estado = true,
                    Valor = "success",
                    Mensaje = "Sesión cerrada correctamente.",
                    Data = 1
                };
            }
            catch (Exception)
            {
                return new Respuesta<int>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "No fue posible cerrar la sesión en el servidor.",
                    Data = 0
                };
            }
        }
    }
}