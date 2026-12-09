
let rangoConsultado = { inicio: "", fin: "" };

$(document).ready(function () {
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

    // Consulta automática del día actual al abrir la página
    consultarReporteGeneral();

    $('#btnBuscar').on('click', function () {
        consultarReporteGeneral();
    });

    // Evento delegado para el botón "Ver Detalle" de cada tarjeta dinámica
    $('#contenedorFuncionarios').on('click', '.btn-ver-detalle', function () {
        const idUsuario = parseInt($(this).data('id'), 10);
        const nombre = $(this).data('nombre');
        const rol = $(this).data('rol');

        $('#lblModalFuncionario').text(nombre);
        $('#lblModalRolPeriodo').text(`${rol} — Del ${rangoConsultado.inicio} al ${rangoConsultado.fin}`);
        $('#modalDetalleFuncionario').modal('show');

        cargarDetalleFuncionario(idUsuario);
    });
});

function consultarReporteGeneral() {
    const fechaInicio = $('#txtFechaInicio').val().trim();
    const fechaFin = $('#txtFechaFin').val().trim();

    if (!fechaInicio || !fechaFin) {
        alertaBasica('Atención', 'Debe seleccionar la fecha de inicio y la fecha fin.', 'warning');
        return;
    }

    $("#cargando").LoadingOverlay("show");

    $.ajax({
        type: "POST",
        url: "ReporteGeneral.aspx/ReporteGeneralFuncionarios",
        data: JSON.stringify({
            fechaInicio: fechaInicio,
            fechaFin: fechaFin
        }),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function (response) {
            $("#cargando").LoadingOverlay("hide");
            const res = response.d;

            if (res && res.Estado) {
                rangoConsultado = { inicio: fechaInicio, fin: fechaFin };
                $('#lblPeriodoConsultado').text(`Del ${fechaInicio} al ${fechaFin}`);
                renderizarTarjetas(res.Data || []);
            } else {
                alertaBasica('Atención', res ? res.Mensaje : 'No fue posible obtener el reporte.', res ? res.Valor : 'warning');
            }
        },
        error: function (xhr, ajaxOptions, thrownError) {
            $("#cargando").LoadingOverlay("hide");
            console.error(xhr.status + " \n" + xhr.responseText, "\n" + thrownError);
            alertaBasica('Error', 'Error de comunicación con el servidor.', 'error');
        }
    });
}

