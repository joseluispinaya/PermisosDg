namespace CapaEntidad.DTOs
{
    public class DtoPermisoBusqueda
    {
        public int IdPermiso { get; set; }
        public string CodigoCorrelativo { get; set; }
        public string TipoPermiso { get; set; }
        public string NombreMenor { get; set; }
        public int IdEstadoEfectivo { get; set; }
        public string EstadoPermiso { get; set; }
        public string UsuarioEmisor { get; set; }
        public string FechaEmisionLocal { get; set; }
    }
}
