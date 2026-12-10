<%@ Page Title="" Language="C#" MasterPageFile="~/PageMaster.Master" AutoEventWireup="true" CodeBehind="Permisos.aspx.cs" Inherits="CapaPresentacion.Permisos" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="assets/plugins/datatables.net-bs5/css/dataTables.bootstrap5.min.css" rel="stylesheet" />
    <link href="assets/plugins/datatables.net-responsive-bs5/css/responsive.bootstrap5.min.css" rel="stylesheet" />
    <link href="assets/plugins/flatpickr/flatpickr.min.css" rel="stylesheet" />
    <%--<link href="assets/plugins/select2/select2.min.css" rel="stylesheet" />--%>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="body" runat="server">
    <div class="row mb-3">
        <div class="col-12">
            <div class="card shadow border-top border-4 border-primary rounded-4 mb-4">
                <div class="card-body">
                    <div class="d-flex align-items-center justify-content-between mb-3">
                        <h6 class="text-uppercase text-body-secondary fw-bold small mb-0">Registro de Permisos de Viaje
                        </h6>
                        <span class="badge bg-success">DG - AG | Validez 90 Días</span>
                    </div>

                    <!-- Navegación del Wizard -->
                    <div class="nav-wizards-container">
                        <nav class="nav nav-wizards-1 mb-3" id="wizardNav">
                            <div class="nav-item col">
                                <a class="nav-link active" href="#" data-step="1">
                                    <div class="nav-no">1</div>
                                    <div class="nav-text">Datos del Viaje</div>
                                </a>
                            </div>
                            <div class="nav-item col">
                                <a class="nav-link disabled" href="#" data-step="2">
                                    <div class="nav-no">2</div>
                                    <div class="nav-text">Participantes</div>
                                </a>
                            </div>
                            <div class="nav-item col">
                                <a class="nav-link disabled" href="#" data-step="3">
                                    <div class="nav-no">3</div>
                                    <div class="nav-text">Excepciones</div>
                                </a>
                            </div>
                            <div class="nav-item col">
                                <a class="nav-link disabled" href="#" data-step="4">
                                    <div class="nav-no">4</div>
                                    <div class="nav-text">Requisitos</div>
                                </a>
                            </div>
                            <div class="nav-item col">
                                <a class="nav-link disabled" href="#" data-step="5">
                                    <div class="nav-no">5</div>
                                    <div class="nav-text">Confirmación</div>
                                </a>
                            </div>
                        </nav>
                    </div>

                    <!-- Contenedor de los formularios por paso -->
                    <div class="card shadow rounded-4">
                        <div id="wizardForm">
                            <div class="card-body p-4">

                                <!-- PASO 1: DATOS DEL VIAJE Y TIPO DE PERMISO -->
                                <div class="wizard-step" data-step="1">
                                    <div class="row g-3 align-items-end mb-3">
                                        <div class="col-md-5">
                                            <h6 class="text-uppercase fw-bold small text-primary">
                                                <i class="fas fa-route me-1"></i>Paso 1: Tipo de Permiso y Datos del Viaje
                                            </h6>
                                        </div>
                                        <div class="col-md-5">
                                            <div class="input-group input-group-sm">
                                                <span class="input-group-text"><i class="fas fa-route me-1 text-muted"></i>Tipo de Permiso</span>
                                                <select id="cboTipoPermiso" class="form-select">
                                                </select>
                                            </div>
                                        </div>
                                        <div class="col-md-2 text-center">
                                            <span class="badge text-bg-success p-2 d-inline-flex align-items-center gap-1">
                                                <i class="fas fa-location-dot"></i>
                                                <span>ORIGEN | RIBERALTA</span>
                                            </span>
                                        </div>
                                    </div>
                                    <div class="row g-3">
                                        <div class="col-md-5">
                                            <label for="txtMotivoViaje" class="form-label fw-semibold">Motivo del Viaje <span class="text-danger">*</span></label>
                                            <input type="text" id="txtMotivoViaje" class="form-control" placeholder="Ej: Vacaciones familiares, torneo deportivo..." />
                                        </div>
                                        <div class="col-md-4">
                                            <label for="txtDestino" class="form-label fw-semibold">Destino <span class="text-danger">*</span></label>
                                            <input type="text" id="txtDestino" class="form-control" placeholder="Ej: Trinidad - Beni" />
                                        </div>
                                        <div class="col-md-3">
                                            <label for="txtFechaViaje" class="form-label fw-semibold">Fecha de Viaje <span class="text-danger">*</span></label>
                                            <div class="input-group">
                                                <span class="input-group-text"><i class="fas fa-calendar-day text-muted"></i></span>
                                                <input type="text" id="txtFechaViaje" class="form-control" autocomplete="off" readonly />
                                            </div>
                                        </div>

                                        
                                        <div class="col-md-12">
                                            <label for="txtObservaciones" class="form-label fw-semibold">Observaciones (Opcional)</label>
                                            <input type="text" id="txtObservaciones" class="form-control" placeholder="Anotaciones adicionales del técnico..." />
                                        </div>
                                        <!-- Solo visible en Caso 4 (Delegación) -->
                                        <div class="col-md-12 d-none" id="divInstitucion">
                                            <label for="txtInstitucion" class="form-label fw-semibold">Institución Solicitante (Delegación) <span class="text-danger">*</span></label>
                                            <input type="text" id="txtInstitucion" class="form-control" placeholder="Ej: Unidad Educativa / Asociación Deportiva..." />
                                        </div>

                                    </div>
                                </div>

                                <!-- PASO 2: PARTICIPANTES -->
                                <div class="wizard-step d-none" data-step="2">
                                    <div class="d-flex align-items-center justify-content-between mb-3">
                                        <h6 class="text-uppercase fw-bold small mb-0 text-primary">
                                            <i class="fas fa-users me-1"></i>Paso 2: Agregar Participantes (Menores, Progenitores, Acompañantes, Garantes)
                                        </h6>
                                        <button type="button" id="btnAddPersona" class="btn btn-primary btn-sm rounded-pill px-4 d-inline-flex align-items-center gap-2 shadow-sm">
                                            <i class="fas fa-user-plus"></i>
                                            <span>Registrar</span>
                                        </button>
                                    </div>
                                    <div class="row g-3 align-items-end">
                                        <div class="col-md-5">
                                            <label for="cboPersona" class="form-label fw-semibold">Buscar Persona (CI o Nombre)</label>
                                            <select id="cboPersona" class="form-control form-select">
                                                <option value="">Buscar...</option>
                                            </select>
                                        </div>
                                        <div class="col-md-3">
                                            <label for="cboRolParticipante" class="form-label fw-semibold">Rol en el Permiso</label>
                                            <select id="cboRolParticipante" class="form-select">
                                            </select>
                                        </div>
                                        <div class="col-md-2">
                                            <div class="form-check form-switch pb-2">
                                                <input class="form-check-input" type="checkbox" id="chkFirmo" checked />
                                                <label class="form-check-label fw-semibold" for="chkFirmo">Firmó</label>
                                            </div>
                                        </div>
                                        <div class="col-md-2 d-grid">
                                            <button type="button" class="btn btn-primary" id="btnAgregarParticipante">
                                                <i class="fas fa-plus me-1"></i>Agregar
                                            </button>
                                        </div>
                                    </div>
                                    <div class="alert alert-info mt-3 mb-3 py-2 small">
                                        <i class="fas fa-info-circle me-1"></i>
                                        Los participantes agregados se listan en la tabla inferior para su verificación antes de emitir el permiso.
                                    </div>
                                </div>

                                <!-- PASO 3: EXCEPCIONES (OPCIONAL) -->
                                <div class="wizard-step d-none" data-step="3">
                                    <h6 class="text-uppercase fw-bold small mb-3 text-primary">
                                        <i class="fas fa-exclamation-triangle me-1"></i>Paso 3: Excepciones por Ausencia de Progenitor (Opcional)
                                    </h6>
                                    <div class="form-check form-switch mb-3">
                                        <input class="form-check-input" type="checkbox" id="chkTieneExcepcion" />
                                        <label class="form-check-label fw-semibold" for="chkTieneExcepcion">
                                            ¿Falta uno de los progenitores y aplica excepción legal o garantes?
                                        </label>
                                    </div>

                                    <div id="divExcepcionContenido" class="row g-3 d-none">
                                        <div class="col-md-5">
                                            <label for="cboTipoExcepcion" class="form-label fw-semibold">Tipo de Excepción</label>
                                            <select id="cboTipoExcepcion" class="form-select">
                                            </select>
                                        </div>
                                        <div class="col-md-7">
                                            <label for="txtDetalleRespaldo" class="form-label fw-semibold">Detalle / Nro. de Documento Legal</label>
                                            <input type="text" id="txtDetalleRespaldo" class="form-control" placeholder="Ej: Poder Nro. 145/2026 - Notaría 2da / Certificado Nro..." />
                                        </div>
                                        <div class="col-12 d-none" id="alertaGarantes">
                                            <div class="alert alert-warning mb-0 py-2 small">
                                                <i class="fas fa-user-shield me-1"></i>
                                                <strong>Regla obligatoria:</strong> Al seleccionar Abandono, debes haber registrado exactamente <strong>2 Garantes</strong> con firma presencial en el Paso 2.
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                <!-- PASO 4: CHECKLIST DE REQUISITOS -->
                                <div class="wizard-step d-none" data-step="4">
                                    <h6 class="text-uppercase fw-bold small mb-3 text-primary">
                                        <i class="fas fa-clipboard-check me-1"></i>Paso 4: Verificación Obligatoria de Requisitos
                                    </h6>
                                    <div class="table-responsive">
                                        <table class="table table-bordered table-hover align-middle mb-0" id="tbRequisitos">
                                            <thead>
                                                <tr>
                                                    <th>Requisito Obligatorio</th>
                                                    <th class="text-center" style="width: 160px;">Original Verificado</th>
                                                    <th class="text-center" style="width: 180px;">Fotocopias Entregadas</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>

                                <!-- PASO 5: CONFIRMACIÓN -->
                                <div class="wizard-step d-none" data-step="5">
                                    <div class="text-center py-3">
                                        <i class="fas fa-check-circle text-success fa-3x mb-3"></i>
                                        <h5 class="fw-bold">¡Todo listo para emitir el Permiso de Viaje!</h5>
                                        <p class="mb-3">Verifica el resumen en la tabla inferior. Al finalizar se generará el código correlativo oficial y podrás imprimir el documento.</p>
                                        <div class="d-inline-flex gap-3 flex-wrap justify-content-center border rounded-3 p-3">
                                            <span><strong>Caso:</strong> <span id="lblResumenCaso">-</span></span>
                                            <span><strong>Destino:</strong> <span id="lblResumenDestino">-</span></span>
                                            <span><strong>Participantes:</strong> <span id="lblResumenParticipantes" class="badge bg-primary">0</span></span>
                                        </div>
                                    </div>
                                </div>

                            </div>

                            <!-- Botones de navegación -->
                            <div class="card-footer d-flex justify-content-between align-items-center py-3 px-4">
                                <button type="button" class="btn btn-outline-secondary rounded-pill px-4" id="btnPrev" disabled>
                                    <i class="fas fa-arrow-left me-1"></i>Anterior
                                </button>
                                <div>
                                    <button type="button" class="btn btn-primary rounded-pill px-4" id="btnNext">
                                        Siguiente <i class="fas fa-arrow-right ms-1"></i>
                                    </button>
                                    <button type="button" class="btn btn-success rounded-pill px-4 d-none" id="btnFinish">
                                        <i class="fas fa-save me-1"></i>Emitir Permiso
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- TABLA RESUMEN DE PARTICIPANTES AGREGADOS -->
            <div class="card shadow rounded-4">
                <div class="card-header d-flex justify-content-between align-items-center py-3">
                    <h6 class="text-uppercase fw-bold small mb-0">
                        <i class="fas fa-list-ul me-1 text-primary"></i>Participantes en este Permiso
                    </h6>
                    <span class="badge bg-primary rounded-pill" id="badgeTotalParticipantes">0 registros</span>
                </div>
                <div class="card-body">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0" id="tbParticipantes">
                            <thead>
                                <tr>
                                    <th>CI</th>
                                    <th>Nombre Completo</th>
                                    <th>Rol en Permiso</th>
                                    <th class="text-center">Firma Presencial</th>
                                    <th class="text-center" style="width: 90px;">Acción</th>
                                </tr>
                            </thead>
                            <tbody>
                                <!-- Se llena dinámicamente desde Permisos.js -->
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

        </div>
    </div>

    <div class="modal fade" id="modalPersona" tabindex="-1" aria-labelledby="modalPersonaLabel" aria-hidden="true" data-bs-backdrop="static" data-bs-keyboard="false">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title fw-bold" id="modalPersonaLabel">
                        <i class="fas fa-user-plus text-primary me-2"></i>Registrar Persona
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                </div>

                <div class="modal-body p-4">
                    <div class="row g-3">
                        <div class="col-md-4">
                            <label for="txtNroCi" class="form-label fw-semibold small">Nro. CI <span class="text-danger">*</span></label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="fas fa-id-card text-muted"></i></span>
                                <input type="text" id="txtNroCi" name="NroCi" class="form-control modelze" maxlength="20" autocomplete="off" />
                            </div>
                        </div>

                        <div class="col-md-4">
                            <label for="txtNombres" class="form-label fw-semibold small">Nombres <span class="text-danger">*</span></label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="fas fa-user text-muted"></i></span>
                                <input type="text" id="txtNombres" name="Nombres" class="form-control modelze" maxlength="100" autocomplete="off" />
                            </div>
                        </div>

                        <div class="col-md-4">
                            <label for="txtApellidos" class="form-label fw-semibold small">Apellidos <span class="text-danger">*</span></label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="fas fa-user text-muted"></i></span>
                                <input type="text" id="txtApellidos" name="Apellidos" class="form-control modelze" maxlength="100" autocomplete="off" />
                            </div>
                        </div>

                        <div class="col-md-4">
                            <label for="cboSexo" class="form-label fw-semibold small">Sexo <span class="text-danger">*</span></label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="fas fa-venus-mars text-muted"></i></span>
                                <select id="cboSexo" name="Sexo" class="form-select">
                                    <option value="">Seleccione</option>
                                    <option value="F">Femenino</option>
                                    <option value="M">Masculino</option>
                                </select>
                            </div>
                        </div>

                        <div class="col-md-4">
                            <label for="txtFecha" class="form-label fw-semibold small">Fecha de Nacimiento <span class="text-danger">*</span></label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="fas fa-calendar-day text-muted"></i></span>
                                <input type="text" id="txtFecha" name="FechaNacimientoStr" class="form-control modelze" autocomplete="off" readonly />
                            </div>
                        </div>

                        <div class="col-md-4">
                            <label for="txtCelular" class="form-label fw-semibold small">Celular</label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="fas fa-phone text-muted"></i></span>
                                <input type="text" id="txtCelular" name="Celular" class="form-control modelze" maxlength="20" autocomplete="off" />
                            </div>
                        </div>

                        <div class="col-12">
                            <label for="txtDireccion" class="form-label fw-semibold small">Dirección</label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="fas fa-map-marker-alt text-muted"></i></span>
                                <input type="text" id="txtDireccion" name="Direccion" class="form-control modelze" maxlength="200" autocomplete="off" />
                            </div>
                        </div>
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-danger rounded-pill" data-bs-dismiss="modal">
                        <i class="fas fa-times me-2"></i>Cancelar
                    </button>
                    <button id="btnGuardarPer" type="button" class="btn btn-primary rounded-pill px-4">
                        <i class="fas fa-save me-2"></i>Guardar Registro
                    </button>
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
    <%--<script src="assets/plugins/select2/select2.min.js"></script>
    <script src="assets/plugins/select2/es.min.js"></script>--%>
    <script src="js/Permisos.js?v=<%= DateTime.Now.ToString("yyyyMMddHHmmss") %>" type="text/javascript"></script>
</asp:Content>
