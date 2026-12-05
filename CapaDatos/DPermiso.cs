using System;
using System.Data;
using System.Data.SqlClient;
using CapaEntidad.DTOs;
using CapaEntidad.Responses;

namespace CapaDatos
{
    public class DPermiso
    {
        #region "PATRON SINGLETON"
        private static DPermiso instancia = null;
        private DPermiso() { }

        public static DPermiso GetInstance()
        {
            if (instancia == null)
            {
                instancia = new DPermiso();
            }
            return instancia;
        }
        #endregion

        public Respuesta<DtoPermisoRegistrado> RegistrarPermiso(
            DtoPermisoRegistro objeto,
            int idUsuarioEmisor,
            DateTime fechaViaje,
            DataTable dtParticipantes,
            DataTable dtDocumentos,
            DataTable dtExcepciones)
        {
            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_RegistrarPermiso", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.Add("@IdTipoPermiso", SqlDbType.Int).Value = objeto.IdTipoPermiso;
                    cmd.Parameters.Add("@IdUsuarioEmisor", SqlDbType.Int).Value = idUsuarioEmisor;
                    cmd.Parameters.Add("@Origen", SqlDbType.NVarChar, 100).Value = string.IsNullOrWhiteSpace(objeto.Origen) ? "Riberalta" : objeto.Origen.Trim();
                    cmd.Parameters.Add("@Destino", SqlDbType.NVarChar, 150).Value = objeto.Destino.Trim();
                    cmd.Parameters.Add("@FechaViaje", SqlDbType.Date).Value = fechaViaje;
                    cmd.Parameters.Add("@MotivoViaje", SqlDbType.NVarChar, 250).Value = objeto.MotivoViaje.Trim();
                    cmd.Parameters.Add("@InstitucionSolicitante", SqlDbType.NVarChar, 150).Value = string.IsNullOrWhiteSpace(objeto.InstitucionSolicitante) ? (object)DBNull.Value : objeto.InstitucionSolicitante.Trim();
                    cmd.Parameters.Add("@Observaciones", SqlDbType.NVarChar, 500).Value = string.IsNullOrWhiteSpace(objeto.Observaciones) ? (object)DBNull.Value : objeto.Observaciones.Trim();

                    SqlParameter pParticipantes = cmd.Parameters.Add("@Participantes", SqlDbType.Structured);
                    pParticipantes.TypeName = "dbo.typ_PermisoParticipante";
                    pParticipantes.Value = dtParticipantes;

                    SqlParameter pDocumentos = cmd.Parameters.Add("@Documentos", SqlDbType.Structured);
                    pDocumentos.TypeName = "dbo.typ_PermisoDocumento";
                    pDocumentos.Value = dtDocumentos;

                    SqlParameter pExcepciones = cmd.Parameters.Add("@Excepciones", SqlDbType.Structured);
                    pExcepciones.TypeName = "dbo.typ_PermisoExcepcion";
                    pExcepciones.Value = dtExcepciones;

                    SqlParameter pIdPermisoGenerado = new SqlParameter("@IdPermisoGenerado", SqlDbType.Int)
                    {
                        Direction = ParameterDirection.Output
                    };
                    cmd.Parameters.Add(pIdPermisoGenerado);

                    SqlParameter pCodigoGenerado = new SqlParameter("@CodigoGenerado", SqlDbType.NVarChar, 30)
                    {
                        Direction = ParameterDirection.Output
                    };
                    cmd.Parameters.Add(pCodigoGenerado);

                    SqlParameter pResultado = new SqlParameter("@Resultado", SqlDbType.Int)
                    {
                        Direction = ParameterDirection.Output
                    };
                    cmd.Parameters.Add(pResultado);

                    con.Open();
                    cmd.ExecuteNonQuery();

                    int codigoResultado = Convert.ToInt32(pResultado.Value);
                    return CrearRespuestaRegistro(codigoResultado, pIdPermisoGenerado.Value, pCodigoGenerado.Value);
                }
            }
            catch (Exception ex)
            {
                return new Respuesta<DtoPermisoRegistrado>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Error al registrar el permiso: " + ex.Message,
                    Data = null
                };
            }
        }

        private Respuesta<DtoPermisoRegistrado> CrearRespuestaRegistro(int resultado, object idPermisoObj, object codigoObj)
        {
            var data = new DtoPermisoRegistrado
            {
                IdPermisoGenerado = idPermisoObj == DBNull.Value ? 0 : Convert.ToInt32(idPermisoObj),
                CodigoGenerado = codigoObj == DBNull.Value ? string.Empty : codigoObj.ToString()
            };

            switch (resultado)
            {
                case 1:
                    return new Respuesta<DtoPermisoRegistrado>
                    {
                        Estado = true,
                        Valor = "success",
                        Mensaje = $"Permiso registrado correctamente con el código {data.CodigoGenerado}.",
                        Data = data
                    };
                case 2:
                    return new Respuesta<DtoPermisoRegistrado>
                    {
                        Estado = false,
                        Valor = "warning",
                        Mensaje = "Faltan requisitos obligatorios para el tipo de permiso seleccionado.",
                        Data = data
                    };
                case 3:
                    return new Respuesta<DtoPermisoRegistrado>
                    {
                        Estado = false,
                        Valor = "warning",
                        Mensaje = "La excepción por abandono requiere exactamente 2 garantes con firma presencial.",
                        Data = data
                    };
                case 4:
                    return new Respuesta<DtoPermisoRegistrado>
                    {
                        Estado = false,
                        Valor = "warning",
                        Mensaje = "Debe registrar al menos un menor (NNA) en el permiso.",
                        Data = data
                    };
                default:
                    return new Respuesta<DtoPermisoRegistrado>
                    {
                        Estado = false,
                        Valor = "error",
                        Mensaje = "No fue posible registrar el permiso en la base de datos.",
                        Data = data
                    };
            }
        }
    }
}
