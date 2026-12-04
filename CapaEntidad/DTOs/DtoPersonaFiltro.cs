using System;

namespace CapaEntidad.DTOs
{
    public class DtoPersonaFiltro
    {
        public int IdPersona { get; set; }
        public string NroCi { get; set; }
        public string Nombres { get; set; }
        public string Apellidos { get; set; }
        public string Sexo { get; set; }
        public DateTime? FechaNacimiento { get; set; }
        public string Celular { get; set; }
        public string Edad
        {
            get
            {
                if (!FechaNacimiento.HasValue)
                {
                    return string.Empty;
                }

                int edad = DateTime.Today.Year - FechaNacimiento.Value.Year;
                if (edad < 0)
                {
                    edad = 0;
                }

                return edad == 1 ? "1 año" : edad + " años";
            }
        }
    }
}
