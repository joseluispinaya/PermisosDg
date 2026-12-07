using CapaDatos;
using CapaEntidad.DTOs;
using CapaEntidad.Responses;
using System;
using System.Collections.Generic;
using System.Data;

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

        public Respuesta<List<DtoPermisoBusqueda>> BuscarPermisos(
            string tipoBusqueda,
            DateTime? fechaInicio,
            DateTime? fechaFin,
            string filtro,
            int idEstadoPermiso)
            => DPermiso.GetInstance().BuscarPermisos(tipoBusqueda, fechaInicio, fechaFin, filtro, idEstadoPermiso);


    }
}
