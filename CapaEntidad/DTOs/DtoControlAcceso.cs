namespace CapaEntidad.DTOs
{
    public class DtoControlAcceso
    {
        public int IdAcceso { get; set; }
        public int IdUsuario { get; set; }
        public string Usuario { get; set; }
        public string NombreRol { get; set; }
        public string FechaHoraLocal { get; set; }
        public string DireccionIP { get; set; }
        public bool Exitoso { get; set; }
    }
}
