
let personaActual = null;

$(document).ready(function () {
    inicializarSelect2Personas();

    // Contador de caracteres en el textarea del modal
    $('#txtDetalleAlerta').on('input', function () {
        $('#lblContadorChars').text($(this).val().length);
    });

    // Abrir modal según el estado actual de la persona
    $('#btnAbrirModalEstado').on('click', function () {
        if (!personaActual) return;

        const vaARestringir = personaActual.Estado === true; // Si está habilitado (true), pasará a restringido (false)

        $('#modalNombrePersona').text(`${personaActual.Nombres} ${personaActual.Apellidos}`);
        $('#modalCiPersona').text(personaActual.NroCi);
        $('#txtDetalleAlerta').val('');
        $('#lblContadorChars').text('0');

        if (vaARestringir) {
            $('#modalCambiarEstadoLabel').html('<i class="fas fa-ban text-danger me-2"></i>Registrar Restricción de Alerta');
            $('#modalAlertaInfo')
                .removeClass('alert-success')
                .addClass('alert-danger')
                .html('<i class="fas fa-info-circle me-1"></i>Al confirmar, se <strong>bloqueará</strong> la emisión de permisos de viaje para esta persona.');
            $('#btnConfirmarCambioEstado')
                .removeClass('btn-success')
                .addClass('btn-danger')
                .html('<i class="fas fa-ban me-1"></i>Confirmar Restricción');
        } else {
            $('#modalCambiarEstadoLabel').html('<i class="fas fa-check-circle text-success me-2"></i>Levantar Restricción');
            $('#modalAlertaInfo')
                .removeClass('alert-danger')
                .addClass('alert-success')
                .html('<i class="fas fa-info-circle me-1"></i>Al confirmar, la persona volverá a estar <strong>habilitada</strong> para tramitar permisos de viaje.');
            $('#btnConfirmarCambioEstado')
                .removeClass('btn-danger')
                .addClass('btn-success')
                .html('<i class="fas fa-check me-1"></i>Confirmar Habilitación');
        }

        $('#modalCambiarEstado').modal('show');
    });

    // Guardar cambio de estado
    $('#btnConfirmarCambioEstado').on('click', function () {
        if (!personaActual) return;

        const detalle = $('#txtDetalleAlerta').val().trim();
        if (!detalle) {
            Toast.fire({ icon: 'warning', title: 'Debe ingresar el motivo o justificación.' });
            $('#txtDetalleAlerta').focus();
            return;
        }

        const nuevoEstado = !personaActual.Estado;
        const $btn = $(this);
        $btn.prop('disabled', true);
        $('#modalCambiarEstado .modal-content').LoadingOverlay('show', { text: 'Guardando cambio...' });

        $.ajax({
            type: 'POST',
            url: 'AlertasPersona.aspx/CambiarEstadoPersona',
            contentType: 'application/json; charset=utf-8',
            dataType: 'json',
            data: JSON.stringify({
                idPersona: personaActual.IdPersona,
                estado: nuevoEstado,
                detalle: detalle
            })
        }).done(function (resp) {
            const res = resp.d || {};
            Toast.fire({
                icon: res.Valor || (res.Estado ? 'success' : 'warning'),
                title: res.Mensaje || 'Operación finalizada.'
            });

            if (res.Estado) {
                personaActual.Estado = nuevoEstado;
                renderizarResumenPersona(personaActual);
                $('#modalCambiarEstado').modal('hide');
                cargarHistorialAlertas(personaActual.IdPersona);
            }
        }).fail(function () {
            Toast.fire({ icon: 'error', title: 'Error de comunicación con el servidor.' });
        }).always(function () {
            $btn.prop('disabled', false);
            $('#modalCambiarEstado .modal-content').LoadingOverlay('hide');
        });
    });
});

function inicializarSelect2Personas() {
    $('#cboPersona').empty().select2({
        placeholder: 'Buscar por CI, nombre o apellido...',
        allowClear: true,
        width: '100%',
        language: 'es',
        minimumInputLength: 2,
        ajax: {
            type: 'POST',
            url: 'Permisos.aspx/FiltroPersonas',
            contentType: 'application/json; charset=utf-8',
            dataType: 'json',
            delay: 300,
            data: function (params) {
                return JSON.stringify({ busqueda: params.term || '' });
            },
            processResults: function (response) {
                const res = response.d;
                if (!res || !res.Estado || !res.Data) {
                    return { results: [] };
                }

                return {
                    results: res.Data.map(p => ({
                        id: p.IdPersona,
                        text: `${p.Apellidos} ${p.Nombres} (CI: ${p.NroCi})${p.Estado ? '' : ' [RESTRINGIDO]'}`,
                        dataCompleta: p
                    }))
                };
            },
            cache: false
        }
    });

    // Al seleccionar una persona
    $('#cboPersona').on('select2:select', function (e) {
        personaActual = e.params.data.dataCompleta;
        renderizarResumenPersona(personaActual);
        cargarHistorialAlertas(personaActual.IdPersona);
    });

    // Al limpiar la selección con la "X"
    $('#cboPersona').on('select2:clear', function () {
        personaActual = null;
        limpiarVista();
    });
}

