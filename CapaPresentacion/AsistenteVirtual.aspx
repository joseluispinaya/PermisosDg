<%@ Page Title="" Language="C#" MasterPageFile="~/PageMaster.Master" AutoEventWireup="true" CodeBehind="AsistenteVirtual.aspx.cs" Inherits="CapaPresentacion.AsistenteVirtual" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="body" runat="server">
    <div class="row g-4">

        <!-- COLUMNA IZQUIERDA (4): Presentación del Bot y Alcance Normativo -->
        <div class="col-12 col-lg-4">
            <div class="card shadow border-top border-4 border-primary rounded-4 h-100">
                <div class="card-body p-4 d-flex flex-column">

                    <div class="text-center mb-3">
                        <div class="d-inline-flex align-items-center justify-content-center rounded-circle bg-primary bg-opacity-10 p-3 mb-2"
                            style="width: 102px; height: 102px;">
                            <img src="assets/img/ai.png" alt="Asistente Virtual DNA" class="img-fluid"
                                style="max-height: 82px; object-fit: contain;" />
                        </div>
                        <h5 class="fw-bold mb-1">Asistente Normativo NNA</h5>
                        <span class="badge rounded-pill text-bg-success">
                            <i class="fas fa-circle fa-2xs me-1"></i>En línea • Ley N° 548
                        </span>
                    </div>

                    <p class="small text-body-secondary text-center mb-3">
                        Herramienta de apoyo inmediato para el personal de ventanilla, terminal y aeropuerto sobre
                                    requisitos de viaje y normativa vigente.
                    </p>

                    <div class="border rounded-3 p-3 bg-body-tertiary mb-3">
                        <div class="fw-bold small mb-2 text-primary">
                            <i class="fas fa-graduation-cap me-1"></i>Capacitado para orientar en:
                        </div>
                        <ul class="small mb-0 ps-3 d-flex flex-column gap-1">
                            <li>Requisitos de viajes nacionales e internacionales (Ley N° 548).</li>
                            <li>Documentación cuando viaja con un solo progenitor o tercero.</li>
                            <li>Procedimientos ante falta de autorización o alertas activas.</li>
                            <li>Derivación oportuna a las áreas de DEMUNAR.</li>
                        </ul>
                    </div>

                    <!-- Preguntas rápidas para agilizar la demostración -->
                    <div class="mb-3">
                        <div class="fw-semibold small text-body-secondary mb-2">
                            <i class="fas fa-bolt text-warning me-1"></i>Consultas rápidas:
                        </div>
                        <div class="d-flex flex-column gap-2">
                            <button type="button"
                                class="btn btn-outline-primary btn-sm text-start rounded-3 btn-consulta-rapida"
                                data-pregunta="¿Qué requisitos necesita un menor para viajar con solo uno de sus padres?">
                                <i class="fas fa-comment-dots me-1"></i>Viaje con un solo progenitor
                            </button>
                            <button type="button"
                                class="btn btn-outline-primary btn-sm text-start rounded-3 btn-consulta-rapida"
                                data-pregunta="¿Qué documentos se piden si el menor viaja con su abuelo o un tío?">
                                <i class="fas fa-comment-dots me-1"></i>Viaje con tercero (tío/abuelo)
                            </button>
                            <button type="button"
                                class="btn btn-outline-primary btn-sm text-start rounded-3 btn-consulta-rapida"
                                data-pregunta="¿Qué hago si el padre está en el exterior y no puede firmar el permiso?">
                                <i class="fas fa-comment-dots me-1"></i>Progenitor en el exterior
                            </button>
                        </div>
                    </div>

                    <!-- Aviso Legal Obligatorio -->
                    <div class="alert alert-warning py-2 px-3 small mb-0 mt-auto">
                        <i class="fas fa-balance-scale me-1"></i>
                        <strong>Aviso:</strong> Esta orientación es referencial. Para casos complejos o trámites
                                    legales, derive al ciudadano a las oficinas de la <strong>Defensoría (DNA)</strong> con los
                                    asesores legales.
                    </div>

                </div>
            </div>
        </div>

        <!-- COLUMNA DERECHA (8): Interfaz de Chat -->
        <div class="col-12 col-lg-8">
            <div class="card shadow border-top border-4 border-primary rounded-4 ai-chat-card">

                <!-- Cabecera del Chat -->
                <div class="ai-chat-header">
                    <div class="d-flex align-items-center gap-3">
                        <img src="assets/img/ai.png" alt="Bot" class="ai-chat-avatar" />
                        <div>
                            <div class="fw-bold lh-sm">Asistente Virtual — DNA Riberalta</div>
                            <small class="text-body-secondary">Consultor Normativo y de Requisitos de Viaje</small>
                        </div>
                    </div>
                    <button type="button" id="btnLimpiarChat"
                        class="btn btn-outline-secondary btn-sm rounded-pill px-3" title="Reiniciar conversación">
                        <i class="fas fa-broom me-1"></i>Limpiar
                    </button>
                </div>

                <!-- Cuerpo de Mensajes -->
                <div class="ai-chat-body" id="chatMensajes">
                    <!-- Mensaje de bienvenida inicial -->
                    <div class="ai-chat-item start">
                        <img src="assets/img/ai.png" alt="Bot" class="ai-chat-avatar" />
                        <div class="ai-chat-bubble">
                            <div class="ai-chat-name text-primary">Asistente DNA</div>
                            <div>
                                ¡Hola! Soy tu asistente normativo basado en la <strong>Ley N° 548 (Código Niña, Niño y Adolescente)</strong>.
                                <br />
                                <br />
                                Escribe tu consulta sobre requisitos de viaje o situaciones en ventanilla y te brindaré una orientación rápida.
                            </div>
                            <div class="ai-chat-time">Ahora</div>
                        </div>
                    </div>
                </div>

                <!-- Área de Escritura (Textarea + Botón Enviar) -->
                <div class="ai-chat-footer">
                    <div class="d-flex align-items-stretch gap-2">
                        <textarea id="txtMensajeChat" class="form-control ai-chat-textarea rounded-3" rows="2"
                            placeholder="Escribe tu consulta aquí... (Presiona Enter para enviar)"></textarea>
                        <button type="button" id="btnEnviarChat"
                            class="btn btn-primary rounded-3 px-4 py-2 flex-shrink-0">
                            <i class="fas fa-paper-plane me-1"></i>Enviar
                        </button>
                    </div>
                </div>

            </div>
        </div>

    </div>
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="footer" runat="server">
    <script src="js/AsistenteVirtual.js?v=<%= DateTime.Now.ToString("yyyyMMddHHmmss") %>" type="text/javascript"></script>
</asp:Content>
