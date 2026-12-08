namespace CapaEntidad.DTOs
{
    public class DtoReportePorFuncionario
    {
        public int IdTipoPermiso { get; set; }
        public string TipoPermiso { get; set; }
        public int TotalPorTipo { get; set; }
        public int TotalEmitidos { get; set; }
    }
}
