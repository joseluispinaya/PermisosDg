using System;
using System.Web.UI;

namespace CapaPresentacion
{
    public partial class PageMaster : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Response.AppendHeader("Cache-Control", "no-store");

            var usuario = SesionHelper.UsuarioLogueado;

            if (usuario == null)
            {
                Response.Redirect("~/Login.aspx", true);
            }
        }
    }
}