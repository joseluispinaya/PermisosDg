using CapaEntidad.DTOs;
using CapaEntidad.Entidades;
using CapaEntidad.Responses;
using CapaNegocio;
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Web.Services;
using System.Web.UI;

namespace CapaPresentacion
{
    public partial class Personas : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {

        }

        [WebMethod(EnableSession = true)]
        public static Respuesta<int> GuardarOrEditPersona(DtoGuardarPersona objeto)
        {
            var usuario = SesionHelper.UsuarioLogueado;

            if (usuario == null)
            {
                return new Respuesta<int>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Su sesión ha expirado. Recargue la página.",
                    Data = 0
                };
            }

            if (objeto == null)
            {
                return new Respuesta<int>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Debe enviar la información de la persona.",
                    Data = 0
                };
            }

            if (string.IsNullOrWhiteSpace(objeto.NroCi) ||
                string.IsNullOrWhiteSpace(objeto.Nombres) ||
                string.IsNullOrWhiteSpace(objeto.Apellidos) ||
                string.IsNullOrWhiteSpace(objeto.Sexo))
            {
                return new Respuesta<int>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Complete todos los campos obligatorios de la persona.",
                    Data = 0
                };
            }

            // 1. Validar y convertir Fecha de forma segura
            if (!DateTime.TryParseExact(objeto.FechaNacimientoStr, "dd/MM/yyyy", CultureInfo.InvariantCulture, DateTimeStyles.None, out DateTime fechaNacimiento))
            {
                return new Respuesta<int> { Estado = false, Valor = "warning", Mensaje = "El formato de la fecha no es válido. Debe ser dd/MM/yyyy." };
            }

            try
            {
                objeto.NroCi = objeto.NroCi.Trim();
                objeto.Nombres = objeto.Nombres.Trim();
                objeto.Apellidos = objeto.Apellidos.Trim();
                objeto.Sexo = objeto.Sexo.Trim().ToUpper();
                objeto.Celular = string.IsNullOrWhiteSpace(objeto.Celular) ? null : objeto.Celular.Trim();
                objeto.Direccion = string.IsNullOrWhiteSpace(objeto.Direccion) ? null : objeto.Direccion.Trim();
                objeto.FechaNacimiento = fechaNacimiento;

                if (objeto.Sexo != "F" && objeto.Sexo != "M")
                {
                    return new Respuesta<int>
                    {
                        Estado = false,
                        Valor = "warning",
                        Mensaje = "El sexo debe ser 'F' o 'M'.",
                        Data = 0
                    };
                }

                return NPersona.GetInstance().GuardarOrEditPersona(objeto);
            }
            catch (Exception)
            {
                return new Respuesta<int>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Ocurrió un error interno al guardar la persona.",
                    Data = 0
                };
            }
        }

        [WebMethod]
        public static Respuesta<List<DtoPersonaListadoPaginado>> ListarPersonasPaginado(int omitir, int tamanoPagina, string buscar)
        {
            if (omitir < 0)
            {
                omitir = 0;
            }

            if (tamanoPagina <= 0)
            {
                tamanoPagina = 10;
            }

            return NPersona.GetInstance().ListarPersonasPaginado(omitir, tamanoPagina, buscar);
        }

        [WebMethod]
        public static Respuesta<List<DtoPersonaFiltro>> FiltroPersonas(string busqueda)
        {
            busqueda = busqueda ?? string.Empty;
            return NPersona.GetInstance().FiltroPersonas(busqueda);
        }

        [WebMethod]
        public static Respuesta<EPersona> ObtenerPersonaPorCi(string nroCi)
        {
            if (string.IsNullOrWhiteSpace(nroCi))
            {
                return new Respuesta<EPersona>
                {
                    Estado = false,
                    Valor = "warning",
                    Mensaje = "Debe ingresar un número de CI.",
                    Data = null
                };
            }

            return NPersona.GetInstance().ObtenerPersonaPorCi(nroCi.Trim());
        }
    }
}