using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace CapaPresentacion
{
    public partial class PageMaster : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Response.AppendHeader("Cache-Control", "no-store");
            // 1. Validar que exista sesión
            // var usuario = SesionHelper.UsuarioLogueado;
            // si no hay usuario logueado, redirigir al login
            // Response.Redirect("~/Login.aspx");
        }
    }
}