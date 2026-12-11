<%@ Page Title="" Language="C#" MasterPageFile="~/PageMaster.Master" AutoEventWireup="true" CodeBehind="AlertasPersona.aspx.cs" Inherits="CapaPresentacion.AlertasPersona" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .info-kpi-box {
            border-radius: 0.75rem;
            border: 1px solid var(--bs-border-color);
            transition: border-color 0.2s ease;
        }
        .alerta-card {
            border-radius: 0.75rem;
            transition: transform 0.2s ease, box-shadow 0.2s ease;
        }
        .alerta-card:hover {
            transform: translateY(-2px);
        }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="body" runat="server">
    <div class="card shadow border-top border-4 border-primary rounded-4" id="cardContenedorAlertas">
        <div class="card-body p-4">

            <!-- FILA 1: Título Institucional (Izquierda) + Buscador Select2 (Derecha) -->
            <div class="row g-3 align-items-center pb-3 border-bottom">
                <div class="col-12 col-lg-6">
                    <div class="d-flex align-items-center gap-3">
                        <img src="assets/img/dg-ag.png" alt="Logo DG&AG" width="48" height="48" class="rounded-3 flex-shrink-0" style="object-fit: contain;" />
                        <div>
                            <h5 class="fw-bold mb-0">
                                <i class="fas fa-shield-alt text-danger me-1"></i>Control y Reporte de Alertas
                            </h5>
                            <div class="text-body-secondary small">
                                Dirección de Género y Asuntos Generacionales Riberalta
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-12 col-lg-6">
                    <label for="cboPersona" class="form-label fw-semibold small mb-1">
                        <i class="fas fa-search text-primary me-1"></i>Buscar Persona (CI, Nombre o Apellido)
                    </label>
                    <select id="cboPersona" class="form-select"></select>
                </div>
            </div>

            <!-- FILA 2: Datos de la Persona y Gestión de Estado (Ancho completo) -->
            <div class="row g-3 mt-1">

                <!-- Bloque 1: Identidad -->
                <div class="col-12 col-md-4">
                    <div class="info-kpi-box bg-body-tertiary p-3 h-100 d-flex align-items-center gap-3">
                        <div class="rounded-circle bg-primary bg-opacity-10 text-primary d-flex align-items-center justify-content-center flex-shrink-0" style="width: 44px; height: 44px;">
                            <i class="fas fa-id-card fs-5"></i>
                        </div>
                        <div class="overflow-hidden">
                            <div class="text-body-secondary text-uppercase fw-semibold" style="font-size: 0.7rem;">
                                Persona Seleccionada
                            </div>
                            <h6 class="fw-bold mb-0 text-truncate" id="lblNombrePersona">Sin seleccionar</h6>
                            <div class="small text-body-secondary text-truncate">
                                CI: <strong class="text-body" id="lblCiPersona">—</strong>
                                <span class="mx-1">•</span>
                                Sexo: <strong class="text-body" id="lblSexoPersona">—</strong>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Bloque 2: Datos Complementarios -->
                <div class="col-12 col-md-4">
                    <div class="info-kpi-box bg-body-tertiary p-3 h-100 d-flex align-items-center gap-3">
                        <div class="rounded-circle bg-info bg-opacity-10 text-info d-flex align-items-center justify-content-center flex-shrink-0" style="width: 44px; height: 44px;">
                            <i class="fas fa-user-clock fs-5"></i>
                        </div>
                        <div>
                            <div class="text-body-secondary text-uppercase fw-semibold" style="font-size: 0.7rem;">
                                Datos Complementarios
                            </div>
                            <div class="small text-body-secondary mt-1">
                                Edad: <strong class="text-body ms-1" id="lblEdadPersona">—</strong>
                            </div>
                            <div class="small text-body-secondary">
                                <i class="fas fa-phone-alt fa-xs me-1"></i>Celular:
                                <strong class="text-body ms-1" id="lblCelularPersona">—</strong>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Bloque 3: Estado Actual y Acción -->
                <div class="col-12 col-md-4">
                    <div class="info-kpi-box bg-body-tertiary p-3 h-100 d-flex flex-column justify-content-center gap-2" id="boxEstadoPersona">
                        <div class="d-flex align-items-center justify-content-between">
                            <span class="text-body-secondary text-uppercase fw-semibold text-nowrap" style="font-size: 0.7rem;">
                                Estado Actual
                            </span>
                            <span class="badge rounded-pill text-bg-secondary" id="badgeEstadoPersona">
                                Sin selección
                            </span>
                        </div>
                        <button type="button" id="btnAbrirModalEstado" class="btn btn-outline-secondary btn-sm w-100 rounded-pill" disabled>
                            <i class="fas fa-ban me-1"></i>Gestionar Alerta
                        </button>
                    </div>
                </div>

            </div>

            <hr class="my-4" />

            <!-- FILA 3: Historial de Alertas (4 tarjetas por fila) -->
            <div class="d-flex align-items-center justify-content-between flex-wrap gap-2 mb-3">
                <h6 class="fw-bold mb-0">
                    <i class="fas fa-history text-primary me-2"></i>Historial de Restricciones y Habilitaciones
                </h6>
                <span class="badge rounded-pill text-bg-primary bg-opacity-75 d-none" id="lblTotalAlertas">0 registros</span>
            </div>

            <div id="contenedorHistorialAlertas" class="row g-3">
                <div class="col-12">
                    <div class="text-center py-5 text-body-secondary">
                        <i class="fas fa-user-shield fa-3x mb-3 opacity-50"></i>
                        <p class="mb-0 fw-semibold">Busque y seleccione una persona para ver su historial de alertas.</p>
                        <small>Las restricciones registradas aquí bloquearán la emisión de permisos en oficina, terminal y aeropuerto.</small>
                    </div>
                </div>
            </div>

        </div>
    </div>

    <!-- MODAL: Cambiar Estado (Restringir / Habilitar) -->
    <div class="modal fade" id="modalCambiarEstado" tabindex="-1" aria-labelledby="modalCambiarEstadoLabel" aria-hidden="true" data-bs-backdrop="static">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header" id="modalEstadoHeader">
                    <h5 class="modal-title fw-bold" id="modalCambiarEstadoLabel">
                        <i class="fas fa-exclamation-triangle me-2"></i>Cambiar Estado
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                </div>
                <div class="modal-body">

                    <!-- Tarjeta de Persona Afectada (Distribución horizontal equilibrada) -->
                    <div class="border rounded-3 p-3 bg-body-tertiary mb-3 d-flex align-items-center justify-content-between gap-3">
                        <div class="d-flex align-items-center gap-3 overflow-hidden">
                            <div class="rounded-circle bg-primary bg-opacity-10 text-primary d-flex align-items-center justify-content-center flex-shrink-0" style="width: 42px; height: 42px;">
                                <i class="fas fa-user fs-5"></i>
                            </div>
                            <div class="overflow-hidden">
                                <div class="text-body-secondary text-uppercase fw-semibold" style="font-size: 0.68rem;">
                                    Persona afectada
                                </div>
                                <div class="fw-bold text-truncate" id="modalNombrePersona">—</div>
                            </div>
                        </div>
                        <div class="text-end flex-shrink-0">
                            <span class="badge text-bg-secondary bg-opacity-25 text-body border px-2 py-1 fw-semibold">
                                <i class="fas fa-id-card me-1 text-primary"></i>C.I.: <span id="modalCiPersona">—</span>
                            </span>
                        </div>
                    </div>

                    <div class="alert py-2 px-3 small mb-3" id="modalAlertaInfo">
                        <!-- Texto dinámico según acción -->
                    </div>

                    <div class="mb-2">
                        <label for="txtDetalleAlerta" class="form-label fw-semibold small">
                            Motivo / Justificación <span class="text-danger">*</span>
                        </label>
                        <textarea id="txtDetalleAlerta" class="form-control" rows="4" maxlength="500"
                            placeholder="Describa el motivo de la restricción o el respaldo para levantarla..."></textarea>
                        <div class="d-flex justify-content-end mt-1">
                            <small class="text-body-secondary"><span id="lblContadorChars">0</span> / 500</small>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-outline-secondary rounded-pill px-3" data-bs-dismiss="modal">
                        Cancelar
                    </button>
                    <button type="button" id="btnConfirmarCambioEstado" class="btn btn-danger rounded-pill px-4">
                        <i class="fas fa-save me-1"></i>Confirmar
                    </button>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="footer" runat="server">
    <script src="js/AlertasPersona.js?v=<%= DateTime.Now.ToString("yyyyMMddHHmmss") %>" type="text/javascript"></script>
</asp:Content>
