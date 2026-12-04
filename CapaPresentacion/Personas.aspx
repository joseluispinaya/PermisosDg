<%@ Page Title="" Language="C#" MasterPageFile="~/PageMaster.Master" AutoEventWireup="true" CodeBehind="Personas.aspx.cs" Inherits="CapaPresentacion.Personas" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="assets/plugins/datatables.net-bs5/css/dataTables.bootstrap5.min.css" rel="stylesheet" />
    <link href="assets/plugins/datatables.net-responsive-bs5/css/responsive.bootstrap5.min.css" rel="stylesheet" />
    <link href="assets/plugins/flatpickr/flatpickr.min.css" rel="stylesheet" />
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="body" runat="server">
    <div class="row g-4">
        <div class="col-lg-3">
            <div class="card shadow rounded-4 text-center overflow-hidden">
                <div class="py-4 position-relative" style="background: linear-gradient(135deg, #1e3a8a 0%, #0d9488 100%);">
                    <span class="badge bg-success position-absolute top-0 end-0 m-3">
                        <i class="fas fa-circle fa-xs me-1"></i>En Línea
                    </span>
                </div>
                <div class="card-body pt-0 px-4 pb-4">
                    <div class="position-relative d-inline-block" style="margin-top: -45px;">
                        <img src="assets/img/dg-ag.png" alt="Logo"
                            class="rounded-circle border border-4 border-body shadow" width="90" height="90" style="background-color: #0d2033;">
                    </div>

                    <h5 class="fw-bold mt-3 mb-0">Gestion de Personas</h5>
                    <p class="text-muted small mb-3">Registro &amp; Listado</p>

                    <p class="text-muted small">
                        Panel para la gestión de personas progenitores, menores, garante y otros relacionados.
                    </p>

                    <div class="mt-3">
                        <button id="addPersonaBtn" type="button" class="btn btn-primary flex-fill rounded-pill">
                            <i class="fas fa-user-plus me-1"></i>Nuevo Registro
                        </button>
                    </div>
                </div>
            </div>
        </div>

        <div class="col-lg-9">
            <div class="card shadow border-top border-4 border-primary rounded-4">
                <div class="card-header bg-transparent border-bottom py-3">
                    <div class="d-flex align-items-center justify-content-between">
                        <h5 class="card-title fw-bold mb-0">
                            <i class="fas fa-table me-2 text-primary"></i>Lista de Personas
                        </h5>
                        <span class="badge bg-success">DG - AG</span>
                    </div>
                </div>
                <div class="card-body">
                    <div class="table-responsive">
                        <table class="table table-striped table-hover align-middle mb-0" id="tbData" style="width: 100%">
                            <thead>
                                <tr>
                                    <th>Nombre Persona</th>
                                    <th>Información</th>
                                    <th>Contacto / CI</th>
                                    <th>Acciones</th>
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
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="footer" runat="server">
    <script src="assets/plugins/datatables.net/js/jquery.dataTables.min.js"></script>
    <script src="assets/plugins/datatables.net-bs5/js/dataTables.bootstrap5.min.js"></script>
    <script src="assets/plugins/datatables.net-responsive/js/dataTables.responsive.min.js"></script>
    <script src="assets/plugins/datatables.net-responsive-bs5/js/responsive.bootstrap5.min.js"></script>
    <script src="assets/plugins/flatpickr/flatpickr.min.js"></script>
    <script src="assets/plugins/flatpickr/es.js"></script>
    <script src="js/Personas.js?v=<%= DateTime.Now.ToString("yyyyMMddHHmmss") %>" type="text/javascript"></script>
</asp:Content>
