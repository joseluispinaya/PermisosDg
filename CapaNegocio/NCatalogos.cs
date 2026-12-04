using System.Collections.Generic;
using CapaDatos;
using CapaEntidad.Entidades;
using CapaEntidad.Responses;

namespace CapaNegocio
{
    public class NCatalogos
    {
        #region "PATRON SINGLETON"
        private static NCatalogos instancia = null;
        private NCatalogos() { }

        public static NCatalogos GetInstance()
        {
            if (instancia == null)
            {
                instancia = new NCatalogos();
            }
            return instancia;
        }
        #endregion

        public Respuesta<List<ETipoPermiso>> ListaTiposPermiso()
            => DCatalogos.GetInstance().ListaTiposPermiso();

        public Respuesta<List<ERequisitoTipoPermiso>> ListaRequisitosPorTipoPermiso(int idTipoPermiso)
            => DCatalogos.GetInstance().ListaRequisitosPorTipoPermiso(idTipoPermiso);

        public Respuesta<List<ETipoExcepcion>> ListaTiposExcepcion()
            => DCatalogos.GetInstance().ListaTiposExcepcion();

        public Respuesta<List<EEstadoPermiso>> ListaEstadosPermiso()
            => DCatalogos.GetInstance().ListaEstadosPermiso();

        public Respuesta<List<ERolParticipante>> ListaRolesParticipante()
            => DCatalogos.GetInstance().ListaRolesParticipante();
    }
}
