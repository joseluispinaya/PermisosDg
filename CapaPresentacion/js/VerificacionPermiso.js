
$(document).ready(function () {
    const urlParams = new URLSearchParams(window.location.search);
    const codigoUrl = urlParams.get('codigo');

    if (codigoUrl && codigoUrl.trim() !== "") {
        $('#txtCodigoBuscar').val(codigoUrl.trim());
        verificarPermiso(codigoUrl.trim());
    }

    $('#btnVerificarCodigo').on('click', function () {
        const codigo = $('#txtCodigoBuscar').val().trim();
        if (!codigo) {
            alertaBasica('Atención', 'Ingrese un código de permiso para verificar.', 'warning');
            return;
        }
        verificarPermiso(codigo);
    });

    $('#txtCodigoBuscar').on('keypress', function (e) {
        if (e.which === 13) {
            e.preventDefault();
            $('#btnVerificarCodigo').trigger('click');
        }
    });
});

function verificarPermiso(codigo) {
    $.LoadingOverlay("show");

    $.ajax({
        type: "POST",
        url: "VerificacionPermiso.aspx/VerificarPermiso",
        data: JSON.stringify({ codigo: codigo }),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function (response) {
            $.LoadingOverlay("hide");
            const res = response.d;

            if (res && res.Estado && res.Data && res.Data.Cabecera) {
                renderizarPermisoPublico(res.Data);
            } else {
                mostrarNoEncontrado(res ? res.Mensaje : "El código no corresponde a ningún permiso registrado.");
            }
        },
        error: function (xhr, ajaxOptions, thrownError) {
            $.LoadingOverlay("hide");
            console.error(xhr.status + " \n" + xhr.responseText, "\n" + thrownError);
            mostrarNoEncontrado("No se pudo conectar con el servidor para verificar el documento.");
        }
    });
}

function renderizarPermisoPublico(data) {
    const cab = data.Cabecera;

    // 1. Banner de Estado (1 = Emitido/Vigente, 2 = Culminado, 3 = Anulado)
    const banner = $('#bannerEstado');
    const icono = $('#iconoEstado');

    banner.removeClass('status-vigente status-culminado status-anulado');
    icono.removeClass('fa-check-circle fa-clock fa-ban');

    if (cab.IdEstadoEfectivo === 1) {
        banner.addClass('status-vigente');
        icono.addClass('fa-check-circle');
        $('#lblEstadoPermiso').text('EMITIDO / VIGENTE');
    } else if (cab.IdEstadoEfectivo === 2) {
        banner.addClass('status-culminado');
        icono.addClass('fa-clock');
        $('#lblEstadoPermiso').text('CULMINADO (VENCIDO)');
    } else {
        banner.addClass('status-anulado');
        icono.addClass('fa-ban');
        $('#lblEstadoPermiso').text('ANULADO / SIN VALIDEZ');
    }

    // 2. Datos Generales
    $('#lblCodigoCorrelativo').text(cab.CodigoCorrelativo);
    $('#lblTipoPermiso').text(cab.TipoPermiso);
    $('#lblFechaVencimiento').text(cab.FechaVencimientoLocal);
    $('#lblOrigen').text(cab.Origen);
    $('#lblDestino').text(cab.Destino);
    $('#lblFechaViaje').text(cab.FechaViajeStr);
    $('#lblFechaEmision').text(cab.FechaEmisionLocal);
    $('#lblMotivoViaje').text(cab.MotivoViaje);
    $('#lblUsuarioEmisor').text(cab.UsuarioEmisor);

    if (cab.InstitucionSolicitante && cab.InstitucionSolicitante.trim() !== "") {
        $('#lblInstitucion').text(cab.InstitucionSolicitante);
        $('#divInstitucion').removeClass('d-none');
    } else {
        $('#divInstitucion').addClass('d-none');
    }

    // 3. Tabla de Participantes (una sola inserción al DOM)
    const tbody = $('#tbParticipantes tbody');
    if (data.Participantes && data.Participantes.length > 0) {
        let filasHTML = '';

        $.each(data.Participantes, function (i, p) {
            const badgeRol = p.IdRolParticipante === 1 ? 'text-bg-info' :
                p.IdRolParticipante === 2 ? 'text-bg-primary' :
                    p.IdRolParticipante === 5 ? 'text-bg-warning' : 'text-bg-secondary';

            filasHTML += `
                <tr>
                    <td>${p.NroCi}</td>
                    <td class="fw-semibold">${p.NombreCompleto}</td>
                    <td>${p.Edad}</td>
                    <td><span class="badge ${badgeRol}">${p.RolEnPermiso}</span></td>
                </tr>
            `;
        });

        tbody.html(filasHTML);
    } else {
        tbody.html('<tr><td colspan="4" class="text-center text-secondary">Sin participantes registrados.</td></tr>');
    }

    $('#divNoEncontrado').addClass('d-none');
    $('#divResultadoPermiso').removeClass('d-none');
}

function mostrarNoEncontrado(mensaje) {
    $('#divResultadoPermiso').addClass('d-none');
    $('#lblMensajeError').text(mensaje);
    $('#divNoEncontrado').removeClass('d-none');
}

// fin mostrar resultado de permiso