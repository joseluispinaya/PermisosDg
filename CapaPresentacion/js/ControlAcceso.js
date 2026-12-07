
let tablaData;

$(document).ready(function () {
    // 1. Inicializar Flatpickr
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

    // 2. Inicializar DataTable vacío
    inicializarTabla();

    // 3. Cargar combo de usuarios y consulta inicial del día
    cargarUsuarios();
    listarControlAcceso();

    // 4. Eventos de botones
    $('#btnBuscar').on('click', function () {
        listarControlAcceso();
    });

    $('#btnLimpiar').on('click', function () {
        $('#cboUsuario').val('0');
        document.querySelector("#txtFechaInicio")._flatpickr.setDate("today");
        document.querySelector("#txtFechaFin")._flatpickr.setDate("today");
        listarControlAcceso();
    });
});

function inicializarTabla() {
    tablaData = $('#tbData').DataTable({
        responsive: true,
        ordering: false, // Respetamos el ORDER BY FechaHoraAcceso DESC de SQL
        pageLength: 10,
        language: {
            url: "https://cdn.datatables.net/plug-ins/3.1.5/i18n/es-ES.json", // Ajusta si usas texto inline
            emptyTable: "No se encontraron registros de acceso con los filtros seleccionados.",
            zeroRecords: "No se encontraron coincidencias."
        },
        columns: [
            { data: "Usuario", className: "fw-semibold" },
            { data: "NombreRol" },
            { data: "FechaHoraLocal" },
            { data: "DireccionIP" },
            {
                data: "Exitoso",
                className: "text-center",
                render: function (data) {
                    return data
                        ? '<span class="badge text-bg-success"><i class="fas fa-check me-1"></i>Exitoso</span>'
                        : '<span class="badge text-bg-danger"><i class="fas fa-times me-1"></i>Fallido</span>';
                }
            }
        ]
    });
}

function cargarUsuarios() {
    const cbo = $("#cboUsuario");
    cbo.html('<option value="0">Cargando...</option>');

    $.ajax({
        url: "Usuarios.aspx/ListaUsuarios",
        type: "POST",
        data: "{}",
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function (response) {
            const res = response.d;
            if (res && res.Estado) {
                let opcionesHTML = '<option value="0">Todos los usuarios</option>';

                $.each(res.Data, function (i, item) {
                    opcionesHTML += `<option value="${item.IdUsuario}">${item.Nombres} ${item.Apellidos}</option>`;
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

function listarControlAcceso() {
    const idUsuario = parseInt($('#cboUsuario').val(), 10) || 0;
    const fechaInicio = $('#txtFechaInicio').val().trim();
    const fechaFin = $('#txtFechaFin').val().trim();

    $.LoadingOverlay("show");

    $.ajax({
        url: "ControlAcceso.aspx/ListarControlAcceso",
        type: "POST",
        data: JSON.stringify({
            fechaInicio: fechaInicio,
            fechaFin: fechaFin,
            idUsuario: idUsuario
        }),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function (response) {
            $.LoadingOverlay("hide");
            const res = response.d;

            if (res && res.Estado) {
                const lista = res.Data || [];

                // Actualizar DataTable
                tablaData.clear().rows.add(lista).draw();

                // Actualizar contadores de la tarjeta Resumen
                const total = lista.length;
                const exitosos = lista.filter(x => x.Exitoso).length;
                const fallidos = total - exitosos;

                $('#lblTotalAccesos').text(total);
                $('#lblAccesosExitosos').text(exitosos);
                $('#lblAccesosFallidos').text(fallidos);
            } else {
                alertaBasica('Atención', res ? res.Mensaje : 'No fue posible cargar el historial.', res ? res.Valor : 'warning');
            }
        },
        error: function (xhr, ajaxOptions, thrownError) {
            $.LoadingOverlay("hide");
            console.error(xhr.status + " \n" + xhr.responseText, "\n" + thrownError);
            alertaBasica('Error', 'Ocurrió un error de comunicación con el servidor.', 'error');
        }
    });
}

// fin listarControlAcceso