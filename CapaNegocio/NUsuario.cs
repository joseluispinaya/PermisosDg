using CapaDatos;
using CapaEntidad.DTOs;
using CapaEntidad.Responses;
using System;
using System.Collections.Generic;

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

        public Respuesta<List<DtoControlAcceso>> ListarControlAcceso(DateTime? fechaInicio, DateTime? fechaFin, int idUsuario = 0)
        {
            return DUsuario.GetInstance().ListarControlAcceso(fechaInicio, fechaFin, idUsuario);
        }

        public void RegistrarAcceso(int idUsuario, string direccionIP = null, bool exitoso = true)
        {
            DUsuario.GetInstance().RegistrarAcceso(idUsuario, direccionIP, exitoso);
        }

    }
}