function renderizarResumenPersona(p) {
    $('#lblNombrePersona').text(`${p.Nombres} ${p.Apellidos}`).attr('title', `${p.Nombres} ${p.Apellidos}`);
    $('#lblCiPersona').text(p.NroCi || '—');
    $('#lblSexoPersona').text(p.Sexo === 'F' ? 'Femenino' : (p.Sexo === 'M' ? 'Masculino' : '—'));
    $('#lblEdadPersona').text(p.Edad || 'No registrada');
    $('#lblCelularPersona').text(p.Celular || 'No registrado');

    const $badge = $('#badgeEstadoPersona');
    const $btn = $('#btnAbrirModalEstado');
    const $box = $('#boxEstadoPersona');

    $btn.prop('disabled', false);
    $box.removeClass('border-success border-danger');

    if (p.Estado) {
        $badge.removeClass('text-bg-secondary text-bg-danger').addClass('text-bg-success').html('<i class="fas fa-check-circle me-1"></i>Habilitado');
        $btn.removeClass('btn-outline-secondary btn-success').addClass('btn-danger').html('<i class="fas fa-ban me-1"></i>Registrar Restricción');
        $box.addClass('border-success');
    } else {
        $badge.removeClass('text-bg-secondary text-bg-success').addClass('text-bg-danger').html('<i class="fas fa-exclamation-triangle me-1"></i>Restringido');
        $btn.removeClass('btn-outline-secondary btn-danger').addClass('btn-success').html('<i class="fas fa-unlock me-1"></i>Levantar Restricción');
        $box.addClass('border-danger');
    }
}

function cargarHistorialAlertas(idPersona) {
    const $contenedor = $('#contenedorHistorialAlertas');
    $contenedor.LoadingOverlay('show', { text: 'Cargando historial...' });

    $.ajax({
        type: 'POST',
        url: 'AlertasPersona.aspx/ListarAlertasPorPersona',
        contentType: 'application/json; charset=utf-8',
        dataType: 'json',
        data: JSON.stringify({ idPersona: idPersona })
    }).done(function (resp) {
        const res = resp.d || {};
        if (!res.Estado) {
            Toast.fire({ icon: res.Valor || 'warning', title: res.Mensaje || 'No se pudo cargar el historial.' });
            return;
        }

        renderizarTarjetasAlertas(res.Data || []);
    }).fail(function () {
        Toast.fire({ icon: 'error', title: 'Error al consultar el historial de alertas.' });
    }).always(function () {
        $contenedor.LoadingOverlay('hide');
    });
}

function renderizarTarjetasAlertas(lista) {
    const $contenedor = $('#contenedorHistorialAlertas');
    const $contador = $('#lblTotalAlertas');

    $contador.removeClass('d-none').text(`${lista.length} ${lista.length === 1 ? 'registro' : 'registros'}`);

    if (lista.length === 0) {
        $contenedor.html(`
            <div class="col-12">
                <div class="text-center py-5 text-body-secondary border rounded-4 bg-body-tertiary">
                    <i class="fas fa-check-double fa-2x text-success mb-2"></i>
                    <p class="mb-0 fw-semibold">Esta persona no tiene alertas ni restricciones registradas.</p>
                </div>
            </div>
        `);
        return;
    }

    let html = '';
    lista.forEach(item => {
        const esHabilitado = item.EstadoAplicado === true;
        const bordeColor = esHabilitado ? 'border-success' : 'border-danger';
        const badgeClass = esHabilitado ? 'text-bg-success' : 'text-bg-danger';
        const icono = esHabilitado ? 'fa-unlock' : 'fa-ban';
        const detalleSeguro = $('<div>').text(item.Detalle || '').html();

        html += `
            <div class="col-12 col-sm-6 col-lg-4 col-xl-3">
                <div class="card alerta-card shadow-sm border-top border-4 ${bordeColor} h-100">
                    <div class="card-body p-3 d-flex flex-column">
                        <div class="d-flex align-items-center justify-content-between gap-2 mb-2">
                            <span class="badge rounded-pill ${badgeClass}">
                                <i class="fas ${icono} me-1"></i>${item.EstadoTexto}
                            </span>
                            <small class="text-body-secondary" style="font-size: 0.72rem;">
                                <i class="far fa-clock me-1"></i>${item.FechaHoraTexto}
                            </small>
                        </div>

                        <p class="small mb-3 flex-grow-1" style="white-space: pre-line;">${detalleSeguro}</p>

                        <div class="pt-2 border-top d-flex align-items-center gap-2 text-body-secondary" style="font-size: 0.75rem;">
                            <i class="fas fa-user-tie text-primary"></i>
                            <span class="text-truncate" title="${item.Usuario}">${item.Usuario}</span>
                        </div>
                    </div>
                </div>
            </div>
        `;
    });

    $contenedor.html(html);
}

function limpiarVista() {
    $('#lblNombrePersona').text('Sin seleccionar').removeAttr('title');
    $('#lblCiPersona, #lblSexoPersona, #lblEdadPersona, #lblCelularPersona').text('—');
    $('#badgeEstadoPersona').removeClass('text-bg-success text-bg-danger').addClass('text-bg-secondary').text('Sin selección');
    $('#btnAbrirModalEstado').prop('disabled', true).removeClass('btn-danger btn-success').addClass('btn-outline-secondary').html('<i class="fas fa-ban me-1"></i>Gestionar Alerta');
    $('#boxEstadoPersona').removeClass('border-success border-danger');
    $('#lblTotalAlertas').addClass('d-none');

    $('#contenedorHistorialAlertas').html(`
        <div class="col-12">
            <div class="text-center py-5 text-body-secondary">
                <i class="fas fa-user-shield fa-3x mb-3 opacity-50"></i>
                <p class="mb-0 fw-semibold">Busque y seleccione una persona para ver su historial de alertas.</p>
                <small>Las restricciones registradas aquí bloquearán la emisión de permisos en oficina, terminal y aeropuerto.</small>
            </div>
        </div>
    `);
}

// fin del script de gestión de alertas