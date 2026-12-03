using System;
using System.Web;
using CapaEntidad.DTOs;

namespace CapaPresentacion
{
    public class SesionHelper
    {
        private const string UsuarioSesionKey = "UsuarioLogueado";
        private const string TipoUsuarioSesionKey = "TipoUsuario";

        public static DtoUsuarioLogin UsuarioLogueado
        {
            get
            {
                if (HttpContext.Current == null || HttpContext.Current.Session == null)
                {
                    return null;
                }

                return HttpContext.Current.Session[UsuarioSesionKey] as DtoUsuarioLogin;
            }
        }

        public static void SetUsuarioLogueado(DtoUsuarioLogin usuario)
        {
            if (HttpContext.Current == null || HttpContext.Current.Session == null)
            {
                return;
            }

            HttpContext.Current.Session[UsuarioSesionKey] = usuario;
        }

        public static string TipoUsuario
        {
            get
            {
                if (HttpContext.Current == null || HttpContext.Current.Session == null)
                {
                    return string.Empty;
                }

                return Convert.ToString(HttpContext.Current.Session[TipoUsuarioSesionKey] ?? string.Empty);
            }
        }

        public static void SetTipoUsuario(string tipoUsuario)
        {
            if (HttpContext.Current == null || HttpContext.Current.Session == null)
            {
                return;
            }

            HttpContext.Current.Session[TipoUsuarioSesionKey] = tipoUsuario;
        }

        public static bool EsResponsable()
        {
            return string.Equals(TipoUsuario, "Responsable", StringComparison.OrdinalIgnoreCase);
        }

        public static void CerrarSesion()
        {
            if (HttpContext.Current == null || HttpContext.Current.Session == null)
            {
                return;
            }

            HttpContext.Current.Session.Remove(UsuarioSesionKey);
            HttpContext.Current.Session.Remove(TipoUsuarioSesionKey);
            HttpContext.Current.Session.Clear();
            HttpContext.Current.Session.Abandon();
        }
    }
}