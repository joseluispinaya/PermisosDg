using System.Web;

namespace CapaPresentacion
{
    public class Utilidades
    {
        #region "PATRON SINGLETON"
        private static Utilidades _instancia = null;

        private Utilidades()
        {

        }

        public static Utilidades GetInstance()
        {
            if (_instancia == null)
            {
                _instancia = new Utilidades();
            }
            return _instancia;
        }
        #endregion

        public string ObtenerIpCliente()
        {
            var context = HttpContext.Current;
            if (context == null || context.Request == null) return null;

            // 1. Si el servidor está detrás de un proxy / Cloudflare / balanceador
            string ip = context.Request.ServerVariables["HTTP_X_FORWARDED_FOR"];

            if (!string.IsNullOrWhiteSpace(ip))
            {
                // Puede venir una lista separada por comas; la primera es la IP real del cliente
                ip = ip.Split(',')[0].Trim();
            }
            else
            {
                // 2. Conexión directa
                ip = context.Request.ServerVariables["REMOTE_ADDR"] ?? context.Request.UserHostAddress;
            }

            // Normalizar localhost IPv6 en pruebas locales
            if (ip == "::1") ip = "127.0.0.1";

            // Respetar el límite NVARCHAR(45) de la tabla Control_Acceso
            if (!string.IsNullOrEmpty(ip) && ip.Length > 45)
            {
                ip = ip.Substring(0, 45);
            }

            return ip;
        }

        public string Hash(string password)
        {
            // Validamos que no nos envíen contraseñas vacías
            if (string.IsNullOrEmpty(password))
                return string.Empty;

            // Encripta la contraseña. BCrypt genera y aplica el "Salt" automáticamente
            return BCrypt.Net.BCrypt.HashPassword(password);
        }

        public bool Verify(string password, string hash)
        {
            // Validamos que ninguno de los dos sea nulo o vacío
            if (string.IsNullOrEmpty(password) || string.IsNullOrEmpty(hash))
                return false;

            // Verifica si la contraseña en texto plano coincide con el hash de la BD
            return BCrypt.Net.BCrypt.Verify(password, hash);
        }
    }
}