
const VISTA_BUSQUEDA = {
    busquedaFecha: () => {
        $('#txtFechaInicio').val('');
        $('#txtFechaFin').val('');
        $('#txtFiltro').val('');
        $('#tbData tbody').html('<tr><td colspan="7" class="text-center py-3 text-body-secondary">Ingrese los filtros y presione "Aplicar Filtros" para ver los resultados.</td></tr>');

        $('.busqueda-fecha').show();
        $('.busqueda-filtro').hide();
    },
    busquedaFiltro: () => {
        $('#txtFechaInicio').val('');
        $('#txtFechaFin').val('');
        $('#txtFiltro').val('');
        $('#tbData tbody').html('<tr><td colspan="7" class="text-center py-3 text-body-secondary">Ingrese los filtros y presione "Aplicar Filtros" para ver los resultados.</td></tr>');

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

    cargarEstadosPermiso();

    $('#cboBuscarPor').on('change', function () {
        if ($(this).val() === 'fecha') {
            VISTA_BUSQUEDA.busquedaFecha();
            document.querySelector("#txtFechaInicio")._flatpickr.setDate("today");
            document.querySelector("#txtFechaFin")._flatpickr.setDate("today");
        } else {
            VISTA_BUSQUEDA.busquedaFiltro();
        }
    });

    $('#btnBuscar').on('click', function () {
        buscarPermisos();
    });

    // Permitir buscar con Enter en el campo de palabra clave
    $('#txtFiltro').on('keypress', function (e) {
        if (e.which === 13) {
            e.preventDefault();
            buscarPermisos();
        }
    });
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
    // Limpiar resultados anteriores si no se cumplen las condiciones de búsqueda
    $('#tbData tbody').html('<tr><td colspan="7" class="text-center py-3 text-body-secondary">Buscando permisos...</td></tr>');

    //$.LoadingOverlay("show");
    $.LoadingOverlay("show", { text: "Buscando permisos..." });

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
            $.LoadingOverlay("hide");
            const res = response.d;

            if (res && res.Estado) {
                renderizarResultados(res.Data);
            } else {
                alertaBasica('Atención', res ? res.Mensaje : 'No fue posible realizar la búsqueda.', res ? res.Valor : 'warning');
            }
        },
        error: function () {
            $.LoadingOverlay("hide");
            alertaBasica('Error', 'Error de comunicación con el servidor.', 'error');
        }
    });
}

function renderizarResultados(lista) {
    const tbody = $('#tbData tbody');

    if (!lista || lista.length === 0) {
        tbody.html('<tr><td colspan="7" class="text-center py-3 text-body-secondary">No se encontraron permisos con los filtros seleccionados.</td></tr>');
        return;
    }

    let filasHTML = '';

    $.each(lista, function (i, item) {
        const badgeEstado = item.IdEstadoEfectivo === 1 ? 'text-bg-success' :
            item.IdEstadoEfectivo === 2 ? 'text-bg-secondary' : 'text-bg-danger';

        filasHTML += `
            <tr>
                <td class="fw-bold text-primary">${item.CodigoCorrelativo}</td>
                <td>${item.TipoPermiso}</td>
                <td class="fw-semibold">${item.NombreMenor}</td>
                <td><span class="badge ${badgeEstado}">${item.EstadoPermiso}</span></td>
                <td>${item.UsuarioEmisor}</td>
                <td>${item.FechaEmisionLocal}</td>
                <td>
                    <a href="FormularioPermiso.aspx?idPermiso=${item.IdPermiso}&esNuevo=false"
                       class="btn btn-sm btn-outline-primary rounded-pill px-3 d-inline-flex align-items-center gap-1"
                       title="Ver y Reimprimir Permiso">
                        <i class="fas fa-print"></i>
                        <span>Ver / PDF</span>
                    </a>
                </td>
            </tr>
        `;
    });

    tbody.html(filasHTML);
}

// fin del script de vista de búsqueda