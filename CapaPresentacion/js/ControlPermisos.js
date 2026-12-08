
let tablaData;

const VISTA_BUSQUEDA = {
    busquedaFecha: () => {
        $('#txtFechaInicio').val('');
        $('#txtFechaFin').val('');
        $('#txtFiltro').val('');

        $('.busqueda-fecha').show();
        $('.busqueda-filtro').hide();
    },
    busquedaFiltro: () => {
        $('#txtFechaInicio').val('');
        $('#txtFechaFin').val('');
        $('#txtFiltro').val('');

        $('.busqueda-fecha').hide();
        $('.busqueda-filtro').show();
    }
};

$(document).ready(function () {
    VISTA_BUSQUEDA.busquedaFecha();

    flatpickr("#txtFechaInicio", {
        dateFormat: "d/m/Y",
        defaultDate: "today",
        allowInput: false,
        locale: "es"
    });

    flatpickr("#txtFechaFin", {
        dateFormat: "d/m/Y",
        defaultDate: "today",
        allowInput: false,
        locale: "es"
    });

    inicializarTabla();
    cargarEstadosPermiso();

    $('#cboBuscarPor').on('change', function () {
        if ($(this).val() === 'fecha') {
            VISTA_BUSQUEDA.busquedaFecha();
            document.querySelector("#txtFechaInicio")._flatpickr.setDate("today");
            document.querySelector("#txtFechaFin")._flatpickr.setDate("today");
        } else {
            VISTA_BUSQUEDA.busquedaFiltro();
        }
        // Limpiar tabla al cambiar modo de búsqueda
        tablaData.clear().draw();
    });

    $('#btnBuscar').on('click', function () {
        buscarPermisos();
    });

    // $('#txtFiltro').on('keypress', function (e) {
    //     if (e.which === 13) {
    //         e.preventDefault();
    //         buscarPermisos();
    //     }
    // });
});

function cargarEstadosPermiso() {
    const cbo = $("#cboEstadoPermiso");
    cbo.html('<option value="0">Cargando...</option>');

    $.ajax({
        url: "Buscador.aspx/ListaEstadosPermiso",
        type: "POST",
        data: "{}",
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function (response) {
            const res = response.d;
            if (res && res.Estado) {
                let opcionesHTML = '<option value="0">Todos los estados</option>';
                $.each(res.Data, function (i, item) {
                    opcionesHTML += `<option value="${item.IdEstadoPermiso}">${item.Nombre}</option>`;
                });
                cbo.html(opcionesHTML);
            } else {
                cbo.html('<option value="0">Error al cargar</option>');
            }
        },
        error: function (xhr, ajaxOptions, thrownError) {
            console.error(xhr.status + " \n" + xhr.responseText, "\n" + thrownError);
            cbo.html('<option value="0">Error de conexión</option>');
        }
    });
}

function inicializarTabla() {
    tablaData = $('#tbData').DataTable({
        responsive: true,
        ordering: false,
        pageLength: 10,
        language: {
            url: "assets/plugins/datatables.net/es-ES.json",
            emptyTable: "No se encontraron registros con los filtros seleccionados.",
            zeroRecords: "No se encontraron coincidencias."
        },
        columns: [
            // Columna 1: Código + Tipo de Permiso
            {
                data: null,
                render: function (data, type, row) {
                    return `
                        <div class="fw-bold text-primary">${row.CodigoCorrelativo}</div>
                        <div class="small text-body-secondary">${row.TipoPermiso}</div>
                    `;
                }
            },
            // Columna 2: Nombre del Menor + Estado
            {
                data: null,
                render: function (data, type, row) {
                    const badgeEstado = row.IdEstadoEfectivo === 1 ? 'text-bg-success' :
                        row.IdEstadoEfectivo === 2 ? 'text-bg-secondary' : 'text-bg-danger';
                    return `
                        <div class="fw-semibold">${row.NombreMenor}</div>
                        <span class="badge ${badgeEstado} mt-1">${row.EstadoPermiso}</span>
                    `;
                }
            },
            // Columna 3: Funcionario + Fecha Emitido
            {
                data: null,
                render: function (data, type, row) {
                    return `
                        <div><i class="fas fa-user-tie text-body-secondary me-1"></i>${row.UsuarioEmisor}</div>
                        <div class="small text-body-secondary"><i class="far fa-clock me-1"></i>${row.FechaEmisionLocal}</div>
                    `;
                }
            },
            // Columna 4: 3 Botones de Acción
            {
                data: null,
                className: "text-center text-nowrap",
                render: function (data, type, row) {
                    const disabledAnular = row.IdEstadoEfectivo !== 1 ? 'disabled' : '';
                    const tituloAnular = row.IdEstadoEfectivo !== 1 ? 'Solo se pueden anular permisos emitidos/vigentes' : 'Anular Permiso';

                    return `
                        <div class="d-inline-flex gap-1">
                            <button type="button" class="btn btn-outline-primary btn-circle btn-circle-sm btn-detalle" title="Ver Detalle / PDF">
                                <i class="fas fa-file-pdf"></i>
                            </button>
                            <button type="button" class="btn btn-outline-info btn-circle btn-circle-sm btn-auditar" title="Ver Historial de Auditoría">
                                <i class="fas fa-history"></i>
                            </button>
                            <button type="button" class="btn btn-outline-danger btn-circle btn-circle-sm btn-anular" title="${tituloAnular}" ${disabledAnular}>
                                <i class="fas fa-ban"></i>
                            </button>
                        </div>
                    `;
                }
            }
        ]
    });
}

