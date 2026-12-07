<%@ Page Title="" Language="C#" MasterPageFile="~/PageMaster.Master" AutoEventWireup="true" CodeBehind="Buscador.aspx.cs" Inherits="CapaPresentacion.Buscador" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <%--<link href="assets/plugins/datatables.net-bs5/css/dataTables.bootstrap5.min.css" rel="stylesheet" />
    <link href="assets/plugins/datatables.net-responsive-bs5/css/responsive.bootstrap5.min.css" rel="stylesheet" />--%>
    <link href="assets/plugins/flatpickr/flatpickr.min.css" rel="stylesheet" />
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="body" runat="server">
    <div class="row g-3 align-items-end mb-3">

        <!-- si en cboBuscarPor seleccionan fechas el input filtro debe ocultarse y mostrar input de fechas -->
        <div class="col-md-3">
            <label for="cboBuscarPor" class="form-label fw-semibold small">Buscar por</label>
            <select class="form-select" id="cboBuscarPor">
                <option value="fecha">Fechas</option>
                <option value="filtro">Palabra Clave</option>
            </select>
        </div>

        <!-- agrupar dos inputs en uno solo para txtFechaInicio y txtFechaFin -->
        <div class="col-md-4 busqueda-fecha">
            <label for="txtFechaInicio" class="form-label fw-semibold small">Rango de Fechas</label>
            <div class="input-group">
                <span class="input-group-text"><i class="fas fa-calendar-day text-muted"></i></span>
                <input type="text" class="form-control" id="txtFechaInicio" autocomplete="off" readonly>
                <span class="input-group-text">a</span>
                <input type="text" class="form-control" id="txtFechaFin" autocomplete="off" readonly>
            </div>
        </div>


        <!-- Input para buscar por palabra clave como codigo de permiso, Nro ci o nombre -->
        <div class="col-md-4 busqueda-filtro">
            <label for="txtFiltro" class="form-label fw-semibold small">Buscar por palabra clave</label>
            <input type="text" class="form-control" id="txtFiltro" placeholder="Ej. Código, Nro CI o Nombre">
        </div>

        <div class="col-md-3">
            <label for="cboEstadoPermiso" class="form-label fw-semibold small">Estado Permiso</label>
            <select class="form-select" id="cboEstadoPermiso">
            </select>
        </div>

        <!-- Botón alineado al final de la fila -->
        <div class="col-md-2">
            <button id="btnBuscar" type="button"
                class="btn btn-primary w-100 d-inline-flex align-items-center justify-content-center gap-2">
                <i class="fas fa-filter"></i>
                <span>Aplicar Filtros</span>
            </button>
        </div>
    </div>

    <div class="row">
        <div class="col-12">
            <div class="card shadow border-top border-4 border-primary rounded-4">
                <div class="card-body">

                    <h6 class="text-uppercase fw-bold small text-primary mb-2">
                        <i class="fas fa-filter me-1"></i>Resultados de la Búsqueda
                    </h6>

                    <div class="table-responsive">
                        <table class="table table-striped table-hover align-middle mb-0" id="tbData" style="width: 100%; font-size: 13px;">
                            <thead>
                                <tr>
                                    <th>Código</th>
                                    <th>Tipo Permiso</th>
                                    <th>Nombre del Menor</th>
                                    <th>Estado</th>
                                    <th>Funcionario</th>
                                    <th>Fecha Emitido</th>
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
    <%--<script src="assets/plugins/datatables.net/js/jquery.dataTables.min.js"></script>
    <script src="assets/plugins/datatables.net-bs5/js/dataTables.bootstrap5.min.js"></script>
    <script src="assets/plugins/datatables.net-responsive/js/dataTables.responsive.min.js"></script>
    <script src="assets/plugins/datatables.net-responsive-bs5/js/responsive.bootstrap5.min.js"></script>--%>
    <script src="assets/plugins/flatpickr/flatpickr.min.js"></script>
    <script src="assets/plugins/flatpickr/es.js"></script>
    <script src="js/Buscador.js?v=<%= DateTime.Now.ToString("yyyyMMddHHmmss") %>" type="text/javascript"></script>
</asp:Content>
