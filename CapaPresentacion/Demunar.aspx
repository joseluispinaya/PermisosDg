<%@ Page Title="" Language="C#" MasterPageFile="~/PageMaster.Master" AutoEventWireup="true" CodeBehind="Demunar.aspx.cs" Inherits="CapaPresentacion.Demunar" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .caso-kpi-box {
            border-radius: 0.75rem;
            border: 1px solid var(--bs-border-color);
        }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="body" runat="server">
    <!-- CABECERA: Referencia DEMUNAR + Buscador de Código de Caso -->
    <div class="card shadow border-top border-4 border-primary rounded-4 mb-4">
        <div class="card-body p-4">
            <div class="row g-3 align-items-center pb-3 border-bottom">
                <div class="col-12 col-lg-7">
                    <div class="d-flex align-items-center gap-3">
                        <img src="assets/img/dg-ag.png" alt="Logo DG&AG" width="50" height="50"
                            class="rounded-3 flex-shrink-0" style="object-fit: contain;" />
                        <div>
                            <h5 class="fw-bold mb-0">
                                <i class="fas fa-balance-scale text-primary me-2"></i>DEMUNAR — Seguimiento de Casos
                            </h5>
                            <div class="text-body-secondary small">
                                Defensoría Municipal de la Niñez y Adolescencia — Equipo Multidisciplinario (Riberalta)
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-12 col-lg-5">
                    <label for="txtCodigoCaso" class="form-label fw-semibold small mb-1">
                        <i class="fas fa-folder-open text-primary me-1"></i>Código de Caso
                    </label>
                    <div class="input-group">
                        <input type="text" id="txtCodigoCaso" class="form-control"
                            value="DEM-2026-0142" placeholder="Ej: DEM-2026-0142" />
                        <button type="button" id="btnBuscarCaso" class="btn btn-primary px-3">
                            <i class="fas fa-search me-1"></i>Buscar
                        </button>
                    </div>
                </div>
            </div>

            <!-- RESUMEN DEL CASO CONSULTADO (Datos simulados) -->
            <div class="row g-3 mt-1" id="panelResumenCaso">
                <div class="col-12 col-sm-6 col-xl-3">
                    <div class="caso-kpi-box bg-body-tertiary p-3 h-100">
                        <div class="text-body-secondary text-uppercase fw-semibold" style="font-size: 0.7rem;">
                            Código de Expediente
                        </div>
                        <div class="fw-bold fs-6 mt-1 text-primary" id="lblResumenCodigo">DEM-2026-0142</div>
                        <small class="text-body-secondary">Apertura: 02 Dic 2026</small>
                    </div>
                </div>

                <div class="col-12 col-sm-6 col-xl-3">
                    <div class="caso-kpi-box bg-body-tertiary p-3 h-100">
                        <div class="text-body-secondary text-uppercase fw-semibold" style="font-size: 0.7rem;">
                            NNA Beneficiario (Reserva Legal)
                        </div>
                        <div class="fw-bold fs-6 mt-1">M. A. R. S. (9 años)</div>
                        <small class="text-body-secondary">Sexo: Masculino</small>
                    </div>
                </div>

                <div class="col-12 col-sm-6 col-xl-3">
                    <div class="caso-kpi-box bg-body-tertiary p-3 h-100">
                        <div class="text-body-secondary text-uppercase fw-semibold" style="font-size: 0.7rem;">
                            Tipología del Caso
                        </div>
                        <div class="fw-bold fs-6 mt-1">Asistencia Familiar y Guarda</div>
                        <small class="text-body-secondary">Prioridad: Media - Alta</small>
                    </div>
                </div>

                <div class="col-12 col-sm-6 col-xl-3">
                    <div class="caso-kpi-box bg-body-tertiary p-3 h-100 d-flex flex-column justify-content-center">
                        <div class="d-flex align-items-center justify-content-between mb-1">
                            <span class="text-body-secondary text-uppercase fw-semibold" style="font-size: 0.7rem;">
                                Estado Actual
                            </span>
                            <span class="badge rounded-pill text-bg-warning">
                                <i class="fas fa-spinner fa-spin me-1"></i>En Seguimiento
                            </span>
                        </div>
                        <small class="text-body-secondary">5 actuaciones registradas</small>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- LÍNEA DE TIEMPO DEL EQUIPO MULTIDISCIPLINARIO -->
    <div class="row justify-content-center" id="contenedorTimelineCaso">
        <div class="col-12 col-xxl-10">
            <div class="timeline">

                <!-- GRUPO 1: APERTURA -->
                <div class="timeline-show mb-4 text-center">
                    <span class="time-show-name">
                        <i class="far fa-calendar-check me-1"></i>Apertura del Caso — 02 Dic 2026
                    </span>
                </div>

                <!-- ÍTEM 1 (Izquierda): Recepción y Orientación -->
                <div class="timeline-lg-item timeline-item-left">
                    <div class="timeline-desk">
                        <span class="timeline-icon border-secondary">
                            <i class="fas fa-clipboard-list text-secondary"></i>
                        </span>
                        <div class="timeline-box">
                            <span class="arrow-alt"></span>
                            <div class="d-flex align-items-center gap-2 mb-3">
                                <img src="assets/img/user/user-1.jpg" alt="Avatar" class="timeline-avatar" />
                                <div class="overflow-hidden">
                                    <p class="fw-semibold mb-0 text-truncate">Lic. Carla Mendoza</p>
                                    <span class="badge text-bg-secondary bg-opacity-25 text-body fw-normal">
                                        Recepción y Orientación
                                    </span>
                                </div>
                                <div class="ms-auto flex-shrink-0">
                                    <span class="badge text-bg-secondary bg-opacity-25 text-body fw-normal">
                                        <i class="far fa-clock me-1"></i>02 Dic — 08:45
                                    </span>
                                </div>
                            </div>
                            <h6 class="fw-bold mb-2">Registro de Denuncia y Apertura de Expediente</h6>
                            <p class="small text-body-secondary mb-3">
                                Se recibió a la progenitora en oficinas de DEMUNAR. Se tomó declaración inicial, se verificó documentación del menor y se derivó el caso al área legal y social.
                            </p>
                            <button type="button" class="btn btn-primary btn-sm rounded-pill px-3 btn-ver-detalle-caso"
                                data-area="Recepción y Orientación"
                                data-profesional="Lic. Carla Mendoza"
                                data-fecha="02/12/2026 08:45"
                                data-titulo="Registro de Denuncia y Apertura de Expediente"
                                data-detalle="Se realizó el llenado del formulario único de ingreso (FUI). Se adjuntaron copias de cédula de identidad de la madre y certificado de nacimiento del menor M.A.R.S. Se asignó el código DEM-2026-0142 y se remitió de inmediato a Asesoría Legal."
                                data-proxima="Entrevista jurídica y valoración de medidas de protección.">
                                <i class="fas fa-eye me-1"></i>Ver más detalles
                            </button>
                        </div>
                    </div>
                </div>

                <!-- ÍTEM 2 (Derecha): Área Legal -->
                <div class="timeline-lg-item timeline-item-right">
                    <div class="timeline-desk">
                        <span class="timeline-icon border-primary">
                            <i class="fas fa-gavel text-primary"></i>
                        </span>
                        <div class="timeline-box">
                            <span class="arrow"></span>
                            <div class="d-flex align-items-center gap-2 mb-3">
                                <img src="assets/img/user/user-3.jpg" alt="Avatar" class="timeline-avatar" />
                                <div class="overflow-hidden">
                                    <p class="fw-semibold mb-0 text-truncate">Abg. Roberto Suárez</p>
                                    <span class="badge text-bg-primary bg-opacity-25 text-primary fw-semibold">
                                        Área Legal
                                    </span>
                                </div>
                                <div class="ms-auto flex-shrink-0">
                                    <span class="badge text-bg-secondary bg-opacity-25 text-body fw-normal">
                                        <i class="far fa-clock me-1"></i>02 Dic — 11:15
                                    </span>
                                </div>
                            </div>
                            <h6 class="fw-bold mb-2">Orientación Jurídica y Citación a Conciliación</h6>
                            <p class="small text-body-secondary mb-3">
                                Se asesoró sobre derechos de asistencia familiar conforme al Código Niña, Niño y Adolescente (Ley 548) y se emitió la primera citación formal al progenitor.
                            </p>
                            <button type="button" class="btn btn-primary btn-sm rounded-pill px-3 btn-ver-detalle-caso"
                                data-area="Área Legal"
                                data-profesional="Abg. Roberto Suárez"
                                data-fecha="02/12/2026 11:15"
                                data-titulo="Orientación Jurídica y Citación a Conciliación"
                                data-detalle="Se elaboró el acta de orientación legal y se emitió citación N° 089/2026 para audiencia de conciliación en oficina. Asimismo, se solicitó informe psicosocial al equipo técnico para respaldar el expediente."
                                data-proxima="Audiencia de conciliación programada para el 15/12/2026.">
                                <i class="fas fa-eye me-1"></i>Ver más detalles
                            </button>
                        </div>
                    </div>
                </div>

                <!-- GRUPO 2: INTERVENCIÓN TÉCNICA -->
                <div class="timeline-show mb-4 text-center">
                    <span class="time-show-name">
                        <i class="fas fa-users-cog me-1"></i>Intervención Técnica — 05 Dic 2026
                    </span>
                </div>

                <!-- ÍTEM 3 (Izquierda): Trabajo Social -->
                <div class="timeline-lg-item timeline-item-left">
                    <div class="timeline-desk">
                        <span class="timeline-icon border-success">
                            <i class="fas fa-home text-success"></i>
                        </span>
                        <div class="timeline-box">
                            <span class="arrow-alt"></span>
                            <div class="d-flex align-items-center gap-2 mb-3">
                                <img src="assets/img/user/user-1.jpg" alt="Avatar" class="timeline-avatar" />
                                <div class="overflow-hidden">
                                    <p class="fw-semibold mb-0 text-truncate">Lic. Norma Padilla</p>
                                    <span class="badge text-bg-success bg-opacity-25 text-success fw-semibold">
                                        Trabajo Social
                                    </span>
                                </div>
                                <div class="ms-auto flex-shrink-0">
                                    <span class="badge text-bg-secondary bg-opacity-25 text-body fw-normal">
                                        <i class="far fa-clock me-1"></i>05 Dic — 09:30
                                    </span>
                                </div>
                            </div>
                            <h6 class="fw-bold mb-2">Visita Domiciliaria e Informe Socioeconómico</h6>
                            <p class="small text-body-secondary mb-3">
                                Se realizó inspección en el domicilio del menor (Barrio La Cruz). Se verificaron condiciones de habitabilidad, entorno familiar y asistencia regular a la unidad educativa.
                            </p>
                            <button type="button" class="btn btn-primary btn-sm rounded-pill px-3 btn-ver-detalle-caso"
                                data-area="Trabajo Social"
                                data-profesional="Lic. Norma Padilla"
                                data-fecha="05/12/2026 09:30"
                                data-titulo="Visita Domiciliaria e Informe Socioeconómico"
                                data-detalle="El menor vive con su madre y abuela materna en vivienda propia con servicios básicos. Se constató que cuenta con red de apoyo familiar estable, pero requiere respaldo económico regular para gastos escolares y alimentación. Informe Social N° 114/2026 adjunto."
                                data-proxima="Seguimiento domiciliario en 30 días tras acuerdo legal.">
                                <i class="fas fa-eye me-1"></i>Ver más detalles
                            </button>
                        </div>
                    </div>
                </div>

                <!-- ÍTEM 4 (Derecha): Área de Psicología -->
                <div class="timeline-lg-item timeline-item-right">
                    <div class="timeline-desk">
                        <span class="timeline-icon border-info">
                            <i class="fas fa-brain text-info"></i>
                        </span>
                        <div class="timeline-box">
                            <span class="arrow"></span>
                            <div class="d-flex align-items-center gap-2 mb-3">
                                <img src="assets/img/user/user-3.jpg" alt="Avatar" class="timeline-avatar" />
                                <div class="overflow-hidden">
                                    <p class="fw-semibold mb-0 text-truncate">Lic. Valeria Justiniano</p>
                                    <span class="badge text-bg-info bg-opacity-25 text-info fw-semibold">
                                        Psicología
                                    </span>
                                </div>
                                <div class="ms-auto flex-shrink-0">
                                    <span class="badge text-bg-secondary bg-opacity-25 text-body fw-normal">
                                        <i class="far fa-clock me-1"></i>05 Dic — 15:00
                                    </span>
                                </div>
                            </div>
                            <h6 class="fw-bold mb-2">Evaluación Psicológica y Contención Emocional</h6>
                            <p class="small text-body-secondary mb-3">
                                Se efectuó entrevista lúdica y valoración emocional al menor. No se evidencian indicadores de maltrato físico, pero sí ansiedad leve ante el conflicto entre progenitores.
                            </p>
                            <button type="button" class="btn btn-primary btn-sm rounded-pill px-3 btn-ver-detalle-caso"
                                data-area="Psicología"
                                data-profesional="Lic. Valeria Justiniano"
                                data-fecha="05/12/2026 15:00"
                                data-titulo="Evaluación Psicológica y Contención Emocional"
                                data-detalle="Se aplicó entrevista clínica infantil y test proyectivo. El menor expresa apego seguro hacia su madre y manifiesta preocupación por las discusiones previas. Se recomendó orientación psicológica a ambos progenitores para evitar la exposición del niño a conflictos."
                                data-proxima="Segunda sesión de seguimiento psicológico el 18/12/2026.">
                                <i class="fas fa-eye me-1"></i>Ver más detalles
                            </button>
                        </div>
                    </div>
                </div>

                <!-- GRUPO 3: SEGUIMIENTO ACTUAL -->
                <div class="timeline-show mb-4 text-center">
                    <span class="time-show-name">
                        <i class="fas fa-shield-alt me-1"></i>Seguimiento Actual — 11 Dic 2026
                    </span>
                </div>

                <!-- ÍTEM 5 (Izquierda): Coordinación / Responsable -->
                <div class="timeline-lg-item timeline-item-left">
                    <div class="timeline-desk">
                        <span class="timeline-icon border-warning">
                            <i class="fas fa-user-tie text-warning"></i>
                        </span>
                        <div class="timeline-box">
                            <span class="arrow-alt"></span>
                            <div class="d-flex align-items-center gap-2 mb-3">
                                <img src="assets/img/user/user-1.jpg" alt="Avatar" class="timeline-avatar" />
                                <div class="overflow-hidden">
                                    <p class="fw-semibold mb-0 text-truncate">Ing. Jose Luis Pinaya</p>
                                    <span class="badge text-bg-warning bg-opacity-25 text-warning fw-semibold">
                                        Responsable de Unidad
                                    </span>
                                </div>
                                <div class="ms-auto flex-shrink-0">
                                    <span class="badge text-bg-secondary bg-opacity-25 text-body fw-normal">
                                        <i class="far fa-clock me-1"></i>11 Dic — 10:20
                                    </span>
                                </div>
                            </div>
                            <h6 class="fw-bold mb-2">Revisión Interdisciplinaria y Consolidación de Expediente</h6>
                            <p class="small text-body-secondary mb-3">
                                Se consolidaron los informes de Trabajo Social, Psicología y Área Legal. El expediente queda listo para la audiencia de conciliación y seguimiento mensual.
                            </p>
                            <button type="button" class="btn btn-primary btn-sm rounded-pill px-3 btn-ver-detalle-caso"
                                data-area="Responsable de Unidad"
                                data-profesional="Ing. Jose Luis Pinaya"
                                data-fecha="11/12/2026 10:20"
                                data-titulo="Revisión Interdisciplinaria y Consolidación de Expediente"
                                data-detalle="Se verificó que todas las áreas cumplieron los plazos establecidos. Se aprobó el paquete de informes técnicos para su presentación en audiencia y se activó recordatorio de seguimiento posterior."
                                data-proxima="Control de cumplimiento de acta de conciliación.">
                                <i class="fas fa-eye me-1"></i>Ver más detalles
                            </button>
                        </div>
                    </div>
                </div>

            </div>
        </div>
    </div>

    <!-- MODAL: Detalle de Intervención -->
    <div class="modal fade" id="modalDetalleSeguimiento" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title fw-bold">
                        <i class="fas fa-file-alt text-primary me-2"></i>Detalle de Actuación
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                </div>
                <div class="modal-body">
                    <div class="border rounded-3 p-3 bg-body-tertiary mb-3 d-flex align-items-center justify-content-between gap-2">
                        <div>
                            <div class="small text-body-secondary" id="mdArea">—</div>
                            <div class="fw-bold" id="mdProfesional">—</div>
                        </div>
                        <span class="badge text-bg-secondary bg-opacity-25 text-body border px-2 py-1" id="mdFecha">—</span>
                    </div>

                    <h6 class="fw-bold mb-2" id="mdTitulo">—</h6>
                    <p class="small text-body-secondary mb-3" id="mdDetalle">—</p>

                    <div class="alert alert-info py-2 px-3 small mb-0">
                        <div class="fw-semibold mb-1">
                            <i class="fas fa-arrow-circle-right me-1"></i>Próxima acción programada:
                        </div>
                        <div id="mdProxima">—</div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-outline-secondary btn-sm rounded-pill px-3" data-bs-dismiss="modal">
                        Cerrar
                    </button>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="footer" runat="server">
    <script src="js/Demunar.js?v=<%= DateTime.Now.ToString("yyyyMMddHHmmss") %>" type="text/javascript"></script>
</asp:Content>