function buscarPermisos() {
    const tipoBusqueda = $('#cboBuscarPor').val();
    const fechaInicio = $('#txtFechaInicio').val().trim();
    const fechaFin = $('#txtFechaFin').val().trim();
    const filtro = $('#txtFiltro').val().trim();
    const idEstadoPermiso = parseInt($('#cboEstadoPermiso').val(), 10) || 0;

    if (tipoBusqueda === 'fecha' && (!fechaInicio || !fechaFin)) {
        alertaBasica('Atención', 'Debe seleccionar la fecha de inicio y la fecha fin.', 'warning');
        return;
    }

    if (tipoBusqueda === 'filtro' && filtro.length < 2) {
        alertaBasica('Atención', 'Ingrese al menos 2 caracteres (Código, CI o Nombre).', 'warning');
        return;
    }

    $("#cargando").LoadingOverlay("show");

    $.ajax({
        type: "POST",
        url: "Buscador.aspx/BuscarPermisos",
        data: JSON.stringify({
            tipoBusqueda: tipoBusqueda,
            fechaInicio: fechaInicio,
            fechaFin: fechaFin,
            filtro: filtro,
            idEstadoPermiso: idEstadoPermiso
        }),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function (response) {
            $("#cargando").LoadingOverlay("hide");
            const res = response.d;

            if (res && res.Estado) {
                tablaData.clear().rows.add(res.Data || []).draw();
            } else {
                alertaBasica('Atención', res ? res.Mensaje : 'No fue posible realizar la búsqueda.', res ? res.Valor : 'warning');
            }
        },
        error: function () {
            $("#cargando").LoadingOverlay("hide");
            alertaBasica('Error', 'Error de comunicación con el servidor.', 'error');
        }
    });
}

// =========================================================
// EVENTOS DE LOS BOTONES DE ACCIÓN
// =========================================================

// 1. VER DETALLE / PDF (Abre en nueva pestaña)
$('#tbData tbody').on('click', '.btn-detalle', function () {
    let fila = $(this).closest('tr');
    if (fila.hasClass('child')) { fila = fila.prev(); }
    let data = tablaData.row(fila).data();

    //window.open(`FormularioPermiso.aspx?idPermiso=${data.IdPermiso}`, '_blank');
    window.location.href = `FormularioPermiso.aspx?idPermiso=${data.IdPermiso}`;
});

// 2. ABRIR MODAL DE AUDITORÍA
$('#tbData tbody').on('click', '.btn-auditar', function () {
    let fila = $(this).closest('tr');
    if (fila.hasClass('child')) { fila = fila.prev(); }
    let data = tablaData.row(fila).data();

    $('#lblModalCodigo').text(data.CodigoCorrelativo);
    $("#modalAuditar").modal("show");

    cargarAuditoriaPermiso(data.IdPermiso);
});

// 3. ANULAR PERMISO CON SWEETALERT2 (Motivo obligatorio)
$('#tbData tbody').on('click', '.btn-anular', function () {
    let fila = $(this).closest('tr');
    if (fila.hasClass('child')) { fila = fila.prev(); }
    let data = tablaData.row(fila).data();

    Swal.fire({
        title: `¿Anular permiso ${data.CodigoCorrelativo}?`,
        html: `<p class="small mb-2">Menor: <strong>${data.NombreMenor}</strong></p>`,
        icon: 'warning',
        input: 'textarea',
        inputLabel: 'Motivo de la anulación (Obligatorio)',
        inputPlaceholder: 'Ej: Error en datos del acompañante / Viaje suspendido...',
        showCancelButton: true,
        confirmButtonColor: '#dc3545',
        cancelButtonColor: '#6c757d',
        confirmButtonText: '<i class="fas fa-ban me-1"></i>Sí, Anular',
        cancelButtonText: 'Cancelar',
        inputValidator: (value) => {
            if (!value || value.trim().length < 5) {
                return 'Debe ingresar un motivo válido (mínimo 5 caracteres).';
            }
        }
    }).then((result) => {
        if (result.isConfirmed) {
            anularPermiso(data.IdPermiso, result.value.trim());
        }
    });
});

