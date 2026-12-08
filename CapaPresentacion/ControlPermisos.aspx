<%@ Page Title="" Language="C#" MasterPageFile="~/PageMaster.Master" AutoEventWireup="true" CodeBehind="ControlPermisos.aspx.cs" Inherits="CapaPresentacion.ControlPermisos" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="assets/plugins/datatables.net-bs5/css/dataTables.bootstrap5.min.css" rel="stylesheet" />
    <link href="assets/plugins/datatables.net-responsive-bs5/css/responsive.bootstrap5.min.css" rel="stylesheet" />
    <link href="assets/plugins/flatpickr/flatpickr.min.css" rel="stylesheet" />
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="body" runat="server">
    <div class="row g-4">
        <div class="col-12">
            <!-- FILTROS DE BÚSQUEDA -->
            <div class="card shadow border-top border-4 border-primary rounded-4 mb-4">
                <div class="card-body">
                    <div class="row g-3 align-items-end">
                        <div class="col-md-3">
                            <label for="cboBuscarPor" class="form-label fw-semibold small">Buscar por</label>
                            <select class="form-select form-select-sm" id="cboBuscarPor">
                                <option value="fecha">Fechas</option>
                                <option value="filtro">Palabra Clave</option>
                            </select>
                        </div>

                        <div class="col-md-4 busqueda-fecha">
                            <label for="txtFechaInicio" class="form-label fw-semibold small">Rango de Fechas</label>
                            <div class="input-group input-group-sm">
                                <span class="input-group-text"><i class="fas fa-calendar-day text-body-secondary"></i></span>
                                <input type="text" class="form-control" id="txtFechaInicio" autocomplete="off" readonly />
                                <span class="input-group-text">a</span>
                                <input type="text" class="form-control" id="txtFechaFin" autocomplete="off" readonly />
                            </div>
                        </div>

                        <div class="col-md-4 busqueda-filtro" style="display: none;">
                            <label for="txtFiltro" class="form-label fw-semibold small">Buscar por palabra clave</label>
                            <input type="text" class="form-control form-control-sm" id="txtFiltro" placeholder="Ej. Código, Nro CI o Nombre" autocomplete="off" />
                        </div>

                        <div class="col-md-3">
                            <label for="cboEstadoPermiso" class="form-label fw-semibold small">Estado Permiso</label>
                            <select class="form-select form-select-sm" id="cboEstadoPermiso">
                            </select>
                        </div>

                        <div class="col-md-2">
                            <button id="btnBuscar" type="button"
                                class="btn btn-primary btn-sm w-100 rounded-pill d-inline-flex align-items-center justify-content-center gap-2">
                                <i class="fas fa-search"></i>
                                <span>Buscar</span>
                            </button>
                        </div>
                    </div>
                </div>
            </div>

            <!-- TABLA DE RESULTADOS -->
            <div class="card shadow border-top border-4 border-success rounded-4">
                <div class="card-body" id="cargando">
                    <div class="d-flex align-items-center justify-content-between mb-3">
                        <div>
                            <h6 class="text-uppercase text-body-secondary fw-bold small mb-0">Control y Auditoría de Permisos de Viaje</h6>
                            <small class="text-body-secondary">Gestión de anulaciones, historial de auditoría y visualización de documentos.</small>
                        </div>
                        <i class="fas fa-shield-alt text-success fa-lg"></i>
                    </div>

                    <div class="table-responsive">
                        <table class="table table-striped table-hover align-middle mb-0" id="tbData" style="width: 100%; font-size: 13px;">
                            <thead>
                                <tr>
                                    <th>Código / Tipo</th>
                                    <th>Menor / Estado</th>
                                    <th>Funcionario / Fecha</th>
                                    <th class="text-center" style="width: 120px;">Acciones</th>
                                </tr>
                            </thead>
                            <tbody>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- MODAL: HISTORIAL DE AUDITORÍA DEL PERMISO -->
    <div class="modal fade" id="modalAuditar" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header py-3">
                    <h6 class="modal-title fw-bold mb-0">
                        <i class="fas fa-history text-primary me-2"></i>Historial de Auditoría — <span id="lblModalCodigo" class="text-primary">---</span>
                    </h6>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                </div>
                <div class="modal-body" id="cargandoAuditoria">
                    <div class="table-responsive">
                        <table class="table table-sm table-bordered table-hover align-middle mb-0" id="tbAuditoria" style="font-size: 12px;">
                            <thead>
                                <tr>
                                    <th style="width: 155px;">Fecha / Acción</th>
                                    <th style="width: 210px;">Usuario</th>
                                    <th>Detalle / Motivo</th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr>
                                    <td colspan="3" class="text-center py-3 text-body-secondary">Sin registros de auditoría.</td>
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
    <script src="assets/plugins/datatables.net/js/jquery.dataTables.min.js"></script>
    <script src="assets/plugins/datatables.net-bs5/js/dataTables.bootstrap5.min.js"></script>
    <script src="assets/plugins/datatables.net-responsive/js/dataTables.responsive.min.js"></script>
    <script src="assets/plugins/datatables.net-responsive-bs5/js/responsive.bootstrap5.min.js"></script>
    <script src="assets/plugins/flatpickr/flatpickr.min.js"></script>
    <script src="assets/plugins/flatpickr/es.js"></script>
    <script src="js/ControlPermisos.js?v=<%= DateTime.Now.ToString("yyyyMMddHHmmss") %>" type="text/javascript"></script>
</asp:Content>
