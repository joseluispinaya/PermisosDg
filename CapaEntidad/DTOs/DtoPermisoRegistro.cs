using System.Collections.Generic;

namespace CapaEntidad.DTOs
{
    public class DtoPermisoRegistro
    {
        public int IdTipoPermiso { get; set; }
        public string Origen { get; set; }
        public string Destino { get; set; }
        public string FechaViaje { get; set; }
        public string MotivoViaje { get; set; }
        public string InstitucionSolicitante { get; set; }
        public string Observaciones { get; set; }

        public List<DtoPermisoParticipanteItem> Participantes { get; set; }
        public List<DtoPermisoDocumentoItem> Documentos { get; set; }
        public List<DtoPermisoExcepcionItem> Excepciones { get; set; }
    }

    public class DtoPermisoParticipanteItem
    {
        public int IdPersona { get; set; }
        public int IdRolParticipante { get; set; }
        public int? IdMenorAsociado { get; set; }
        public bool FirmoPresencialmente { get; set; }
    }

    public class DtoPermisoDocumentoItem
    {
        public int IdRequisito { get; set; }
        public int? IdPersona { get; set; }
        public bool OriginalVerificado { get; set; }
        public bool FotocopiasEntregadas { get; set; }
    }

    public class DtoPermisoExcepcionItem
    {
        public int IdTipoExcepcion { get; set; }
        public string DetalleRespaldo { get; set; }
    }
}
