using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using CapaEntidad.DTOs;
using CapaEntidad.Responses;

namespace CapaDatos
{
    public class DUsuario
    {
        #region "PATRON SINGLETON"
        private static DUsuario instancia = null;
        private DUsuario() { }

        public static DUsuario GetInstance()
        {
            if (instancia == null)
            {
                instancia = new DUsuario();
            }
            return instancia;
        }
        #endregion

        public Respuesta<List<DtoRol>> ListaRoles()
        {
            var respuesta = new Respuesta<List<DtoRol>>
            {
                Estado = false,
                Valor = "error",
                Mensaje = "No fue posible cargar los roles.",
                Data = new List<DtoRol>()
            };

            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_ListaRoles", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    con.Open();

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            respuesta.Data.Add(new DtoRol
                            {
                                IdRol = Convert.ToInt32(reader["IdRol"]),
                                NombreRol = reader["NombreRol"].ToString()
                            });
                        }
                    }
                }

                respuesta.Estado = true;
                respuesta.Valor = "success";
                respuesta.Mensaje = "Roles cargados correctamente.";
            }
            catch (Exception)
            {
                respuesta.Data = new List<DtoRol>();
            }

            return respuesta;
        }

        public Respuesta<DtoUsuarioLogin> LoginUsuario(string correo)
        {
            var respuesta = new Respuesta<DtoUsuarioLogin>
            {
                Estado = false,
                Valor = "warning",
                Mensaje = "El correo o la contraseña no son válidos.",
                Data = null
            };

            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_LoginUsuario", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@Correo", SqlDbType.NVarChar, 100).Value = correo;
                    con.Open();

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        if (!reader.Read())
                        {
                            return respuesta;
                        }

                        respuesta.Data = new DtoUsuarioLogin
                        {
                            IdUsuario = Convert.ToInt32(reader["IdUsuario"]),
                            IdRol = Convert.ToInt32(reader["IdRol"]),
                            NombreRol = reader["NombreRol"].ToString(),
                            Nombres = reader["Nombres"].ToString(),
                            Apellidos = reader["Apellidos"].ToString(),
                            NroCi = reader["NroCi"].ToString(),
                            Correo = reader["Correo"].ToString(),
                            PasswordHash = reader["PasswordHash"].ToString(),
                            Activo = Convert.ToBoolean(reader["Activo"])
                        };
                    }
                }

                respuesta.Estado = true;
                respuesta.Valor = "success";
                respuesta.Mensaje = "Usuario encontrado correctamente.";
            }
            catch (Exception)
            {
                respuesta.Valor = "error";
                respuesta.Mensaje = "Ocurrió un error interno al consultar el usuario.";
            }

            return respuesta;
        }

        public Respuesta<List<DtoUsuarioListado>> ListaUsuarios()
        {
            var respuesta = new Respuesta<List<DtoUsuarioListado>>
            {
                Estado = false,
                Valor = "error",
                Mensaje = "No fue posible cargar los usuarios.",
                Data = new List<DtoUsuarioListado>()
            };

            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_ListaUsuarios", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    con.Open();

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            respuesta.Data.Add(new DtoUsuarioListado
                            {
                                IdUsuario = Convert.ToInt32(reader["IdUsuario"]),
                                IdRol = Convert.ToInt32(reader["IdRol"]),
                                NombreRol = reader["NombreRol"].ToString(),
                                Nombres = reader["Nombres"].ToString(),
                                Apellidos = reader["Apellidos"].ToString(),
                                NroCi = reader["NroCi"].ToString(),
                                Correo = reader["Correo"].ToString(),
                                Activo = Convert.ToBoolean(reader["Activo"]),
                                FechaCreacionLocal = reader["FechaCreacionLocal"].ToString()
                            });
                        }
                    }
                }

                respuesta.Estado = true;
                respuesta.Valor = "success";
                respuesta.Mensaje = "Usuarios cargados correctamente.";
            }
            catch (Exception)
            {
                respuesta.Data = new List<DtoUsuarioListado>();
            }

            return respuesta;
        }

        public Respuesta<int> GuardarOrEditUsuario(DtoGuardarUsuario usuario)
        {
            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_GuardarOrEditUsuarios", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@IdUsuario", SqlDbType.Int).Value = usuario.IdUsuario;
                    cmd.Parameters.Add("@IdRol", SqlDbType.Int).Value = usuario.IdRol;
                    cmd.Parameters.Add("@Nombres", SqlDbType.NVarChar, 50).Value = usuario.Nombres;
                    cmd.Parameters.Add("@Apellidos", SqlDbType.NVarChar, 50).Value = usuario.Apellidos;
                    cmd.Parameters.Add("@NroCi", SqlDbType.NVarChar, 20).Value = usuario.NroCi;
                    cmd.Parameters.Add("@Correo", SqlDbType.NVarChar, 100).Value = usuario.Correo;
                    cmd.Parameters.Add("@PasswordHash", SqlDbType.NVarChar, 255).Value = (object)usuario.PasswordHash ?? DBNull.Value;
                    cmd.Parameters.Add("@Activo", SqlDbType.Bit).Value = usuario.Activo;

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
                    Mensaje = "Ocurrió un error interno al guardar el usuario.",
                    Data = 0
                };
            }
        }

        public Respuesta<int> CambiarPasswordUsuario(DtoCambiarPasswordUsuario usuario)
        {
            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_CambiarPasswordUsuario", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@IdUsuario", SqlDbType.Int).Value = usuario.IdUsuario;
                    cmd.Parameters.Add("@PasswordHash", SqlDbType.NVarChar, 255).Value = usuario.PasswordHash;

                    SqlParameter resultado = new SqlParameter("@Resultado", SqlDbType.Int)
                    {
                        Direction = ParameterDirection.Output
                    };
                    cmd.Parameters.Add(resultado);

                    con.Open();
                    cmd.ExecuteNonQuery();

                    int codigo = Convert.ToInt32(resultado.Value);
                    return new Respuesta<int>
                    {
                        Estado = codigo == 1,
                        Valor = codigo == 1 ? "success" : "error",
                        Mensaje = codigo == 1
                            ? "Contraseña actualizada correctamente."
                            : "No fue posible actualizar la contraseña.",
                        Data = codigo
                    };
                }
            }
            catch (Exception)
            {
                return new Respuesta<int>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Ocurrió un error interno al actualizar la contraseña.",
                    Data = 0
                };
            }
        }

        public Respuesta<List<DtoControlAcceso>> ListarControlAcceso(DateTime? fechaInicio, DateTime? fechaFin, int idUsuario = 0)
        {
            var lista = new List<DtoControlAcceso>();

            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_ListarControlAcceso", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@IdUsuario", SqlDbType.Int).Value = idUsuario;
                    cmd.Parameters.Add("@FechaInicio", SqlDbType.Date).Value = fechaInicio.HasValue ? (object)fechaInicio.Value : DBNull.Value;
                    cmd.Parameters.Add("@FechaFin", SqlDbType.Date).Value = fechaFin.HasValue ? (object)fechaFin.Value : DBNull.Value;


                    con.Open();

                    using (SqlDataReader dr = cmd.ExecuteReader())
                    {
                        while (dr.Read())
                        {
                            lista.Add(new DtoControlAcceso
                            {
                                IdAcceso = Convert.ToInt32(dr["IdAcceso"]),
                                IdUsuario = Convert.ToInt32(dr["IdUsuario"]),
                                Usuario = dr["Usuario"].ToString(),
                                NombreRol = dr["NombreRol"].ToString(),
                                FechaHoraLocal = dr["FechaHoraLocal"].ToString(),
                                DireccionIP = dr["DireccionIP"].ToString(),
                                Exitoso = Convert.ToBoolean(dr["Exitoso"])
                            });
                        }
                    }
                }

                return new Respuesta<List<DtoControlAcceso>>
                {
                    Estado = true,
                    Valor = "success",
                    Mensaje = "Resultado exitoso",
                    Data = lista
                };
            }
            catch (Exception ex)
            {
                return new Respuesta<List<DtoControlAcceso>>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Error " + ex.Message,
                    Data = new List<DtoControlAcceso>()
                };
            }
        }

        public void RegistrarAcceso(int idUsuario, string direccionIP = null, bool exitoso = true)
        {
            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_RegistrarAcceso", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@IdUsuario", SqlDbType.Int).Value = idUsuario;
                    cmd.Parameters.Add("@DireccionIP", SqlDbType.NVarChar, 45).Value = string.IsNullOrWhiteSpace(direccionIP)
                        ? (object)DBNull.Value
                        : direccionIP.Trim();
                    cmd.Parameters.Add("@Exitoso", SqlDbType.Bit).Value = exitoso;

                    con.Open();
                    cmd.ExecuteNonQuery();
                }
            }
            catch (Exception)
            {
                // Se captura el error pero no se lanza (throw) para que, 
                // si la BD de auditoría falla, no le impida al usuario entrar al sistema.
            }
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
                        Mensaje = "Ya existe un usuario con el mismo correo o número de CI.",
                        Data = resultado
                    };
                case 2:
                    return new Respuesta<int>
                    {
                        Estado = true,
                        Valor = "success",
                        Mensaje = "Usuario registrado correctamente.",
                        Data = resultado
                    };
                case 3:
                    return new Respuesta<int>
                    {
                        Estado = true,
                        Valor = "success",
                        Mensaje = "Usuario actualizado correctamente.",
                        Data = resultado
                    };
                default:
                    return new Respuesta<int>
                    {
                        Estado = false,
                        Valor = "error",
                        Mensaje = "No fue posible guardar el usuario.",
                        Data = resultado
                    };
            }
        }
    }
}