function renderizarTarjetas(lista) {
    const contenedor = $('#contenedorFuncionarios');

    const totalFuncionarios = lista.length;
    const totalPermisosGlobal = lista.reduce((acc, item) => acc + (item.TotalEmitidos || 0), 0);

    $('#lblTotalFuncionarios').text(totalFuncionarios);
    $('#lblTotalPermisosGlobal').text(totalPermisosGlobal);

    if (lista.length === 0) {
        contenedor.html(`
            <div class="col-12">
                <div class="card shadow-sm border-0 rounded-4">
                    <div class="card-body text-center py-5 text-body-secondary">
                        <i class="fas fa-folder-open fa-2x mb-2 opacity-50"></i>
                        <p class="mb-0 small">No se encontraron funcionarios con registros en el período seleccionado.</p>
                    </div>
                </div>
            </div>
        `);
        return;
    }

    let cardsHTML = '';

    $.each(lista, function (i, item) {
        const porcentaje = totalPermisosGlobal > 0
            ? ((item.TotalEmitidos * 100) / totalPermisosGlobal).toFixed(1)
            : '0.0';

        const esResponsable = (item.NombreRol || '').toLowerCase().includes('responsable');
        const badgeRol = esResponsable ? 'text-bg-warning' : 'text-bg-info';

        cardsHTML += `
            <div class="col-12 col-sm-6 col-xl-4">
                <div class="card shadow border-0 rounded-4 text-center overflow-hidden h-100">
                    <!-- Banner superior -->
                    <div class="card-profile-banner position-relative">
                        <span class="badge ${badgeRol} position-absolute top-0 end-0 m-2 rounded-pill px-2 py-1" style="font-size: 0.72rem;">
                            ${item.NombreRol}
                        </span>
                    </div>

                    <!-- Cuerpo de la tarjeta -->
                    <div class="card-body pt-0 px-4 pb-4 d-flex flex-column">
                        <!-- Avatar superpuesto -->
                        <div class="position-relative d-inline-block mx-auto" style="margin-top: -41px; z-index: 2;">
                            <img src="assets/img/dg-ag.png" alt="Logo DG&AG"
                                class="rounded-circle border border-4 border-body shadow card-profile-avatar" />
                        </div>

                        <h6 class="fw-bold mt-2 mb-0">${item.Funcionario}</h6>
                        <small class="text-body-secondary mb-3">${item.NombreRol}</small>

                        <!-- Recuadro de estadísticas -->
                        <div class="bg-body-tertiary border rounded-3 py-2 px-3 mb-3">
                            <div class="row g-0 align-items-center">
                                <div class="col-6 border-end">
                                    <div class="fw-bold fs-4 text-primary lh-1">${item.TotalEmitidos}</div>
                                    <div class="text-body-secondary mt-1" style="font-size: 0.75rem;">Emitidos</div>
                                </div>
                                <div class="col-6">
                                    <div class="fw-bold fs-4 text-success lh-1">${porcentaje}%</div>
                                    <div class="text-body-secondary mt-1" style="font-size: 0.75rem;">Participación</div>
                                </div>
                            </div>
                        </div>

                        <!-- Botón Ver Detalle -->
                        <div class="mt-auto">
                            <button type="button"
                                class="btn btn-primary btn-sm w-100 rounded-pill btn-ver-detalle"
                                data-id="${item.IdUsuario}"
                                data-nombre="${item.Funcionario}"
                                data-rol="${item.NombreRol}">
                                <i class="fas fa-eye me-1"></i>Ver Detalle por Tipo
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        `;
    });

    contenedor.html(cardsHTML);
}

function cargarDetalleFuncionario(idUsuario) {
    const tbody = $('#tbDetalleTipos tbody');
    $('#lblModalTotal').text('0');
    tbody.html('<tr><td colspan="2" class="text-center py-3 text-body-secondary">Cargando detalle...</td></tr>');
    $("#cargandoDetalle").LoadingOverlay("show");

    $.ajax({
        type: "POST",
        url: "ReporteGeneral.aspx/DetallePermisosPorFuncionario",
        data: JSON.stringify({
            idUsuario: idUsuario,
            fechaInicio: rangoConsultado.inicio,
            fechaFin: rangoConsultado.fin
        }),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function (response) {
            $("#cargandoDetalle").LoadingOverlay("hide");
            const res = response.d;

            if (res && res.Estado) {
                const lista = res.Data || [];
                const total = lista.length > 0 ? lista[0].TotalEmitidos : 0;

                $('#lblModalTotal').text(total);

                if (lista.length === 0) {
                    tbody.html('<tr><td colspan="2" class="text-center py-3 text-body-secondary">Sin datos registrados.</td></tr>');
                    return;
                }

                let filasHTML = '';
                $.each(lista, function (i, item) {
                    filasHTML += `
                        <tr>
                            <td>${item.TipoPermiso}</td>
                            <td class="text-center fw-bold text-primary">${item.TotalPorTipo}</td>
                        </tr>
                    `;
                });

                tbody.html(filasHTML);
            } else {
                tbody.html('<tr><td colspan="2" class="text-center py-3 text-danger">No se pudo cargar el detalle.</td></tr>');
                alertaBasica('Atención', res ? res.Mensaje : 'No fue posible obtener el detalle.', res ? res.Valor : 'warning');
            }
        },
        error: function (xhr, ajaxOptions, thrownError) {
            $("#cargandoDetalle").LoadingOverlay("hide");
            console.error(xhr.status + " \n" + xhr.responseText, "\n" + thrownError);
            tbody.html('<tr><td colspan="2" class="text-center py-3 text-danger">Error de comunicación con el servidor.</td></tr>');
        }
    });
}


// fin