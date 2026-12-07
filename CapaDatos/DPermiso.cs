using CapaEntidad.DTOs;
using CapaEntidad.Responses;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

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

        public Respuesta<DtoPermisoCompleto> ObtenerPermisoCompleto(int idPermiso = 0, string codigo = null)
        {
            var dto = new DtoPermisoCompleto();

            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_ObtenerPermisoCompleto", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@IdPermiso", SqlDbType.Int).Value = idPermiso;
                    cmd.Parameters.Add("@Codigo", SqlDbType.NVarChar, 30).Value = string.IsNullOrWhiteSpace(codigo)
                        ? (object)DBNull.Value
                        : codigo.Trim();

                    con.Open();

                    using (SqlDataReader dr = cmd.ExecuteReader())
                    {
                        // RESULTADO 1: Cabecera del Permiso
                        if (dr.Read())
                        {
                            dto.Cabecera = new DtoPermisoCabecera
                            {
                                IdPermiso = Convert.ToInt32(dr["IdPermiso"]),
                                CodigoCorrelativo = dr["CodigoCorrelativo"].ToString(),
                                IdTipoPermiso = Convert.ToInt32(dr["IdTipoPermiso"]),
                                TipoPermiso = dr["TipoPermiso"].ToString(),
                                IdUsuarioEmisor = Convert.ToInt32(dr["IdUsuarioEmisor"]),
                                UsuarioEmisor = dr["UsuarioEmisor"].ToString(),
                                CiUsuarioEmisor = dr["CiUsuarioEmisor"].ToString(),
                                FechaEmisionLocal = dr["FechaEmisionLocal"].ToString(),
                                FechaVencimientoLocal = dr["FechaVencimientoLocal"].ToString(),
                                Origen = dr["Origen"].ToString(),
                                Destino = dr["Destino"].ToString(),
                                FechaViajeStr = dr["FechaViajeStr"].ToString(),
                                MotivoViaje = dr["MotivoViaje"].ToString(),
                                InstitucionSolicitante = dr["InstitucionSolicitante"].ToString(),
                                IdEstadoEfectivo = Convert.ToInt32(dr["IdEstadoEfectivo"]),
                                EstadoPermiso = dr["EstadoPermiso"].ToString(),
                                Observaciones = dr["Observaciones"].ToString()
                            };
                        }

                        // Si no existe el permiso, retornamos de inmediato
                        if (dto.Cabecera == null)
                        {
                            return new Respuesta<DtoPermisoCompleto>
                            {
                                Estado = false,
                                Valor = "warning",
                                Mensaje = "No se encontró el permiso solicitado.",
                                Data = null
                            };
                        }

                        // RESULTADO 2: Participantes
                        if (dr.NextResult())
                        {
                            while (dr.Read())
                            {
                                dto.Participantes.Add(new DtoPermisoParticipanteDetalle
                                {
                                    IdParticipante = Convert.ToInt32(dr["IdParticipante"]),
                                    IdPersona = Convert.ToInt32(dr["IdPersona"]),
                                    NroCi = dr["NroCi"].ToString(),
                                    Nombres = dr["Nombres"].ToString(),
                                    Apellidos = dr["Apellidos"].ToString(),
                                    Sexo = dr["Sexo"].ToString(),
                                    FechaNacimiento = dr["FechaNacimiento"] == DBNull.Value
                                        ? (DateTime?)null
                                        : Convert.ToDateTime(dr["FechaNacimiento"]),
                                    Celular = dr["Celular"].ToString(),
                                    Direccion = dr["Direccion"].ToString(),
                                    IdRolParticipante = Convert.ToInt32(dr["IdRolParticipante"]),
                                    RolEnPermiso = dr["RolEnPermiso"].ToString(),
                                    IdMenorAsociado = Convert.ToInt32(dr["IdMenorAsociado"]),
                                    FirmoPresencialmente = Convert.ToBoolean(dr["FirmoPresencialmente"])
                                });
                            }
                        }

                        // RESULTADO 3: Documentos / Requisitos Verificados
                        if (dr.NextResult())
                        {
                            while (dr.Read())
                            {
                                dto.Documentos.Add(new DtoPermisoDocumentoDetalle
                                {
                                    IdPermisoDocumento = Convert.ToInt32(dr["IdPermisoDocumento"]),
                                    IdRequisito = Convert.ToInt32(dr["IdRequisito"]),
                                    NombreRequisito = dr["NombreRequisito"].ToString(),
                                    IdPersona = Convert.ToInt32(dr["IdPersona"]),
                                    OriginalVerificado = Convert.ToBoolean(dr["OriginalVerificado"]),
                                    FotocopiasEntregadas = Convert.ToBoolean(dr["FotocopiasEntregadas"])
                                });
                            }
                        }

                        // RESULTADO 4: Excepciones Registradas
                        if (dr.NextResult())
                        {
                            while (dr.Read())
                            {
                                dto.Excepciones.Add(new DtoPermisoExcepcionDetalle
                                {
                                    IdPermisoExcepcion = Convert.ToInt32(dr["IdPermisoExcepcion"]),
                                    IdTipoExcepcion = Convert.ToInt32(dr["IdTipoExcepcion"]),
                                    TipoExcepcion = dr["TipoExcepcion"].ToString(),
                                    DetalleRespaldo = dr["DetalleRespaldo"].ToString()
                                });
                            }
                        }
                    }
                }

                return new Respuesta<DtoPermisoCompleto>
                {
                    Estado = true,
                    Valor = "success",
                    Mensaje = "Permiso obtenido correctamente.",
                    Data = dto
                };
            }
            catch (Exception ex)
            {
                return new Respuesta<DtoPermisoCompleto>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Error al obtener el permiso: " + ex.Message,
                    Data = null
                };
            }
        }

        public Respuesta<List<DtoPermisoBusqueda>> BuscarPermisos(
            string tipoBusqueda,
            DateTime? fechaInicio,
            DateTime? fechaFin,
            string filtro,
            int idEstadoPermiso)
        {
            var lista = new List<DtoPermisoBusqueda>();

            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_BuscarPermisos", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@TipoBusqueda", SqlDbType.NVarChar, 10).Value = tipoBusqueda;
                    cmd.Parameters.Add("@FechaInicio", SqlDbType.Date).Value = fechaInicio.HasValue ? (object)fechaInicio.Value : DBNull.Value;
                    cmd.Parameters.Add("@FechaFin", SqlDbType.Date).Value = fechaFin.HasValue ? (object)fechaFin.Value : DBNull.Value;
                    cmd.Parameters.Add("@Filtro", SqlDbType.NVarChar, 100).Value = string.IsNullOrWhiteSpace(filtro) ? (object)DBNull.Value : filtro.Trim();
                    cmd.Parameters.Add("@IdEstadoPermiso", SqlDbType.Int).Value = idEstadoPermiso;

                    con.Open();

                    using (SqlDataReader dr = cmd.ExecuteReader())
                    {
                        while (dr.Read())
                        {
                            lista.Add(new DtoPermisoBusqueda
                            {
                                IdPermiso = Convert.ToInt32(dr["IdPermiso"]),
                                CodigoCorrelativo = dr["CodigoCorrelativo"].ToString(),
                                TipoPermiso = dr["TipoPermiso"].ToString(),
                                NombreMenor = dr["NombreMenor"].ToString(),
                                IdEstadoEfectivo = Convert.ToInt32(dr["IdEstadoEfectivo"]),
                                EstadoPermiso = dr["EstadoPermiso"].ToString(),
                                UsuarioEmisor = dr["UsuarioEmisor"].ToString(),
                                FechaEmisionLocal = dr["FechaEmisionLocal"].ToString()
                            });
                        }
                    }
                }

                return new Respuesta<List<DtoPermisoBusqueda>>
                {
                    Estado = true,
                    Valor = "success",
                    Mensaje = "Búsqueda realizada correctamente.",
                    Data = lista
                };
            }
            catch (Exception ex)
            {
                return new Respuesta<List<DtoPermisoBusqueda>>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Error al buscar permisos: " + ex.Message,
                    Data = new List<DtoPermisoBusqueda>()
                };
            }
        }
    }
}
