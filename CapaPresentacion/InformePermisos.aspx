<%@ Page Title="" Language="C#" MasterPageFile="~/PageMaster.Master" AutoEventWireup="true" CodeBehind="InformePermisos.aspx.cs" Inherits="CapaPresentacion.InformePermisos" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="assets/plugins/flatpickr/flatpickr.min.css" rel="stylesheet" />
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="body" runat="server">
    <!-- Imágenes ocultas para convertir a Base64 en jsPDF -->
    <img id="imgLogoDgag" src="assets/img/dg-ag.png" alt="Logo DG&AG" class="d-none" />
    <img id="imgLogoGamr" src="assets/img/gamr.png" alt="Logo GAMR" class="d-none" />

    <div class="row g-4">
        <!-- COLUMNA IZQUIERDA: FILTROS + RESUMEN DE CONSULTA -->
        <div class="col-12 col-lg-4">
            <!-- Tarjeta 1: Rango de Fechas -->
            <div class="card shadow border-top border-4 border-primary rounded-4 mb-3">
                <div class="card-body">
                    <div class="d-flex align-items-center justify-content-between mb-3">
                        <h6 class="text-uppercase text-body-secondary fw-bold small mb-0">Período del Informe</h6>
                        <i class="fas fa-calendar-alt text-primary fa-lg"></i>
                    </div>

                    <div class="row g-2 mb-3">
                        <div class="col-6">
                            <label for="txtFechaInicio" class="form-label fw-semibold small">Desde</label>
                            <div class="input-group input-group-sm">
                                <span class="input-group-text"><i class="fas fa-calendar-day text-body-secondary"></i></span>
                                <input type="text" class="form-control" id="txtFechaInicio" placeholder="dd/mm/aaaa" autocomplete="off" readonly />
                            </div>
                        </div>
                        <div class="col-6">
                            <label for="txtFechaFin" class="form-label fw-semibold small">Hasta</label>
                            <div class="input-group input-group-sm">
                                <span class="input-group-text"><i class="fas fa-calendar-day text-body-secondary"></i></span>
                                <input type="text" class="form-control" id="txtFechaFin" placeholder="dd/mm/aaaa" autocomplete="off" readonly />
                            </div>
                        </div>
                    </div>

                    <div class="d-grid">
                        <button id="btnConsultar" type="button" class="btn btn-primary btn-sm rounded-pill">
                            <i class="fas fa-search me-1"></i>Consultar Permisos
                        </button>
                    </div>
                </div>
            </div>

            <!-- Tarjeta 2: Resumen de Consulta -->
            <div class="card shadow border-top border-4 border-info rounded-4">
                <div class="card-body" id="cargandoResumen">
                    <div class="d-flex align-items-center justify-content-between mb-3">
                        <h6 class="text-uppercase text-body-secondary fw-bold small mb-0">Resumen de Consulta</h6>
                        <i class="fas fa-chart-bar text-info fa-lg"></i>
                    </div>

                    <!-- Total General -->
                    <div class="border rounded-3 p-2 text-center mb-3">
                        <div class="fw-bold fs-3 text-primary lh-1" id="lblTotalEmitidos">0</div>
                        <div class="text-body-secondary small mt-1">Total Permisos Emitidos</div>
                    </div>

                    <!-- Desglose por Tipo de Permiso -->
                    <div class="table-responsive">
                        <table class="table table-sm table-borderless align-middle mb-0 small" id="tbResumenTipos">
                            <tbody class="border-top">
                                <tr>
                                    <td colspan="2" class="text-center text-body-secondary py-2">Seleccione un rango de fechas y presione <strong>Consultar</strong>.
                                    </td>
                                </tr>
                            </tbody>
                        </table>
                    </div>

                    <div class="alert alert-info py-2 px-3 mt-3 mb-0 small d-flex align-items-start gap-2">
                        <i class="fas fa-info-circle mt-1"></i>
                        <span>El conteo excluye automáticamente los permisos en estado <strong>Anulado</strong>.</span>
                    </div>
                </div>
            </div>
        </div>

        <!-- COLUMNA DERECHA: DATOS FORMALES DEL INFORME Y BOTÓN PDF -->
        <div class="col-12 col-lg-8">
            <div class="card shadow border-top border-4 border-success rounded-4 h-100">
                <div class="card-body d-flex flex-column">
                    <div class="d-flex align-items-center justify-content-between mb-3">
                        <div>
                            <h6 class="text-uppercase text-body-secondary fw-bold small mb-0">Datos del Informe Oficial</h6>
                            <small class="text-body-secondary">Complete el encabezado del documento para exportar el informe en formato PDF.</small>
                        </div>
                        <i class="fas fa-file-pdf text-danger fa-lg"></i>
                    </div>

                    <!-- Aviso instructivo -->
                    <div class="alert alert-warning py-2 px-3 mb-3 small d-flex align-items-start gap-2">
                        <i class="fas fa-exclamation-circle mt-1"></i>
                        <div>
                            <strong>Paso previo:</strong> Primero consulte el período en el panel izquierdo y luego complete los <strong>3 campos obligatorios</strong> de abajo para habilitar la generación del PDF.
                        </div>
                    </div>

                    <!-- Remitente (Solo lectura, cargado desde sessionStorage) -->
                    <div class="border rounded-3 p-3 mb-3 small">
                        <div class="text-uppercase text-body-secondary fw-bold mb-1" style="font-size: 0.72rem;">
                            <i class="fas fa-user-tie me-1 text-primary"></i>De (Funcionario Emisor)
                        </div>
                        <div class="fw-semibold" id="lblRemitenteNombre">-</div>
                        <div class="text-body-secondary" id="lblRemitenteRol">-</div>
                    </div>

                    <!-- 3 Inputs obligatorios -->
                    <div class="mb-3">
                        <label for="txtTituloInforme" class="form-label fw-semibold small">
                            Título / Referencia del Informe <span class="text-danger">*</span>
                        </label>
                        <div class="input-group input-group-sm">
                            <span class="input-group-text"><i class="fas fa-heading text-body-secondary"></i></span>
                            <input type="text" class="form-control" id="txtTituloInforme" maxlength="150"
                                placeholder="Ej: INFORME DE PERMISOS DE VIAJE EMITIDOS PARA NNA" autocomplete="off" />
                        </div>
                    </div>

                    <div class="row g-3 mb-4">
                        <div class="col-12 col-md-6">
                            <label for="txtDirigidoA" class="form-label fw-semibold small">
                                A (Dirigido a) <span class="text-danger">*</span>
                            </label>
                            <div class="input-group input-group-sm">
                                <span class="input-group-text"><i class="fas fa-user-check text-body-secondary"></i></span>
                                <input type="text" class="form-control" id="txtDirigidoA" maxlength="120"
                                    placeholder="Ej: Lic. María Elena Gómez" autocomplete="off" />
                            </div>
                        </div>

                        <div class="col-12 col-md-6">
                            <label for="txtCargoDirigido" class="form-label fw-semibold small">
                                Cargo del Destinatario <span class="text-danger">*</span>
                            </label>
                            <div class="input-group input-group-sm">
                                <span class="input-group-text"><i class="fas fa-briefcase text-body-secondary"></i></span>
                                <input type="text" class="form-control" id="txtCargoDirigido" maxlength="120"
                                    placeholder="Ej: Responsable de Unidad - DNA Riberalta" autocomplete="off" />
                            </div>
                        </div>
                    </div>

                    <!-- Botón de acción al fondo de la tarjeta -->
                    <div class="mt-auto border-top pt-3 d-flex justify-content-end gap-2">
                        <button type="button" id="btnLimpiar" class="btn btn-outline-secondary btn-sm rounded-pill px-3">
                            <i class="fas fa-eraser me-1"></i>Limpiar
                        </button>
                        <button type="button" id="btnGenerarPdf" class="btn btn-danger btn-sm rounded-pill px-4" disabled>
                            <i class="fas fa-file-pdf me-1"></i>Generar Informe PDF
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="footer" runat="server">
    <script src="assets/plugins/flatpickr/flatpickr.min.js"></script>
    <script src="assets/plugins/flatpickr/es.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf-autotable/3.5.31/jspdf.plugin.autotable.min.js"></script>
    <script src="js/InformePermisos.js?v=<%= DateTime.Now.ToString("yyyyMMddHHmmss") %>" type="text/javascript"></script>
</asp:Content>
