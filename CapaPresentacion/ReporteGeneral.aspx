<%@ Page Title="" Language="C#" MasterPageFile="~/PageMaster.Master" AutoEventWireup="true" CodeBehind="ReporteGeneral.aspx.cs" Inherits="CapaPresentacion.ReporteGeneral" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="assets/plugins/flatpickr/flatpickr.min.css" rel="stylesheet" />
    <style>
        .card-profile-banner {
            height: 68px;
            background: linear-gradient(135deg, #0B0521 0%, #4338ca 100%);
        }

        .card-profile-avatar {
            width: 82px;
            height: 82px;
            background-color: #ffffff;
            object-fit: contain;
            padding: 6px;
        }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="body" runat="server">
    <div class="row g-4">
        <!-- CABECERA Y FILTROS DE BÚSQUEDA -->
        <div class="col-12">
            <div class="card shadow border-top border-4 border-primary rounded-4">
                <div class="card-body">
                    <div class="row g-3 align-items-end">
                        <!-- Título / Información -->
                        <div class="col-12 col-lg-6">
                            <div class="d-flex align-items-center gap-2 mb-1">
                                <i class="fas fa-chart-pie text-primary fa-lg"></i>
                                <h6 class="text-uppercase text-body-secondary fw-bold small mb-0">Reporte General por Funcionarios</h6>
                            </div>
                            <p class="text-body-secondary small mb-0">
                                Consulte el total de permisos válidos emitidos por cada funcionario en el período seleccionado (excluye anulados).
                            </p>
                        </div>

                        <!-- Rango de Fechas -->
                        <div class="col-12 col-sm-8 col-lg-4">
                            <label for="txtFechaInicio" class="form-label fw-semibold small mb-1">Rango de Fechas</label>
                            <div class="input-group input-group-sm">
                                <span class="input-group-text"><i class="fas fa-calendar-day text-body-secondary"></i></span>
                                <input type="text" class="form-control" id="txtFechaInicio" placeholder="dd/mm/aaaa" autocomplete="off" readonly />
                                <span class="input-group-text">a</span>
                                <input type="text" class="form-control" id="txtFechaFin" placeholder="dd/mm/aaaa" autocomplete="off" readonly />
                            </div>
                        </div>

                        <!-- Botón Buscar -->
                        <div class="col-12 col-sm-4 col-lg-2">
                            <button id="btnBuscar" type="button" class="btn btn-primary btn-sm w-100 rounded-pill d-inline-flex align-items-center justify-content-center gap-2">
                                <i class="fas fa-search"></i>
                                <span>Consultar</span>
                            </button>
                        </div>
                    </div>

                    <!-- Barra de Resumen Global del Período -->
                    <div class="border-top mt-3 pt-3 d-flex flex-wrap align-items-center justify-content-between gap-2 small">
                        <div class="text-body-secondary">
                            <i class="far fa-calendar-check text-primary me-1"></i>
                            Período consultado: <strong id="lblPeriodoConsultado">Hoy</strong>
                        </div>
                        <div class="d-flex flex-wrap gap-2">
                            <span class="badge text-bg-primary rounded-pill px-3 py-2">
                                <i class="fas fa-users me-1"></i>Funcionarios: <span id="lblTotalFuncionarios">0</span>
                            </span>
                            <span class="badge text-bg-success rounded-pill px-3 py-2">
                                <i class="fas fa-file-alt me-1"></i>Total Permisos Emitidos: <span id="lblTotalPermisosGlobal">0</span>
                            </span>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- CONTENEDOR DE TARJETAS DINÁMICAS POR FUNCIONARIO -->
        <div class="col-12" id="cargando">
            <div class="row g-4" id="contenedorFuncionarios">
                <!-- Estado inicial vacío -->
                <div class="col-12">
                    <div class="card shadow-sm border-0 rounded-4">
                        <div class="card-body text-center py-5 text-body-secondary">
                            <i class="fas fa-search fa-2x mb-2 opacity-50"></i>
                            <p class="mb-0 small">Seleccione un rango de fechas y presione <strong>Consultar</strong> para ver el resumen por funcionario.</p>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- MODAL: DETALLE DE PERMISOS POR TIPO (REUTILIZA usp_ReportePermisosPorFuncionario) -->
    <div class="modal fade" id="modalDetalleFuncionario" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content rounded-4 overflow-hidden">
                <div class="modal-header py-3">
                    <div>
                        <h6 class="modal-title fw-bold mb-0" id="lblModalFuncionario">-</h6>
                        <small class="text-body-secondary" id="lblModalRolPeriodo">-</small>
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                </div>

                <div class="modal-body" id="cargandoDetalle">
                    <!-- Total del funcionario -->
                    <div class="bg-body-tertiary border rounded-3 p-3 text-center mb-3">
                        <div class="fw-bold fs-2 text-primary lh-1" id="lblModalTotal">0</div>
                        <div class="small text-body-secondary mt-1">Total de Permisos Emitidos en el Período</div>
                    </div>

                    <!-- Tabla desglose por tipo -->
                    <div class="table-responsive">
                        <table class="table table-sm table-bordered table-hover align-middle mb-0 small" id="tbDetalleTipos">
                            <thead>
                                <tr>
                                    <th>Tipo / Modalidad de Permiso</th>
                                    <th class="text-center" style="width: 90px;">Cantidad</th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr>
                                    <td colspan="2" class="text-center py-3 text-body-secondary">Sin datos.</td>
                                </tr>
                            </tbody>
                        </table>
                    </div>
                </div>

                <div class="modal-footer py-2">
                    <button type="button" class="btn btn-outline-secondary btn-sm rounded-pill px-4" data-bs-dismiss="modal">Cerrar</button>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="footer" runat="server">
    <script src="assets/plugins/flatpickr/flatpickr.min.js"></script>
    <script src="assets/plugins/flatpickr/es.js"></script>
    <script src="js/ReporteGeneral.js?v=<%= DateTime.Now.ToString("yyyyMMddHHmmss") %>" type="text/javascript"></script>
</asp:Content>
