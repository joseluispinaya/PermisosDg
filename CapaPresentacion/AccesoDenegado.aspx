<%@ Page Title="" Language="C#" MasterPageFile="~/PageMaster.Master" AutoEventWireup="true" CodeBehind="AccesoDenegado.aspx.cs" Inherits="CapaPresentacion.AccesoDenegado" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="body" runat="server">
    <div class="row justify-content-center">
        <div class="col-12 col-md-10 col-lg-8 col-xl-6">
            <div class="card shadow rounded-4 overflow-hidden">
                <div class="card-body p-4 p-md-5 text-center bg-body">
                    <img src="assets/img/dg-ag.png" alt="DG&AG" class="img-fluid mb-4" style="max-width: 180px;">

                    <h2 class="fw-bold mb-3">Acceso denegado</h2>
                    <p class="text-body mb-4">
                        No cuenta con los permisos necesarios para acceder a este módulo.
                        Si cree que se trata de un error, contacte al Responsable de Unidad.
                    </p>

                    <a href="Inicio.aspx" class="btn btn-primary px-4">
                        <i class="fas fa-home me-2"></i>Volver al inicio
                    </a>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="footer" runat="server">
</asp:Content>
