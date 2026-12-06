using System;
using System.Collections.Generic;

namespace CapaEntidad.DTOs
{
    public class DtoPermisoCompleto
    {
        public DtoPermisoCabecera Cabecera { get; set; }
        public List<DtoPermisoParticipanteDetalle> Participantes { get; set; } = new List<DtoPermisoParticipanteDetalle>();
        public List<DtoPermisoDocumentoDetalle> Documentos { get; set; } = new List<DtoPermisoDocumentoDetalle>();
        public List<DtoPermisoExcepcionDetalle> Excepciones { get; set; } = new List<DtoPermisoExcepcionDetalle>();
    }

    public class DtoPermisoCabecera
    {
        public int IdPermiso { get; set; }
        public string CodigoCorrelativo { get; set; }
        public int IdTipoPermiso { get; set; }
        public string TipoPermiso { get; set; }
        public int IdUsuarioEmisor { get; set; }
        public string UsuarioEmisor { get; set; }
        public string CiUsuarioEmisor { get; set; }
        public string FechaEmisionLocal { get; set; }
        public string FechaVencimientoLocal { get; set; }
        public string Origen { get; set; }
        public string Destino { get; set; }
        public string FechaViajeStr { get; set; }
        public string MotivoViaje { get; set; }
        public string InstitucionSolicitante { get; set; }
        public int IdEstadoEfectivo { get; set; }
        public string EstadoPermiso { get; set; }
        public string Observaciones { get; set; }
    }

    public class DtoPermisoParticipanteDetalle
    {
        public int IdParticipante { get; set; }
        public int IdPersona { get; set; }
        public string NroCi { get; set; }
        public string Nombres { get; set; }
        public string Apellidos { get; set; }
        public string Sexo { get; set; }
        public DateTime? FechaNacimiento { get; set; }
        public string Celular { get; set; }
        public string Direccion { get; set; }
        public int IdRolParticipante { get; set; }
        public string RolEnPermiso { get; set; }
        public int IdMenorAsociado { get; set; }
        public bool FirmoPresencialmente { get; set; }

        public string NombreCompleto => $"{Nombres} {Apellidos}";

        public string FechaNacimientoStr =>
            FechaNacimiento.HasValue ? FechaNacimiento.Value.ToString("dd/MM/yyyy") : "";

        public string Edad
        {
            get
            {
                if (!FechaNacimiento.HasValue) return "Sin registro";

                DateTime hoy = DateTime.Today;
                int edad = hoy.Year - FechaNacimiento.Value.Year;

                if (FechaNacimiento.Value.Date > hoy.AddYears(-edad))
                {
                    edad--;
                }

                if (edad < 1) return "Menor de 1 año";
                return edad == 1 ? "1 año" : $"{edad} años";
            }
        }
    }

    public class DtoPermisoDocumentoDetalle
    {
        public int IdPermisoDocumento { get; set; }
        public int IdRequisito { get; set; }
        public string NombreRequisito { get; set; }
        public int IdPersona { get; set; }
        public bool OriginalVerificado { get; set; }
        public bool FotocopiasEntregadas { get; set; }
    }

    public class DtoPermisoExcepcionDetalle
    {
        public int IdPermisoExcepcion { get; set; }
        public int IdTipoExcepcion { get; set; }
        public string TipoExcepcion { get; set; }
        public string DetalleRespaldo { get; set; }
    }
}
