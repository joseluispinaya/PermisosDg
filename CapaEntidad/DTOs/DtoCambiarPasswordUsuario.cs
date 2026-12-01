namespace CapaEntidad.DTOs
{
    public class DtoCambiarPasswordUsuario
    {
        public int IdUsuario { get; set; }
        public string PasswordHash { get; set; }
    }
}
