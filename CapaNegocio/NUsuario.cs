using System.Collections.Generic;
using CapaDatos;
using CapaEntidad.DTOs;
using CapaEntidad.Responses;

namespace CapaNegocio
{
    public class NUsuario
    {
        #region "PATRON SINGLETON"
        private static NUsuario instancia = null;
        private NUsuario() { }

        public static NUsuario GetInstance()
        {
            if (instancia == null)
            {
                instancia = new NUsuario();
            }
            return instancia;
        }
        #endregion

        public Respuesta<List<DtoRol>> ListaRoles()
        {
            return DUsuario.GetInstance().ListaRoles();
        }

        public Respuesta<DtoUsuarioLogin> LoginUsuario(string correo)
        {
            return DUsuario.GetInstance().LoginUsuario(correo);
        }

        public Respuesta<List<DtoUsuarioListado>> ListaUsuarios()
        {
            return DUsuario.GetInstance().ListaUsuarios();
        }

        public Respuesta<int> GuardarOrEditUsuario(DtoGuardarUsuario usuario)
        {
            return DUsuario.GetInstance().GuardarOrEditUsuario(usuario);
        }

        public Respuesta<int> CambiarPasswordUsuario(DtoCambiarPasswordUsuario usuario)
        {
            return DUsuario.GetInstance().CambiarPasswordUsuario(usuario);
        }
    }
}
