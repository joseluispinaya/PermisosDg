using System.Collections.Generic;
using CapaDatos;
using CapaEntidad.DTOs;
using CapaEntidad.Entidades;
using CapaEntidad.Responses;

namespace CapaNegocio
{
    public class NPersona
    {
        #region "PATRON SINGLETON"
        private static NPersona instancia = null;
        private NPersona() { }

        public static NPersona GetInstance()
        {
            if (instancia == null)
            {
                instancia = new NPersona();
            }
            return instancia;
        }
        #endregion

        public Respuesta<int> GuardarOrEditPersona(DtoGuardarPersona persona)
            => DPersona.GetInstance().GuardarOrEditPersona(persona);

        public Respuesta<List<DtoPersonaListadoPaginado>> ListarPersonasPaginado(int omitir, int tamanoPagina, string buscar)
            => DPersona.GetInstance().ListarPersonasPaginado(omitir, tamanoPagina, buscar);

        public Respuesta<List<DtoPersonaFiltro>> FiltroPersonas(string busqueda)
            => DPersona.GetInstance().FiltroPersonas(busqueda);

        public Respuesta<EPersona> ObtenerPersonaPorCi(string nroCi)
            => DPersona.GetInstance().ObtenerPersonaPorCi(nroCi);

        public Respuesta<bool> CambiarEstadoPersona(int idPersona, int idUsuario, bool estado, string detalle) 
            => DPersona.GetInstance().CambiarEstadoPersona(idPersona, idUsuario, estado, detalle);

        public Respuesta<List<DtoAlertaPersona>> ListarAlertasPorPersona(int idPersona)
            => DPersona.GetInstance().ListarAlertasPorPersona(idPersona);

    }
}
