using CapaEntidad.DTOs;
using CapaEntidad.Responses;
using CapaNegocio;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CapaPresentacion
{
    public partial class VerificacionPermiso : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {

        }

        [WebMethod]
        public static Respuesta<DtoPermisoCompleto> VerificarPermiso(string codigo)
        {
            if (string.IsNullOrWhiteSpace(codigo))
            {
                return new Respuesta<DtoPermisoCompleto>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Debe ingresar un código de permiso válido."
                };
            }

            try
            {
                var respuesta = NPermiso.GetInstance().ObtenerPermisoCompleto(0, codigo.Trim());

                if (respuesta.Estado && respuesta.Data != null)
                {
                    // Limpiar datos sensibles / internos antes de enviar a la vista pública
                    if (respuesta.Data.Cabecera != null)
                    {
                        respuesta.Data.Cabecera.CiUsuarioEmisor = string.Empty;
                        respuesta.Data.Cabecera.Observaciones = string.Empty;
                    }

                    if (respuesta.Data.Participantes != null)
                    {
                        foreach (var p in respuesta.Data.Participantes)
                        {
                            p.Celular = string.Empty;
                            p.Direccion = string.Empty;
                        }
                    }

                    respuesta.Data.Documentos = new List<DtoPermisoDocumentoDetalle>();
                    respuesta.Data.Excepciones = new List<DtoPermisoExcepcionDetalle>();
                }

                return respuesta;
            }
            catch (Exception)
            {
                return new Respuesta<DtoPermisoCompleto>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Ocurrió un error al verificar el permiso. Intente nuevamente."
                };
            }
        }
    }
}