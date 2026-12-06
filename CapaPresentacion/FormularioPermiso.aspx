<%@ Page Title="" Language="C#" MasterPageFile="~/PageMaster.Master" AutoEventWireup="true" CodeBehind="FormularioPermiso.aspx.cs" Inherits="CapaPresentacion.FormularioPermiso" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="body" runat="server">
    <!-- Barra superior de acciones -->
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
            <h5 class="fw-bold mb-0">
                <i class="fas fa-file-signature text-primary me-2"></i>Vista Previa del Permiso de Viaje
            </h5>
            <small class="text-body-secondary">Verifica los datos antes de generar el documento oficial en PDF.</small>
        </div>
        <div class="d-flex flex-wrap gap-2">
            <a href="Permisos.aspx" class="btn btn-outline-secondary btn-sm rounded-pill px-3 d-inline-flex align-items-center gap-2">
                <i class="fas fa-arrow-left"></i>
                <span>Nuevo Permiso</span>
            </a>
            <button type="button" id="btnReporte" class="btn btn-danger btn-sm rounded-pill px-4 d-inline-flex align-items-center gap-2 shadow-sm">
                <i class="fas fa-file-pdf"></i>
                <span>Generar PDF</span>
            </button>
        </div>
    </div>

    <!-- Tarjeta principal compacta -->
    <div class="card shadow border-top border-4 border-primary rounded-4">
        <div class="card-body p-3 p-md-4">

            <!-- 1. CABECERA INSTITUCIONAL + QR -->
            <div class="row align-items-center g-3 pb-3 mb-3 border-bottom">
                <div class="col-auto text-center">
                    <img id="imgLogoInstitucional" src="assets/img/dg-ag.png" alt="Logo DG&AG" class="img-fluid" style="max-height: 75px;" />
                </div>
                <div class="col">
                    <div class="d-flex flex-wrap align-items-center gap-2 mb-1">
                        <span class="badge text-bg-primary" id="lblTipoPermiso">Cargando caso...</span>
                        <span class="badge text-bg-success" id="lblEstadoPermiso">Emitido</span>
                    </div>
                    <h6 class="fw-bold text-uppercase mb-0">Dirección de Género y Asuntos Generacionales</h6>
                    <div class="small text-body-secondary">Defensoría de la Niñez y Adolescencia — Riberalta</div>
                    <div class="mt-1">
                        <span class="small text-body-secondary">Código:</span>
                        <span class="fw-bold text-primary ms-1" id="lblCodigoCorrelativo">---</span>
                    </div>
                </div>
                <div class="col-auto text-center">
                    <div class="bg-white p-1 rounded-2 border d-inline-block">
                        <img id="imgQrPreview" src="" alt="Código QR" width="76" height="76" />
                    </div>
                    <div class="small text-body-secondary mt-1" style="font-size: 0.7rem;">Verificación QR</div>
                </div>
            </div>

            <!-- 2. DATOS DEL VIAJE Y VIGENCIA (COMPACTO) -->
            <div class="row g-2 mb-3 small">
                <div class="col-6 col-md-3">
                    <div class="border rounded-3 p-2 h-100">
                        <div class="text-body-secondary" style="font-size: 0.75rem;">Origen / Destino</div>
                        <div class="fw-semibold"><span id="lblOrigen">Riberalta</span> <i class="fas fa-arrow-right mx-1 text-primary"></i> <span id="lblDestino">-</span></div>
                    </div>
                </div>
                <div class="col-6 col-md-3">
                    <div class="border rounded-3 p-2 h-100">
                        <div class="text-body-secondary" style="font-size: 0.75rem;">Fecha de Viaje</div>
                        <div class="fw-semibold" id="lblFechaViaje">-</div>
                    </div>
                </div>
                <div class="col-6 col-md-3">
                    <div class="border rounded-3 p-2 h-100">
                        <div class="text-body-secondary" style="font-size: 0.75rem;">Emisión / Vencimiento (90d)</div>
                        <div class="fw-semibold"><span id="lblFechaEmision">-</span> <span class="text-body-secondary">|</span> <span class="text-danger" id="lblFechaVencimiento">-</span></div>
                    </div>
                </div>
                <div class="col-6 col-md-3">
                    <div class="border rounded-3 p-2 h-100">
                        <div class="text-body-secondary" style="font-size: 0.75rem;">Emitido por (Técnico)</div>
                        <div class="fw-semibold text-truncate" id="lblUsuarioEmisor">-</div>
                    </div>
                </div>
                <div class="col-12 col-md-6">
                    <div class="border rounded-3 p-2 h-100">
                        <span class="text-body-secondary">Motivo del Viaje:</span>
                        <span class="fw-semibold ms-1" id="lblMotivoViaje">-</span>
                    </div>
                </div>
                <div class="col-12 col-md-6 d-none" id="divPreviewInstitucion">
                    <div class="border rounded-3 p-2 h-100">
                        <span class="text-body-secondary">Institución Solicitante:</span>
                        <span class="fw-semibold ms-1" id="lblInstitucion">-</span>
                    </div>
                </div>
                <div class="col-12 d-none" id="divPreviewObservaciones">
                    <div class="border rounded-3 p-2">
                        <span class="text-body-secondary">Observaciones:</span>
                        <span class="ms-1" id="lblObservaciones">-</span>
                    </div>
                </div>
            </div>

            <!-- 3. PARTICIPANTES -->
            <div class="mb-3">
                <h6 class="text-uppercase fw-bold small text-primary mb-2">
                    <i class="fas fa-users me-1"></i>Participantes del Permiso
                </h6>
                <div class="table-responsive">
                    <table class="table table-sm table-bordered table-hover align-middle mb-0 small" id="tbPreviewParticipantes">
                        <thead>
                            <tr>
                                <th style="width: 110px;">CI</th>
                                <th>Nombre Completo</th>
                                <th style="width: 90px;">Edad</th>
                                <th style="width: 130px;">Rol</th>
                                <th class="text-center" style="width: 90px;">Firma</th>
                            </tr>
                        </thead>
                        <tbody>
                            <tr>
                                <td colspan="5" class="text-center py-2 text-body-secondary">Cargando participantes...</td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- 4. REQUISITOS VERIFICADOS Y EXCEPCIONES (EN PARALELO) -->
            <div class="row g-3">
                <div class="col-12 col-lg-7">
                    <h6 class="text-uppercase fw-bold small text-primary mb-2">
                        <i class="fas fa-clipboard-check me-1"></i>Requisitos Verificados
                    </h6>
                    <div class="table-responsive">
                        <table class="table table-sm table-bordered align-middle mb-0 small" id="tbPreviewDocumentos">
                            <thead>
                                <tr>
                                    <th>Requisito</th>
                                    <th class="text-center" style="width: 75px;">Orig.</th>
                                    <th class="text-center" style="width: 75px;">Copias</th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr>
                                    <td colspan="3" class="text-center py-2 text-body-secondary">Cargando requisitos...</td>
                                </tr>
                            </tbody>
                        </table>
                    </div>
                </div>

                <div class="col-12 col-lg-5">
                    <h6 class="text-uppercase fw-bold small text-primary mb-2">
                        <i class="fas fa-shield-alt me-1"></i>Excepciones / Respaldo Legal
                    </h6>
                    <div id="divPreviewExcepciones" class="border rounded-3 p-2 small">
                        <span class="text-body-secondary">Sin excepciones registradas.</span>
                    </div>
                </div>
            </div>

        </div>
    </div>
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="footer" runat="server">
    <!-- Librerías para PDF y QR -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf-autotable/3.5.31/jspdf.plugin.autotable.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/qrious/4.0.2/qrious.min.js"></script>
    <script src="js/FormularioPermiso.js?v=<%= DateTime.Now.ToString("yyyyMMddHHmmss") %>" type="text/javascript"></script>
</asp:Content>
