namespace CapaEntidad.DTOs
{
    public class DtoUsuarioListado
    {
        public int IdUsuario { get; set; }
        public int IdRol { get; set; }
        public string NombreRol { get; set; }
        public string Nombres { get; set; }
        public string Apellidos { get; set; }
        public string NroCi { get; set; }
        public string Correo { get; set; }
        public bool Activo { get; set; }
        public string FechaCreacionLocal { get; set; }
    }
}
