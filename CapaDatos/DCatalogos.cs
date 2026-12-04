using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using CapaEntidad.Entidades;
using CapaEntidad.Responses;

namespace CapaDatos
{
    public class DCatalogos
    {
        #region "PATRON SINGLETON"
        private static DCatalogos instancia = null;
        private DCatalogos() { }

        public static DCatalogos GetInstance()
        {
            if (instancia == null)
            {
                instancia = new DCatalogos();
            }
            return instancia;
        }
        #endregion

        public Respuesta<List<ETipoPermiso>> ListaTiposPermiso()
        {
            var respuesta = new Respuesta<List<ETipoPermiso>>
            {
                Estado = false,
                Valor = "error",
                Mensaje = "No fue posible cargar los tipos de permiso.",
                Data = new List<ETipoPermiso>()
            };

            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_ListaTiposPermiso", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    con.Open();

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            respuesta.Data.Add(new ETipoPermiso
                            {
                                IdTipoPermiso = Convert.ToInt32(reader["IdTipoPermiso"]),
                                Nombre = reader["Nombre"].ToString(),
                                Descripcion = reader["Descripcion"] == DBNull.Value ? string.Empty : reader["Descripcion"].ToString()
                            });
                        }
                    }
                }

                respuesta.Estado = true;
                respuesta.Valor = "success";
                respuesta.Mensaje = "Tipos de permiso cargados correctamente.";
            }
            catch (Exception)
            {
                respuesta.Data = new List<ETipoPermiso>();
            }

            return respuesta;
        }

        public Respuesta<List<ERequisitoTipoPermiso>> ListaRequisitosPorTipoPermiso(int idTipoPermiso)
        {
            var respuesta = new Respuesta<List<ERequisitoTipoPermiso>>
            {
                Estado = false,
                Valor = "error",
                Mensaje = "No fue posible cargar los requisitos del tipo de permiso.",
                Data = new List<ERequisitoTipoPermiso>()
            };

            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_ListaRequisitosPorTipoPermiso", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@IdTipoPermiso", SqlDbType.Int).Value = idTipoPermiso;
                    con.Open();

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            respuesta.Data.Add(new ERequisitoTipoPermiso
                            {
                                IdRequisito = Convert.ToInt32(reader["IdRequisito"]),
                                Nombre = reader["Nombre"].ToString(),
                                RequiereOriginal = Convert.ToBoolean(reader["RequiereOriginal"]),
                                CantidadFotocopias = Convert.ToInt32(reader["CantidadFotocopias"]),
                                EsObligatorio = Convert.ToBoolean(reader["EsObligatorio"])
                            });
                        }
                    }
                }

                respuesta.Estado = true;
                respuesta.Valor = "success";
                respuesta.Mensaje = "Requisitos cargados correctamente.";
            }
            catch (Exception)
            {
                respuesta.Data = new List<ERequisitoTipoPermiso>();
            }

            return respuesta;
        }

        public Respuesta<List<ETipoExcepcion>> ListaTiposExcepcion()
        {
            var respuesta = new Respuesta<List<ETipoExcepcion>>
            {
                Estado = false,
                Valor = "error",
                Mensaje = "No fue posible cargar los tipos de excepción.",
                Data = new List<ETipoExcepcion>()
            };

            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_ListaTiposExcepcion", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    con.Open();

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            respuesta.Data.Add(new ETipoExcepcion
                            {
                                IdTipoExcepcion = Convert.ToInt32(reader["IdTipoExcepcion"]),
                                Nombre = reader["Nombre"].ToString()
                            });
                        }
                    }
                }

                respuesta.Estado = true;
                respuesta.Valor = "success";
                respuesta.Mensaje = "Tipos de excepción cargados correctamente.";
            }
            catch (Exception)
            {
                respuesta.Data = new List<ETipoExcepcion>();
            }

            return respuesta;
        }

        public Respuesta<List<EEstadoPermiso>> ListaEstadosPermiso()
        {
            var respuesta = new Respuesta<List<EEstadoPermiso>>
            {
                Estado = false,
                Valor = "error",
                Mensaje = "No fue posible cargar los estados del permiso.",
                Data = new List<EEstadoPermiso>()
            };

            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_ListaEstadosPermiso", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    con.Open();

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            respuesta.Data.Add(new EEstadoPermiso
                            {
                                IdEstadoPermiso = Convert.ToInt32(reader["IdEstadoPermiso"]),
                                Nombre = reader["Nombre"].ToString(),
                                Descripcion = reader["Descripcion"] == DBNull.Value ? string.Empty : reader["Descripcion"].ToString()
                            });
                        }
                    }
                }

                respuesta.Estado = true;
                respuesta.Valor = "success";
                respuesta.Mensaje = "Estados del permiso cargados correctamente.";
            }
            catch (Exception)
            {
                respuesta.Data = new List<EEstadoPermiso>();
            }

            return respuesta;
        }

        public Respuesta<List<ERolParticipante>> ListaRolesParticipante()
        {
            var respuesta = new Respuesta<List<ERolParticipante>>
            {
                Estado = false,
                Valor = "error",
                Mensaje = "No fue posible cargar los roles de participante.",
                Data = new List<ERolParticipante>()
            };

            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_ListaRolesParticipante", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    con.Open();

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            respuesta.Data.Add(new ERolParticipante
                            {
                                IdRolParticipante = Convert.ToInt32(reader["IdRolParticipante"]),
                                Nombre = reader["Nombre"].ToString()
                            });
                        }
                    }
                }

                respuesta.Estado = true;
                respuesta.Valor = "success";
                respuesta.Mensaje = "Roles de participante cargados correctamente.";
            }
            catch (Exception)
            {
                respuesta.Data = new List<ERolParticipante>();
            }

            return respuesta;
        }
    }
}
