using CapaEntidad.Responses;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CapaPresentacion
{
    public partial class AsistenteVirtual : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (SesionHelper.UsuarioLogueado == null)
            {
                Response.Redirect("~/Login.aspx", true);
                return;
            }
        }

        [WebMethod(EnableSession = true)]
        public static Respuesta<string> ConsultarAsistente(string pregunta)
        {
            if (SesionHelper.UsuarioLogueado == null)
            {
                return new Respuesta<string>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Su sesión ha expirado. Por favor, inicie sesión nuevamente.",
                    Data = string.Empty
                };
            }

            if (string.IsNullOrWhiteSpace(pregunta))
            {
                return new Respuesta<string>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Debe escribir una consulta antes de enviar.",
                    Data = string.Empty
                };
            }

            if (pregunta.Trim().Length > 600)
            {
                return new Respuesta<string>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "La consulta es demasiado extensa (máximo 600 caracteres).",
                    Data = string.Empty
                };
            }

            return AsistenteIA.GetInstance().ConsultarAsistente(pregunta);
        }

    }
}