using System;

namespace CapaEntidad.DTOs
{
    public class DtoGuardarPersona
    {
        public int IdPersona { get; set; }
        public string NroCi { get; set; }
        public string Nombres { get; set; }
        public string Apellidos { get; set; }
        public string Sexo { get; set; }
        public string FechaNacimientoStr { get; set; }
        public DateTime? FechaNacimiento { get; set; }
        public string Celular { get; set; }
        public string Direccion { get; set; }
    }
}
