<%@ Page Title="" Language="C#" MasterPageFile="~/PageMaster.Master" AutoEventWireup="true" CodeBehind="Usuarios.aspx.cs" Inherits="CapaPresentacion.Usuarios" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link href="assets/plugins/datatables.net-bs5/css/dataTables.bootstrap5.min.css" rel="stylesheet" />
    <link href="assets/plugins/datatables.net-responsive-bs5/css/responsive.bootstrap5.min.css" rel="stylesheet" />
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="body" runat="server">
    <div class="row">
        <div class="col-12">
            <div class="card shadow border-top border-4 border-primary rounded-4">
                <div class="card-body">
                    <div class="d-flex align-items-center justify-content-between mb-3">
                        <h6 class="text-uppercase text-muted fw-bold small mb-0">Registro de Usuarios
                        </h6>
                        <button type="button" id="addUserBtn" class="btn btn-outline-primary btn-circle btn-circle-sm"
                            title="Agregar Usuario">
                            <i class="fas fa-user-plus"></i>
                        </button>
                    </div>
                    <h6 class="fw-semibold text-uppercase small text-muted mb-2">
                        <i class="fas fa-table me-2 text-primary"></i>Listado de Usuarios
                    </h6>

                    <div class="table-responsive">
                        <table class="table table-striped table-hover align-middle mb-0" id="tbData" style="width: 100%">
                            <thead>
                                <tr>
                                    <th>Nombre Usuarios</th>
                                    <th>Rol</th>
                                    <th>Correo</th>
                                    <th>Nro Cedula</th>
                                    <th>Estado</th>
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

    <!-- INICIO DEL MODAL PARA NUEVO / EDITAR USUARIO -->
    <div class="modal fade" id="modalUsuario" tabindex="-1" aria-labelledby="modalStandardLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title fw-bold" id="modalStandardLabel">
                        <i class="fas fa-info-circle text-primary me-2"></i>Modal Usuario
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body">
                    <p class="mb-0">
                        Para este modal es para el registro y edicion de usuarios no se debe usar la etiqueta form 
                    </p>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cerrar</button>
                    <button type="button" id="btnGuardarCambios" class="btn btn-primary">Guardar Cambios</button>
                </div>
            </div>
        </div>
    </div>
    <!-- FIN DEL MODAL -->
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="footer" runat="server">
    <script src="assets/plugins/datatables.net/js/jquery.dataTables.min.js"></script>
    <script src="assets/plugins/datatables.net-bs5/js/dataTables.bootstrap5.min.js"></script>
    <script src="assets/plugins/datatables.net-responsive/js/dataTables.responsive.min.js"></script>
    <script src="assets/plugins/datatables.net-responsive-bs5/js/responsive.bootstrap5.min.js"></script>
    <script src="js/Usuarios.js?v=<%= DateTime.Now.ToString("yyyyMMddHHmmss") %>" type="text/javascript"></script>
</asp:Content>
