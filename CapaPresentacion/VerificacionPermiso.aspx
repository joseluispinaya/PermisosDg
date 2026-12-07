<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="VerificacionPermiso.aspx.cs" Inherits="CapaPresentacion.VerificacionPermiso" %>

<!DOCTYPE html>

<html lang="es">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Verificación Oficial de Permiso de Viaje</title>
    <link rel="shortcut icon" href="assets/img/favicon.ico">

    <!-- Vendors Base -->
    <link href="assets/css/bootstrap.min.css" rel="stylesheet" />
    <link href="assets/css/all.min.css" rel="stylesheet" />
    <link href="assets/plugins/sweetalert2/sweetalert2.min.css" rel="stylesheet" />

    <!-- Estilos personalizados para esta página -->
    <link href="assets/css/verificacion.css" rel="stylesheet" />
</head>

<body>
    <div class="container py-3 py-md-4">
        <div class="verify-wrapper">

            <!-- CABECERA INSTITUCIONAL -->
            <div class="card shadow-sm border-0 rounded-4 overflow-hidden mb-3">
                <div class="verify-header p-3 p-md-4">
                    <div class="d-flex align-items-center gap-3">
                        <div class="rounded-3 p-1 flex-shrink-0">
                            <img src="assets/img/dg-ag.png" alt="Logo DG&AG" class="img-fluid" style="max-height: 62px;" />
                        </div>
                        <div>
                            <div class="small text-white-50 text-uppercase fw-semibold" style="font-size: 0.72rem;">
                                Gobierno Autónomo Municipal de Riberalta
                            </div>
                            <h6 class="fw-bold mb-0">Dirección de Género y Asuntos Generacionales</h6>
                            <div class="small text-white-50">Defensoría de la Niñez y Adolescencia — Verificación QR</div>
                        </div>
                    </div>
                </div>

                <!-- Buscador manual de respaldo (por si el QR está dañado) -->
                <div class="card-body py-2 px-3 bg-white border-top">
                    <div class="input-group input-group-sm">
                        <span class="input-group-text bg-light"><i class="fas fa-qrcode text-primary"></i></span>
                        <input type="text" id="txtCodigoBuscar" class="form-control" placeholder="Ingrese código de permiso (Ej: DNA-00000001)" autocomplete="off" />
                        <button type="button" id="btnVerificarCodigo" class="btn btn-primary px-3">
                            <i class="fas fa-search me-1"></i>Verificar
                        </button>
                    </div>
                </div>
            </div>

            <!-- ESTADO 1: RESULTADO DEL PERMISO ENCONTRADO -->
            <div id="divResultadoPermiso" class="card shadow-sm border-0 rounded-4 d-none">
                <div class="card-body p-3 p-md-4">

                    <!-- Banner grande de Estado -->
                    <div id="bannerEstado" class="status-banner status-vigente mb-3">
                        <div class="d-flex align-items-center gap-2">
                            <i id="iconoEstado" class="fas fa-check-circle fa-2x"></i>
                            <div>
                                <div class="small fw-semibold text-uppercase" style="font-size: 0.72rem;">Estado del Documento</div>
                                <h5 class="fw-bold mb-0" id="lblEstadoPermiso">EMITIDO / VIGENTE</h5>
                            </div>
                        </div>
                        <div class="text-end">
                            <div class="small fw-semibold" style="font-size: 0.72rem;">CÓDIGO OFICIAL</div>
                            <div class="fw-bold fs-6" id="lblCodigoCorrelativo">---</div>
                        </div>
                    </div>

                    <!-- Modalidad -->
                    <div class="d-flex flex-wrap align-items-center justify-content-between gap-2 mb-3">
                        <span class="badge text-bg-primary px-3 py-2 rounded-pill" id="lblTipoPermiso">-</span>
                        <span class="small text-secondary">
                            <i class="far fa-calendar-check me-1"></i>Válido hasta: <strong class="text-danger" id="lblFechaVencimiento">-</strong>
                        </span>
                    </div>

                    <!-- Datos del Viaje -->
                    <div class="row g-2 mb-3 small">
                        <div class="col-12 col-sm-6">
                            <div class="info-box">
                                <div class="info-label">Ruta Autorizada</div>
                                <div class="fw-semibold">
                                    <span id="lblOrigen">Riberalta</span>
                                    <i class="fas fa-arrow-right mx-1 text-primary"></i>
                                    <span id="lblDestino">-</span>
                                </div>
                            </div>
                        </div>
                        <div class="col-6 col-sm-3">
                            <div class="info-box">
                                <div class="info-label">Fecha de Viaje</div>
                                <div class="fw-semibold" id="lblFechaViaje">-</div>
                            </div>
                        </div>
                        <div class="col-6 col-sm-3">
                            <div class="info-box">
                                <div class="info-label">Fecha Emisión</div>
                                <div class="fw-semibold" id="lblFechaEmision">-</div>
                            </div>
                        </div>
                        <div class="col-12 col-sm-6">
                            <div class="info-box">
                                <div class="info-label">Motivo del Viaje</div>
                                <div class="fw-semibold" id="lblMotivoViaje">-</div>
                            </div>
                        </div>
                        <div class="col-12 col-sm-6">
                            <div class="info-box">
                                <div class="info-label">Emitido por (Técnico DNA)</div>
                                <div class="fw-semibold" id="lblUsuarioEmisor">-</div>
                            </div>
                        </div>
                        <div class="col-12 d-none" id="divInstitucion">
                            <div class="info-box">
                                <div class="info-label">Institución Solicitante</div>
                                <div class="fw-semibold" id="lblInstitucion">-</div>
                            </div>
                        </div>
                    </div>

                    <!-- Participantes (Sin datos sensibles como celular o dirección) -->
                    <h6 class="text-uppercase fw-bold small text-primary mb-2">
                        <i class="fas fa-users me-1"></i>Personas Autorizadas en este Permiso
                    </h6>
                    <div class="table-responsive mb-3">
                        <table class="table table-sm table-bordered table-striped align-middle mb-0 small" id="tbParticipantes">
                            <thead class="table-dark">
                                <tr>
                                    <th style="width: 105px;">C.I.</th>
                                    <th>Nombre Completo</th>
                                    <th style="width: 85px;">Edad</th>
                                    <th style="width: 120px;">Rol</th>
                                </tr>
                            </thead>
                            <tbody>
                            </tbody>
                        </table>
                    </div>

                    <!-- Pie informativo -->
                    <div class="border-top pt-2 text-center text-secondary" style="font-size: 0.75rem;">
                        <i class="fas fa-shield-alt text-success me-1"></i>
                        Información verificada en tiempo real desde la base de datos oficial de la Defensoría de la Niñez y Adolescencia de Riberalta.
                    </div>
                </div>
            </div>

            <!-- ESTADO 2: PERMISO NO ENCONTRADO / INVÁLIDO -->
            <div id="divNoEncontrado" class="card shadow-sm border-0 rounded-4 d-none">
                <div class="card-body text-center py-5 px-4">
                    <i class="fas fa-exclamation-triangle text-danger fa-3x mb-3"></i>
                    <h5 class="fw-bold text-danger mb-1">Permiso No Encontrado</h5>
                    <p class="text-secondary small mb-0" id="lblMensajeError">
                        El código escaneado no corresponde a ningún permiso registrado en el sistema o el enlace es inválido.
                    </p>
                </div>
            </div>

        </div>
    </div>

    <!-- Vendors JS Base -->
    <script src="assets/js/jquery.min.js"></script>
    <script src="assets/js/bootstrap.bundle.min.js"></script>
    <script src="assets/plugins/sweetalert2/sweetalert2.min.js"></script>
    <script src="assets/plugins/loadingoverlay/loadingoverlay.js"></script>
    <script src="js/AlertasGlobal.js"></script>

    <!-- JS -->
    <script src="js/VerificacionPermiso.js?v=<%= DateTime.Now.ToString("yyyyMMddHHmmss") %>" type="text/javascript"></script>
</body>

</html>
