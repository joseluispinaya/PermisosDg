<%@ Page Title="" Language="C#" MasterPageFile="~/PageMaster.Master" AutoEventWireup="true" CodeBehind="Inicio.aspx.cs" Inherits="CapaPresentacion.Inicio" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="body" runat="server">
    <div class="row g-3 mb-3">
        <div class="col-12 col-md-6 col-xl-4">
            <div class="card shadow rounded-4">
                <div class="card-body">
                    <div class="d-flex align-items-center justify-content-between">
                        <div>
                            <h6 class="text-muted text-uppercase fw-semibold mb-1 small">Estado del
                                                Sistema
                            </h6>
                            <h4 class="fw-bold mb-0 text-success">Operativo</h4>
                        </div>
                        <div class="p-3 bg-success bg-opacity-10 text-success rounded">
                            <i class="fas fa-check-circle fa-lg"></i>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <div class="col-12 col-md-6 col-xl-4">
            <div class="card shadow rounded-4">
                <div class="card-body">
                    <div class="d-flex align-items-center justify-content-between">
                        <div>
                            <h6 class="text-muted text-uppercase fw-semibold mb-1 small">Usuarios
                                                Registrados</h6>
                            <h4 class="fw-bold mb-0">1,248</h4>
                        </div>
                        <div class="p-3 bg-primary bg-opacity-10 text-primary rounded">
                            <i class="fas fa-users fa-lg"></i>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <div class="col-12 col-md-6 col-xl-4">
            <div class="card shadow rounded-4">
                <div class="card-body">
                    <div class="d-flex align-items-center justify-content-between">
                        <div>
                            <h6 class="text-muted text-uppercase fw-semibold mb-1 small">Notificaciones
                            </h6>
                            <h4 class="fw-bold mb-0">5 Nuevas</h4>
                        </div>
                        <div class="p-3 bg-warning bg-opacity-10 text-warning rounded">
                            <i class="fas fa-bell fa-lg"></i>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="row g-4">
        <div class="col-12 col-md-8">
            <div class="card shadow border-top border-4 border-primary rounded-4">
                <div class="card-body">
                    <div class="d-flex align-items-center justify-content-between mb-3">
                        <h6 class="text-uppercase text-muted fw-bold small mb-0">Ejemplo de Funcionalidades
                        </h6>
                        <button type="button" class="btn btn-outline-primary btn-circle btn-circle-sm"
                            title="Agregar Usuario">
                            <i class="fas fa-user-plus"></i>
                        </button>
                    </div>
                    <h6 class="fw-semibold text-uppercase small text-muted mb-3">Botones Sólidos</h6>
                    <div class="d-flex flex-wrap gap-2 mb-4">
                        <button type="button" id="btnLoadinPer" class="btn btn-primary">1. Logo + Texto</button>
                        <button type="button" id="btnLoadinFa" class="btn btn-secondary">2. FontAwesome Glass</button>
                        <button type="button" id="btnLoadinProgreso" class="btn btn-success">3. Barra de Progreso</button>
                        <button type="button" id="btnLoadinCustom" class="btn btn-danger">4. Neón Custom CSS</button>
                        <button type="button" id="btnLoadinPagina" class="btn btn-warning">5. Pantalla Completa</button>
                    </div>

                    <h6 class="fw-semibold text-uppercase small text-muted mb-3">Botones Toast</h6>
                    <div class="d-flex flex-wrap gap-2 mb-4">
                        <button type="button" id="btnToastInfo" class="btn btn-primary">1. Toast info</button>
                        <button type="button" id="btnToastWarning" class="btn btn-secondary">2. Toast warning</button>
                        <button type="button" id="btnToastSuccess" class="btn btn-success">3. Toast success</button>
                        <button type="button" id="btnToastQuestion" class="btn btn-secondary">4. Toast question</button>
                        <button type="button" id="btnToastError" class="btn btn-danger">5. Toast error</button>
                    </div>
                </div>
            </div>
        </div>
        <div class="col-12 col-md-4">
            <div class="card shadow rounded-4 text-center overflow-hidden" id="loadEjem">
                <!-- Banner Header -->
                <div class="py-4 position-relative" style="background: linear-gradient(135deg, #701a75 0%, #4338ca 100%);">
                    <span class="badge bg-success position-absolute top-0 end-0 m-3">
                        <i class="fas fa-circle fa-xs me-1"></i>En Línea
                    </span>
                </div>
                <div class="card-body pt-0 px-4 pb-4">
                    <!-- Avatar superpuesto -->
                    <div class="position-relative d-inline-block" style="margin-top: -45px;">
                        <img src="assets/img/user/user-3.jpg" alt="Foto de Perfil"
                            class="rounded-circle border border-4 border-body shadow" width="90" height="90">
                    </div>

                    <h5 class="fw-bold mt-3 mb-0">Camila Torres</h5>
                    <p class="text-muted small mb-3">DevOps &amp; Seguridad Cloud</p>

                    <!-- Estadísticas del perfil -->
                    <div class="row g-0 py-3 my-2 border-top border-bottom rounded-3 bg-body-secondary bg-opacity-50">
                        <div class="col-4 border-end">
                            <h6 class="fw-bold mb-0">63</h6>
                            <small class="text-muted small">Deployments</small>
                        </div>
                        <div class="col-4 border-end">
                            <h6 class="fw-bold mb-0">3.8k</h6>
                            <small class="text-muted small">Seguidores</small>
                        </div>
                        <div class="col-4">
                            <h6 class="fw-bold mb-0">4.8</h6>
                            <small class="text-muted small">Rating</small>
                        </div>
                    </div>

                    <!-- Botones de Acción -->
                    <div class="d-flex gap-2 mt-3">
                        <button type="button" class="btn btn-primary flex-fill rounded-pill">
                            <i class="fas fa-user-plus me-1"></i>Seguir
                        </button>
                        <button type="button" class="btn btn-outline-secondary flex-fill rounded-pill">
                            <i class="fas fa-envelope me-1"></i>Mensaje
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </div>

</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="footer" runat="server">
    <script src="js/Inicio.js?v=<%= DateTime.Now.ToString("yyyyMMddHHmmss") %>" type="text/javascript"></script>
</asp:Content>
