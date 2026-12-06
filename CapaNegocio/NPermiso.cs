using System;
using System.Data;
using CapaDatos;
using CapaEntidad.DTOs;
using CapaEntidad.Responses;

namespace CapaNegocio
{
    public class NPermiso
    {
        #region "PATRON SINGLETON"
        private static NPermiso instancia = null;
        private NPermiso() { }

        public static NPermiso GetInstance()
        {
            if (instancia == null)
            {
                instancia = new NPermiso();
            }
            return instancia;
        }
        #endregion

        public Respuesta<DtoPermisoRegistrado> RegistrarPermiso(
            DtoPermisoRegistro objeto,
            int idUsuarioEmisor,
            DateTime fechaViaje,
            DataTable dtParticipantes,
            DataTable dtDocumentos,
            DataTable dtExcepciones)
            => DPermiso.GetInstance().RegistrarPermiso(objeto, idUsuarioEmisor, fechaViaje, dtParticipantes, dtDocumentos, dtExcepciones);

        public Respuesta<DtoPermisoCompleto> ObtenerPermisoCompleto(int idPermiso = 0, string codigo = null) 
            => DPermiso.GetInstance().ObtenerPermisoCompleto(idPermiso, codigo);

    }
}
