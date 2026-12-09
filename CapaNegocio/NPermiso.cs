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

        public Respuesta<bool> AnularPermiso(int idPermiso, int idUsuario, string motivo) 
            => DPermiso.GetInstance().AnularPermiso(idPermiso, idUsuario, motivo);

        public Respuesta<List<DtoAuditoriaPermiso>> ListarAuditoriaPorPermiso(int idPermiso)
            => DPermiso.GetInstance().ListarAuditoriaPorPermiso(idPermiso);


        public Respuesta<List<DtoReportePorFuncionario>> ReportePermisosPorFuncionario(int idUsuario, DateTime fechaInicio, DateTime fechaFin) 
            => DPermiso.GetInstance().ReportePermisosPorFuncionario(idUsuario, fechaInicio, fechaFin);

        public Respuesta<List<DtoReporteGeneralFuncionario>> ReporteGeneralFuncionarios(DateTime fechaInicio, DateTime fechaFin)
            => DPermiso.GetInstance().ReporteGeneralFuncionarios(fechaInicio, fechaFin);

        public void RegistrarImpresionPermiso(int idPermiso, int idUsuario, string detalle = "Impresión / descarga de documento PDF") 
            => DPermiso.GetInstance().RegistrarImpresionPermiso(idPermiso, idUsuario, detalle);

    }
}
