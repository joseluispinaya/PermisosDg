using System;
using System.Web;
using CapaEntidad.DTOs;

namespace CapaPresentacion
{
    public class SesionHelper
    {
        private const string UsuarioSesionKey = "UsuarioLogueado";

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

        public static void CerrarSesion()
        {
            if (HttpContext.Current == null || HttpContext.Current.Session == null)
            {
                return;
            }

            HttpContext.Current.Session.Remove(UsuarioSesionKey);
        }
    }
}