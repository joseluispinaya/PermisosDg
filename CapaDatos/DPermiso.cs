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

        public Respuesta<bool> AnularPermiso(int idPermiso, int idUsuario, string motivo)
        {
            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_AnularPermiso", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.Add("@IdPermiso", SqlDbType.Int).Value = idPermiso;
                    cmd.Parameters.Add("@IdUsuario", SqlDbType.Int).Value = idUsuario;
                    cmd.Parameters.Add("@Motivo", SqlDbType.NVarChar, 500).Value = string.IsNullOrWhiteSpace(motivo)
                        ? string.Empty
                        : motivo.Trim();

                    SqlParameter pResultado = new SqlParameter("@Resultado", SqlDbType.Int)
                    {
                        Direction = ParameterDirection.Output
                    };
                    cmd.Parameters.Add(pResultado);

                    con.Open();
                    cmd.ExecuteNonQuery();

                    int resultado = Convert.ToInt32(pResultado.Value);

                    switch (resultado)
                    {
                        case 1:
                            return new Respuesta<bool>
                            {
                                Estado = true,
                                Valor = "success",
                                Mensaje = "Permiso anulado correctamente.",
                                Data = true
                            };
                        case 2:
                            return new Respuesta<bool>
                            {
                                Estado = false,
                                Valor = "warning",
                                Mensaje = "El motivo de anulación es obligatorio.",
                                Data = false
                            };
                        case 3:
                            return new Respuesta<bool>
                            {
                                Estado = false,
                                Valor = "warning",
                                Mensaje = "El permiso no existe o ya se encuentra anulado.",
                                Data = false
                            };
                        default:
                            return new Respuesta<bool>
                            {
                                Estado = false,
                                Valor = "error",
                                Mensaje = "No fue posible anular el permiso en la base de datos.",
                                Data = false
                            };
                    }
                }
            }
            catch (Exception ex)
            {
                return new Respuesta<bool>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Error al anular el permiso: " + ex.Message,
                    Data = false
                };
            }
        }

        public Respuesta<List<DtoAuditoriaPermiso>> ListarAuditoriaPorPermiso(int idPermiso)
        {
            var lista = new List<DtoAuditoriaPermiso>();

            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_ListarAuditoriaPorPermiso", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@IdPermiso", SqlDbType.Int).Value = idPermiso;

                    con.Open();

                    using (SqlDataReader dr = cmd.ExecuteReader())
                    {
                        while (dr.Read())
                        {
                            lista.Add(new DtoAuditoriaPermiso
                            {
                                IdAuditoria = Convert.ToInt32(dr["IdAuditoria"]),
                                Usuario = dr["Usuario"].ToString(),
                                NombreRol = dr["NombreRol"].ToString(),
                                Accion = dr["Accion"].ToString(),
                                Detalle = dr["Detalle"].ToString(),
                                FechaHoraLocal = dr["FechaHoraLocal"].ToString()
                            });
                        }
                    }
                }

                return new Respuesta<List<DtoAuditoriaPermiso>>
                {
                    Estado = true,
                    Valor = "success",
                    Mensaje = "Auditoría obtenida correctamente.",
                    Data = lista
                };
            }
            catch (Exception ex)
            {
                return new Respuesta<List<DtoAuditoriaPermiso>>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Error al obtener la auditoría: " + ex.Message,
                    Data = new List<DtoAuditoriaPermiso>()
                };
            }
        }


        public Respuesta<List<DtoReportePorFuncionario>> ReportePermisosPorFuncionario(int idUsuario, DateTime fechaInicio, DateTime fechaFin)
        {
            var lista = new List<DtoReportePorFuncionario>();

            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_ReportePermisosPorFuncionario", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@IdUsuario", SqlDbType.Int).Value = idUsuario;
                    cmd.Parameters.Add("@FechaInicio", SqlDbType.Date).Value = fechaInicio.Date;
                    cmd.Parameters.Add("@FechaFin", SqlDbType.Date).Value = fechaFin.Date;

                    con.Open();

                    using (SqlDataReader dr = cmd.ExecuteReader())
                    {
                        while (dr.Read())
                        {
                            lista.Add(new DtoReportePorFuncionario
                            {
                                IdTipoPermiso = Convert.ToInt32(dr["IdTipoPermiso"]),
                                TipoPermiso = dr["TipoPermiso"].ToString(),
                                TotalPorTipo = Convert.ToInt32(dr["TotalPorTipo"]),
                                TotalEmitidos = Convert.ToInt32(dr["TotalEmitidos"])
                            });
                        }
                    }
                }

                return new Respuesta<List<DtoReportePorFuncionario>>
                {
                    Estado = true,
                    Valor = "success",
                    Mensaje = "Reporte generado correctamente.",
                    Data = lista
                };
            }
            catch (Exception ex)
            {
                return new Respuesta<List<DtoReportePorFuncionario>>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Error al generar el reporte por funcionario: " + ex.Message,
                    Data = new List<DtoReportePorFuncionario>()
                };
            }
        }

        public Respuesta<List<DtoReporteGeneralFuncionario>> ReporteGeneralFuncionarios(DateTime fechaInicio, DateTime fechaFin)
        {
            var lista = new List<DtoReporteGeneralFuncionario>();

            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_ReporteGeneralFuncionarios", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@FechaInicio", SqlDbType.Date).Value = fechaInicio.Date;
                    cmd.Parameters.Add("@FechaFin", SqlDbType.Date).Value = fechaFin.Date;

                    con.Open();

                    using (SqlDataReader dr = cmd.ExecuteReader())
                    {
                        while (dr.Read())
                        {
                            lista.Add(new DtoReporteGeneralFuncionario
                            {
                                IdUsuario = Convert.ToInt32(dr["IdUsuario"]),
                                Funcionario = dr["Funcionario"].ToString(),
                                NombreRol = dr["NombreRol"].ToString(),
                                TotalEmitidos = Convert.ToInt32(dr["TotalEmitidos"])
                            });
                        }
                    }
                }

                return new Respuesta<List<DtoReporteGeneralFuncionario>>
                {
                    Estado = true,
                    Valor = "success",
                    Mensaje = "Reporte general generado correctamente.",
                    Data = lista
                };
            }
            catch (Exception ex)
            {
                return new Respuesta<List<DtoReporteGeneralFuncionario>>
                {
                    Estado = false,
                    Valor = "error",
                    Mensaje = "Error al generar el reporte general: " + ex.Message,
                    Data = new List<DtoReporteGeneralFuncionario>()
                };
            }
        }

        public void RegistrarImpresionPermiso(int idPermiso, int idUsuario, string detalle = "Impresión / descarga de documento PDF")
        {
            try
            {
                using (SqlConnection con = ConexionBD.GetInstance().ConexionDB())
                using (SqlCommand cmd = new SqlCommand("usp_RegistrarImpresionPermiso", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@IdPermiso", SqlDbType.Int).Value = idPermiso;
                    cmd.Parameters.Add("@IdUsuario", SqlDbType.Int).Value = idUsuario;
                    cmd.Parameters.Add("@Detalle", SqlDbType.NVarChar, 200).Value = detalle;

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

    }
}
