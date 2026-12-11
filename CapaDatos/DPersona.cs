using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using CapaEntidad.DTOs;
using CapaEntidad.Entidades;
using CapaEntidad.Responses;

namespace CapaDatos
{
    public class DPersona
    {
        #region "PATRON SINGLETON"
        private static DPersona instancia = null;
        private DPersona() { }

        public static DPersona GetInstance()
        {
            if (instancia == null)
            {
                instancia = new DPersona();
            }
            return instancia;
        }
        #endregion

        public Respuesta<int> GuardarOrEditPersona(DtoGuardarPersona persona)
        {
            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_GuardarOrEditPersona", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@IdPersona", SqlDbType.Int).Value = persona.IdPersona;
                    cmd.Parameters.Add("@NroCi", SqlDbType.NVarChar, 20).Value = persona.NroCi;
                    cmd.Parameters.Add("@Nombres", SqlDbType.NVarChar, 100).Value = persona.Nombres;
                    cmd.Parameters.Add("@Apellidos", SqlDbType.NVarChar, 100).Value = persona.Apellidos;
                    cmd.Parameters.Add("@Sexo", SqlDbType.Char, 1).Value = persona.Sexo;
                    cmd.Parameters.Add("@FechaNacimiento", SqlDbType.Date).Value = (object)persona.FechaNacimiento ?? DBNull.Value;
                    cmd.Parameters.Add("@Celular", SqlDbType.NVarChar, 20).Value = (object)persona.Celular ?? DBNull.Value;
                    cmd.Parameters.Add("@Direccion", SqlDbType.NVarChar, 200).Value = (object)persona.Direccion ?? DBNull.Value;

                    SqlParameter resultado = new SqlParameter("@Resultado", SqlDbType.Int)
                    {
                        Direction = ParameterDirection.Output
                    };
                    cmd.Parameters.Add(resultado);

                    con.Open();
                    cmd.ExecuteNonQuery();

                    return CrearRespuestaOperacion(Convert.ToInt32(resultado.Value));
                }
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

        public Respuesta<List<DtoPersonaListadoPaginado>> ListarPersonasPaginado(int omitir, int tamanoPagina, string buscar)
        {
            var respuesta = new Respuesta<List<DtoPersonaListadoPaginado>>
            {
                Estado = false,
                Valor = "error",
                Mensaje = "No fue posible listar las personas.",
                Data = new List<DtoPersonaListadoPaginado>()
            };

            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_ListarPersonasPaginado", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@Omitir", SqlDbType.Int).Value = omitir;
                    cmd.Parameters.Add("@TamanoPagina", SqlDbType.Int).Value = tamanoPagina;
                    cmd.Parameters.Add("@Buscar", SqlDbType.NVarChar, 100).Value = string.IsNullOrWhiteSpace(buscar)
                        ? (object)DBNull.Value
                        : buscar.Trim();

