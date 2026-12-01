using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace CapaDatos
{
    public class ConexionBD
    {
        #region "PATRON SINGLETON"
        private static ConexionBD conexion = null;

        private ConexionBD() { }

        public static ConexionBD GetInstance()
        {
            if (conexion == null)
            {
                conexion = new ConexionBD();
            }
            return conexion;
        }
        #endregion


        public SqlConnection ConexionDB()
        {
            // Lee la cadena directamente del web.config
            string cadena = ConfigurationManager.ConnectionStrings["CadenaConexion"].ConnectionString;
            SqlConnection conexion = new SqlConnection(cadena);

            return conexion;
        }
    }
}
