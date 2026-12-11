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
        public bool Estado { get; set; }
        public string MotivoAlerta { get; set; }
        public int EdadNumero
        {
            get
            {
                if (!FechaNacimiento.HasValue)
                {
                    return 0;
                }

                DateTime hoy = DateTime.Today;
                DateTime nacimiento = FechaNacimiento.Value.Date;
                int edad = hoy.Year - nacimiento.Year;

                if (nacimiento > hoy.AddYears(-edad))
                {
                    edad--;
                }

                return edad < 0 ? 0 : edad;
            }
        }
        public string Edad
        {
            get
            {
                if (!FechaNacimiento.HasValue)
                {
                    return string.Empty;
                }

                if (EdadNumero < 1)
                {
                    return "Menor de 1 año";
                }

                return EdadNumero == 1 ? "1 año" : $"{EdadNumero} años";
            }
        }
    }
}