                    con.Open();

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            respuesta.Data.Add(new DtoPersonaListadoPaginado
                            {
                                IdPersona = Convert.ToInt32(reader["IdPersona"]),
                                NroCi = reader["NroCi"].ToString(),
                                Nombres = reader["Nombres"].ToString(),
                                Apellidos = reader["Apellidos"].ToString(),
                                Sexo = reader["Sexo"].ToString(),
                                FechaNacimientoStr = reader["FechaNacimientoStr"].ToString(),
                                FechaNacimiento = reader["FechaNacimiento"] == DBNull.Value
                                    ? (DateTime?)null
                                    : Convert.ToDateTime(reader["FechaNacimiento"]),
                                Celular = reader["Celular"].ToString(),
                                Direccion = reader["Direccion"].ToString(),
                                TotalRegistros = Convert.ToInt32(reader["TotalRegistros"]),
                                TotalFiltrados = Convert.ToInt32(reader["TotalFiltrados"])
                            });
                        }
                    }
                }

                respuesta.Estado = true;
                respuesta.Valor = "success";
                respuesta.Mensaje = "Personas listadas correctamente.";
            }
            catch (Exception)
            {
                respuesta.Data = new List<DtoPersonaListadoPaginado>();
            }

            return respuesta;
        }

        public Respuesta<List<DtoPersonaFiltro>> FiltroPersonas(string busqueda)
        {
            var respuesta = new Respuesta<List<DtoPersonaFiltro>>
            {
                Estado = false,
                Valor = "error",
                Mensaje = "No fue posible filtrar personas.",
                Data = new List<DtoPersonaFiltro>()
            };

            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_FiltroPersonas", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@Busqueda", SqlDbType.NVarChar, 100).Value = string.IsNullOrWhiteSpace(busqueda)
                        ? string.Empty
                        : busqueda.Trim();

                    con.Open();

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            respuesta.Data.Add(new DtoPersonaFiltro
                            {
                                IdPersona = Convert.ToInt32(reader["IdPersona"]),
                                NroCi = reader["NroCi"].ToString(),
                                Nombres = reader["Nombres"].ToString(),
                                Apellidos = reader["Apellidos"].ToString(),
                                Sexo = reader["Sexo"].ToString(),
                                FechaNacimiento = reader["FechaNacimiento"] == DBNull.Value
                                    ? (DateTime?)null
                                    : Convert.ToDateTime(reader["FechaNacimiento"]),
                                Celular = reader["Celular"].ToString(),
                                Estado = Convert.ToBoolean(reader["Estado"]),
                                MotivoAlerta = reader["MotivoAlerta"].ToString()
                            });
                        }
                    }
                }

                respuesta.Estado = true;
                respuesta.Valor = "success";
                respuesta.Mensaje = "Personas filtradas correctamente.";
            }
            catch (Exception)
            {
                respuesta.Data = new List<DtoPersonaFiltro>();
            }

            return respuesta;
        }

        public Respuesta<EPersona> ObtenerPersonaPorCi(string nroCi)
        {
            var respuesta = new Respuesta<EPersona>
            {
                Estado = false,
                Valor = "warning",
                Mensaje = "No se encontró una persona con el CI proporcionado.",
                Data = null
            };

            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_ObtenerPersonaPorCi", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@NroCi", SqlDbType.NVarChar, 20).Value = nroCi;
                    con.Open();

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        if (!reader.Read())
                        {
                            return respuesta;
                        }

                        respuesta.Data = new EPersona
                        {
                            IdPersona = Convert.ToInt32(reader["IdPersona"]),
                            NroCi = reader["NroCi"].ToString(),
                            Nombres = reader["Nombres"].ToString(),
                            Apellidos = reader["Apellidos"].ToString(),
                            Sexo = reader["Sexo"].ToString(),
                            FechaNacimiento = reader["FechaNacimiento"] == DBNull.Value
                                ? (DateTime?)null
                                : Convert.ToDateTime(reader["FechaNacimiento"]),
                            Celular = reader["Celular"].ToString(),
                            Direccion = reader["Direccion"].ToString()
                        };
                    }
                }

                respuesta.Estado = true;
                respuesta.Valor = "success";
                respuesta.Mensaje = "Persona encontrada correctamente.";
            }
            catch (Exception)
            {
                respuesta.Valor = "error";
                respuesta.Mensaje = "Ocurrió un error interno al consultar la persona.";
            }

            return respuesta;
        }

        private Respuesta<int> CrearRespuestaOperacion(int resultado)
        {
            switch (resultado)
            {
                case 1:
                    return new Respuesta<int>
                    {
                        Estado = false,
                        Valor = "warning",
                        Mensaje = "Ya existe una persona con el mismo número de CI.",
                        Data = resultado
                    };
                case 2:
                    return new Respuesta<int>
                    {
                        Estado = true,
                        Valor = "success",
                        Mensaje = "Persona registrada correctamente.",
                        Data = resultado
                    };
                case 3:
                    return new Respuesta<int>
                    {
                        Estado = true,
                        Valor = "success",
                        Mensaje = "Persona actualizada correctamente.",
                        Data = resultado
                    };
                default:
                    return new Respuesta<int>
                    {
                        Estado = false,
                        Valor = "error",
                        Mensaje = "No fue posible guardar la persona.",
                        Data = resultado
                    };
            }
        }

        public Respuesta<bool> CambiarEstadoPersona(int idPersona, int idUsuario, bool estado, string detalle)
        {
            var respuesta = new Respuesta<bool>
            {
                Estado = false,
                Valor = "error",
                Mensaje = "No fue posible actualizar el estado de la persona.",
                Data = false
            };

            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_CambiarEstadoPersona", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@IdPersona", SqlDbType.Int).Value = idPersona;
                    cmd.Parameters.Add("@IdUsuario", SqlDbType.Int).Value = idUsuario;
                    cmd.Parameters.Add("@Estado", SqlDbType.Bit).Value = estado;
                    cmd.Parameters.Add("@Detalle", SqlDbType.NVarChar, 500).Value = detalle.Trim();

                    var paramResultado = new SqlParameter("@Resultado", SqlDbType.Bit)
                    {
                        Direction = ParameterDirection.Output
                    };
                    var paramMensaje = new SqlParameter("@Mensaje", SqlDbType.NVarChar, 250)
                    {
                        Direction = ParameterDirection.Output
                    };

                    cmd.Parameters.Add(paramResultado);
                    cmd.Parameters.Add(paramMensaje);

                    con.Open();
                    cmd.ExecuteNonQuery();

                    bool resultado = paramResultado.Value != DBNull.Value && Convert.ToBoolean(paramResultado.Value);
                    string mensaje = paramMensaje.Value != DBNull.Value ? paramMensaje.Value.ToString() : string.Empty;

                    respuesta.Estado = resultado;
                    respuesta.Data = resultado;
                    respuesta.Valor = resultado ? "success" : "warning";
                    respuesta.Mensaje = !string.IsNullOrWhiteSpace(mensaje)
                        ? mensaje
                        : (resultado ? "Estado actualizado correctamente." : "No se pudo completar la operación.");
                }
            }
            catch (Exception ex)
            {
                respuesta.Estado = false;
                respuesta.Data = false;
                respuesta.Valor = "error";
                respuesta.Mensaje = "Error en base de datos: " + ex.Message;
            }

            return respuesta;
        }

        public Respuesta<List<DtoAlertaPersona>> ListarAlertasPorPersona(int idPersona)
        {
            var respuesta = new Respuesta<List<DtoAlertaPersona>>
            {
                Estado = false,
                Valor = "error",
                Mensaje = "No fue posible obtener el historial de alertas.",
                Data = new List<DtoAlertaPersona>()
            };

            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_ListarAlertasPorPersona", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@IdPersona", SqlDbType.Int).Value = idPersona;

                    con.Open();

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            respuesta.Data.Add(new DtoAlertaPersona
                            {
                                IdAlerta = Convert.ToInt32(reader["IdAlerta"]),
                                IdPersona = Convert.ToInt32(reader["IdPersona"]),
                                IdUsuario = Convert.ToInt32(reader["IdUsuario"]),
                                Usuario = reader["Usuario"].ToString(),
                                EstadoAplicado = Convert.ToBoolean(reader["EstadoAplicado"]),
                                Detalle = reader["Detalle"].ToString(),
                                FechaHora = Convert.ToDateTime(reader["FechaHora"])
                            });
                        }
                    }
                }

                respuesta.Estado = true;
                respuesta.Valor = "success";
                respuesta.Mensaje = "Historial de alertas obtenido correctamente.";
            }
            catch (Exception ex)
            {
                respuesta.Data = new List<DtoAlertaPersona>();
                respuesta.Mensaje = "Error en base de datos: " + ex.Message;
            }

            return respuesta;
        }

    }
}
