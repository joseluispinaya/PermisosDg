<%@ Page Title="" Language="C#" MasterPageFile="~/PageMaster.Master" AutoEventWireup="true" CodeBehind="Inicio.aspx.cs" Inherits="CapaPresentacion.Inicio" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="body" runat="server">
    <div class="row g-3">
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
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="footer" runat="server">
</asp:Content>
