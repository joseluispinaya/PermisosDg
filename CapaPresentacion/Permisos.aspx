<%@ Page Title="" Language="C#" MasterPageFile="~/PageMaster.Master" AutoEventWireup="true" CodeBehind="Permisos.aspx.cs" Inherits="CapaPresentacion.Permisos" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="assets/plugins/datatables.net-bs5/css/dataTables.bootstrap5.min.css" rel="stylesheet" />
    <link href="assets/plugins/datatables.net-responsive-bs5/css/responsive.bootstrap5.min.css" rel="stylesheet" />
    <link href="assets/plugins/flatpickr/flatpickr.min.css" rel="stylesheet" />
    <link href="assets/plugins/select2/select2.min.css" rel="stylesheet" />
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
                                                    <option value="1">Caso 1 - Viaja Solo</option>
                                                    <option value="2" selected>Caso 2 - Con un Progenitor</option>
                                                    <option value="3">Caso 3 - Con Tercera Persona</option>
                                                    <option value="4">Caso 4 - Delegación</option>
                                                </select>
                                            </div>
                                        </div>
                                        <div class="col-md-2 text-center">
                                            <span class="badge text-bg-success p-2 d-inline-flex align-items-center gap-1">
                                                <i class="fas fa-shield-alt"></i>
                                                <span>ORIGEN | RIBERALTA</span>
                                            </span>
                                        </div>
                                    </div>
                                    <div class="row g-3">
                                        <div class="col-md-5">
                                            <label for="txtMotivoViaje" class="form-label fw-semibold">Motivo del Viaje <span class="text-danger">*</span></label>
                                            <input type="text" id="txtMotivoViaje" class="form-control" placeholder="Ej: Vacaciones familiares, torneo deportivo..." value="Vacaciones escolares" />
                                        </div>
                                        <div class="col-md-4">
                                            <label for="txtDestino" class="form-label fw-semibold">Destino <span class="text-danger">*</span></label>
                                            <input type="text" id="txtDestino" class="form-control" placeholder="Ej: Trinidad - Beni" value="Santa Cruz de la Sierra" />
                                        </div>
                                        <div class="col-md-3">
                                            <label for="txtFechaViaje" class="form-label fw-semibold">Fecha de Viaje <span class="text-danger">*</span></label>
                                            <div class="input-group">
                                                <span class="input-group-text"><i class="fas fa-calendar-day text-muted"></i></span>
                                                <input type="text" id="txtFechaViaje" class="form-control" autocomplete="off" />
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
                                    <h6 class="text-uppercase fw-bold small mb-3 text-primary">
                                        <i class="fas fa-users me-1"></i>Paso 2: Agregar Participantes (Menores, Progenitores, Acompañantes, Garantes)
                                    </h6>
                                    <div class="row g-3 align-items-end">
                                        <div class="col-md-5">
                                            <label for="cboPersona" class="form-label fw-semibold">Buscar Persona (CI o Nombre)</label>
                                            <select id="cboPersona" class="form-select">
                                                <option value="">-- Seleccione una persona --</option>
                                                <option value="101" data-ci="7654321">Mateo Pérez Rojas (CI: 7654321)</option>
                                                <option value="102" data-ci="4123456">Carlos Pérez Mamani (CI: 4123456)</option>
                                                <option value="103" data-ci="5123789">María Rojas Vargas (CI: 5123789)</option>
                                                <option value="104" data-ci="6234890">Luis Gómez Roca (CI: 6234890)</option>
                                            </select>
                                        </div>
                                        <div class="col-md-3">
                                            <label for="cboRolParticipante" class="form-label fw-semibold">Rol en el Permiso</label>
                                            <select id="cboRolParticipante" class="form-select">
                                                <option value="1">Menor</option>
                                                <option value="2">Progenitor</option>
                                                <option value="3">Acompañante</option>
                                                <option value="4">Delegado</option>
                                                <option value="5">Garante</option>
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
                                                <option value="1">Certificado de Defunción</option>
                                                <option value="2">Certificado Médico</option>
                                                <option value="3">Sentencia Ejecutoriada de guarda o tutela</option>
                                                <option value="4">Poder notariado amplio y suficiente o específico</option>
                                                <option value="5">Abandono de progenitor (Requiere 2 Garantes)</option>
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
                                                <!-- Hardcodeado de ejemplo (en producción se llena según cboTipoPermiso) -->
                                                <tr data-idrequisito="1">
                                                    <td>Cédula de Identidad de la Niña, Niño y/o Adolescente <span class="badge bg-secondary ms-1">2 fotocopias</span></td>
                                                    <td class="text-center">
                                                        <input type="checkbox" class="form-check-input chk-original" checked /></td>
                                                    <td class="text-center">
                                                        <input type="checkbox" class="form-check-input chk-fotocopia" checked /></td>
                                                </tr>
                                                <tr data-idrequisito="2">
                                                    <td>Cédula de Identidad de ambos progenitores <span class="badge bg-secondary ms-1">2 fotocopias</span></td>
                                                    <td class="text-center">
                                                        <input type="checkbox" class="form-check-input chk-original" checked /></td>
                                                    <td class="text-center">
                                                        <input type="checkbox" class="form-check-input chk-fotocopia" checked /></td>
                                                </tr>
                                                <tr data-idrequisito="4">
                                                    <td>Presencia física de ambos progenitores para firma del formulario</td>
                                                    <td class="text-center"><span class="badge bg-light text-dark">N/A</span></td>
                                                    <td class="text-center"><span class="badge bg-light text-dark">N/A</span></td>
                                                </tr>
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
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="footer" runat="server">
    <script src="assets/plugins/datatables.net/js/jquery.dataTables.min.js"></script>
    <script src="assets/plugins/datatables.net-bs5/js/dataTables.bootstrap5.min.js"></script>
    <script src="assets/plugins/datatables.net-responsive/js/dataTables.responsive.min.js"></script>
    <script src="assets/plugins/datatables.net-responsive-bs5/js/responsive.bootstrap5.min.js"></script>
    <script src="assets/plugins/flatpickr/flatpickr.min.js"></script>
    <script src="assets/plugins/flatpickr/es.js"></script>
    <script src="assets/plugins/select2/select2.min.js"></script>
    <script src="assets/plugins/select2/es.min.js"></script>
    <script src="js/Permisos.js?v=<%= DateTime.Now.ToString("yyyyMMddHHmmss") %>" type="text/javascript"></script>
</asp:Content>
