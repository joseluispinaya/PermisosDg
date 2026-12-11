using System;

namespace CapaEntidad.DTOs
{
    public class DtoAlertaPersona
    {
        public int IdAlerta { get; set; }
        public int IdPersona { get; set; }
        public int IdUsuario { get; set; }
        public string Usuario { get; set; }
        public bool EstadoAplicado { get; set; }
        public string Detalle { get; set; }
        public DateTime FechaHora { get; set; }

        public string FechaHoraTexto => FechaHora.ToString("dd/MM/yyyy HH:mm");
        public string EstadoTexto => EstadoAplicado ? "Habilitado" : "Restringido";
    }
}