// =========================================================
// FUNCIONES AJAX: AUDITORÍA Y ANULACIÓN
// =========================================================

function cargarAuditoriaPermiso(idPermiso) {
    const tbody = $('#tbAuditoria tbody');
    tbody.html('<tr><td colspan="3" class="text-center py-3 text-body-secondary">Cargando historial...</td></tr>');
    $("#cargandoAuditoria").LoadingOverlay("show");

    $.ajax({
        type: "POST",
        url: "ControlPermisos.aspx/ListarAuditoriaPorPermiso",
        data: JSON.stringify({ idPermiso: idPermiso }),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function (response) {
            $("#cargandoAuditoria").LoadingOverlay("hide");
            const res = response.d;

            if (res && res.Estado) {
                const lista = res.Data || [];

                if (lista.length === 0) {
                    tbody.html('<tr><td colspan="3" class="text-center py-3 text-body-secondary">No existen registros de auditoría para este permiso.</td></tr>');
                    return;
                }

                let filasHTML = '';
                $.each(lista, function (i, item) {
                    const accionUpper = (item.Accion || '').toUpperCase();
                    const badgeAccion = accionUpper === 'ANULACION' ? 'text-bg-danger' :
                        accionUpper === 'IMPRESION' ? 'text-bg-info' :
                            accionUpper === 'EMISION' ? 'text-bg-success' : 'text-bg-secondary';

                    filasHTML += `
                        <tr>
                            <td class="text-nowrap">
                                <div class="text-body-secondary mb-1">
                                    <i class="far fa-clock me-1"></i>${item.FechaHoraLocal}
                                </div>
                                <span class="badge ${badgeAccion}" style="font-size: 0.7rem;">${item.Accion}</span>
                            </td>
                            <td>
                                <div class="fw-semibold">${item.Usuario}</div>
                                <div class="text-body-secondary" style="font-size: 0.72rem;">${item.NombreRol}</div>
                            </td>
                            <td>${item.Detalle || '<span class="text-body-secondary">-</span>'}</td>
                        </tr>
                    `;
                });

                tbody.html(filasHTML);
            } else {
                tbody.html('<tr><td colspan="3" class="text-center py-3 text-danger">No se pudo cargar el historial.</td></tr>');
                alertaBasica('Atención', res ? res.Mensaje : 'No fue posible obtener la auditoría.', res ? res.Valor : 'warning');
            }
        },
        error: function (xhr, ajaxOptions, thrownError) {
            $("#cargandoAuditoria").LoadingOverlay("hide");
            console.error(xhr.status + " \n" + xhr.responseText, "\n" + thrownError);
            tbody.html('<tr><td colspan="3" class="text-center py-3 text-danger">Error de comunicación con el servidor.</td></tr>');
        }
    });
}

function anularPermiso(idPermiso, motivo) {
    $("#cargando").LoadingOverlay("show");

    $.ajax({
        type: "POST",
        url: "ControlPermisos.aspx/AnularPermiso",
        data: JSON.stringify({
            idPermiso: idPermiso,
            motivo: motivo
        }),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function (response) {
            $("#cargando").LoadingOverlay("hide");
            const res = response.d;

            if (res && res.Estado) {
                alertaBasica('Permiso Anulado', res.Mensaje, 'success');
                // Recargamos la tabla para reflejar el nuevo estado "Anulado" y deshabilitar el botón
                buscarPermisos();
            } else {
                alertaBasica('Atención', res ? res.Mensaje : 'No fue posible anular el permiso.', res ? res.Valor : 'warning');
            }
        },
        error: function (xhr, ajaxOptions, thrownError) {
            $("#cargando").LoadingOverlay("hide");
            console.error(xhr.status + " \n" + xhr.responseText, "\n" + thrownError);
            alertaBasica('Error', 'Ocurrió un error de comunicación con el servidor.', 'error');
        }
    });
}

// fin del script de búsqueda de permisos