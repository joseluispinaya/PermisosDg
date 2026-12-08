namespace CapaEntidad.DTOs
{
    public class DtoAuditoriaPermiso
    {
        public int IdAuditoria { get; set; }
        public string Usuario { get; set; }
        public string NombreRol { get; set; }
        public string Accion { get; set; }
        public string Detalle { get; set; }
        public string FechaHoraLocal { get; set; }
    }
}
