
let tablaData;
let idEditar = 0;
let pickerFecha = null;

$(document).ready(function () {

    flatpickr("#txtFecha", {
        dateFormat: "d/m/Y", // Formato de fecha día/mes/año como se maneja en bolivia
        defaultDate: "today",
        maxDate: "today",
        allowInput: false, // Mejor false para forzar a usar el calendario
        locale: "es"
    });

    // pickerFecha = flatpickr("#txtFecha", {
    //     dateFormat: "d/m/Y",
    //     defaultDate: "today",
    //     maxDate: "today",
    //     allowInput: false,
    //     locale: "es"
    // });

    listaPersonas(); // Inicializar la tabla de personas al cargar la página
});

function listaPersonas() {

    tablaData = $("#tbData").DataTable({
        responsive: true,
        serverSide: true,
        processing: true,
        ajax: {
            url: "Personas.aspx/ListarPersonasPaginado",
            type: "POST",
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            data: function (d) {

                // podriamos guardar el draw actual en una variable global
                // para poder leerlo después en el dataFilter
                // window.currentDraw = d.draw;

                var parametros = {
                    omitir: d.start,               // Cuántos registros saltar (Página actual)
                    tamanoPagina: d.length,        // Cuántos registros mostrar (Ej: 10, 25, 50)
                    buscar: d.search.value || ""   // Lo que el usuario escribió en la caja de búsqueda
                };
                return JSON.stringify(parametros);
            },
            dataFilter: function (data) {
                var json = JSON.parse(data);
                var respuesta = json.d || {};

                if (!respuesta.Estado) {
                    Toast.fire({ icon: respuesta.Valor || "warning", title: respuesta.Mensaje || "No fue posible listar personas." });
                }

                var lista = respuesta.Data || [];
                var totalFiltrados = lista.length > 0 ? (lista[0].TotalFiltrados || 0) : 0;
                var totalRegistros = lista.length > 0 ? (lista[0].TotalRegistros || 0) : 0;

                return JSON.stringify({
                    data: lista,
                    recordsTotal: totalRegistros,
                    recordsFiltered: totalFiltrados
                });
            }
        },
        columns: [
            {
                data: null,
                render: function (data) {
                    var esMasculino = data.Sexo === "M";
                    var avatarClass = esMasculino ? "bg-primary-subtle text-primary" : "bg-danger-subtle text-danger";
                    var icono = esMasculino ? "fa-mars" : "fa-venus";

                    return `
                        <div class="d-flex align-items-center gap-2">
                            <span class="d-inline-flex align-items-center justify-content-center rounded-circle ${avatarClass}" style="width:36px;height:36px;">
                                <i class="fas ${icono}"></i>
                            </span>
                            <div>
                                <div class="fw-semibold">${data.Nombres} ${data.Apellidos}</div>
                                <small>${data.Direccion || "Sin dirección"}</small>
                            </div>
                        </div>`;
                }
            },
            {
                data: null,
                render: function (data) {
                    var sexoTexto = data.Sexo === "M" ? "Masculino" : "Femenino";
                    var edad = data.Edad || "";

                    return `
                        <div class="d-flex flex-column">
                            <span><i class="fas fa-venus-mars me-1"></i>${sexoTexto}</span>
                            <span><i class="fas fa-cake-candles me-1"></i>${edad}</span>
                        </div>`;
                }
            },
            {
                data: null,
                render: function (data) {
                    return `
                        <div class="d-flex flex-column">
                            <span><i class="fas fa-id-card me-1"></i>${data.NroCi}</span>
                            <span><i class="fas fa-mobile-alt me-1"></i>${data.Celular || "Sin celular"}</span>
                        </div>`;
                }
            },
            {
                data: null,
                orderable: false,
                searchable: false,
                className: "text-center",
                render: function () {
                    return '<button type="button" class="btn btn-outline-primary btn-sm rounded-pill btn-editar"><i class="fas fa-pen me-1"></i>Editar</button>';
                }
            }
        ],
        order: [], // mantiene el orden del procedimiento almacenado
        language: {
            url: "https://cdn.datatables.net/plug-ins/3.1.5/i18n/es-ES.json"
        }
    });
}

// EVENTO: ABRIR MODAL PARA NUEVO REGISTRO
$("#addPersonaBtn").on("click", function () {
    idEditar = 0;
    $("#modalPersonaLabel").html('<i class="fas fa-user-plus me-2"></i>Registrar Persona');
    limpiarFormulario();

    document.querySelector("#txtFecha")._flatpickr.setDate("today");
    // if (pickerFecha) {
    //     pickerFecha.setDate(new Date(), true);
    // }

    $("#modalPersona").modal("show");
});

// EVENTO: ABRIR MODAL PARA EDITAR
$('#tbData tbody').on('click', '.btn-editar', function () {
    let fila = $(this).closest('tr');
    if (fila.hasClass('child')) { fila = fila.prev(); }
    let data = tablaData.row(fila).data();

    idEditar = data.IdPersona;
    $("#modalPersonaLabel").html('<i class="fas fa-user-edit me-2"></i>Editar Persona');

    $("#txtNroCi").val(data.NroCi || "");
    $("#txtNombres").val(data.Nombres || "");
    $("#txtApellidos").val(data.Apellidos || "");
    $("#cboSexo").val(data.Sexo || "");
    $("#txtCelular").val(data.Celular || "");
    $("#txtDireccion").val(data.Direccion || "");

    $("#txtFecha").val(data.FechaNacimientoStr || "");

    // if (pickerFecha) {
    //     pickerFecha.setDate(data.FechaNacimientoStr, true, "d/m/Y");
    // } else {
    //     $("#txtFecha").val(data.FechaNacimientoStr || "");
    // }

    $("#modalPersona").modal("show");
});

// EVENTO: GUARDAR
$("#btnGuardarCambios").on("click", function () {
    const campos = $("#modalPersona").find(".model").serializeArray();
    const camposObligatorios = campos.filter(function (item) {
        var $control = $("#modalPersona").find("[name='" + item.name + "']");
        return $control.data("obligatorio") === 1;
    });
    const vacios = camposObligatorios.filter(function (item) {
        return !item.value || item.value.trim() === "";
    });
    if (vacios.length > 0) {
        const nombreCampo = vacios[0].name;
        Toast.fire({ icon: "warning", title: `Debe completar el campo: ${nombreCampo}` });
        $("#modalPersona").find("[name='" + nombreCampo + "']").focus();
        return;
    }

    let fechaNacimientoStr = $("#txtFecha").val().trim();
    const partes = fechaNacimientoStr.split("/");
    if (partes.length !== 3) {
        Toast.fire({ icon: "warning", title: "La fecha de nacimiento no es válida." });
        return;
    }

    const fechaNacimiento = new Date(parseInt(partes[2], 10), parseInt(partes[1], 10) - 1, parseInt(partes[0], 10));
    const hoy = new Date();
    hoy.setHours(0, 0, 0, 0);
    if (fechaNacimiento > hoy) {
        Toast.fire({ icon: "warning", title: "La fecha de nacimiento no puede ser mayor a hoy." });
        return;
    }

    $("#btnGuardarCambios").prop("disabled", true);

    const objeto = {
        IdPersona: idEditar,
        NroCi: $("#txtNroCi").val().trim(),
        Nombres: $("#txtNombres").val().trim(),
        Apellidos: $("#txtApellidos").val().trim(),
        Sexo: $("#cboSexo").val(),
        FechaNacimientoStr: fechaNacimientoStr,
        Celular: $("#txtCelular").val().trim(),
        Direccion: $("#txtDireccion").val().trim()
    };

    $("#modalPersona").find("div.modal-content").LoadingOverlay("show");

    $.ajax({
        url: "Personas.aspx/GuardarOrEditPersona",
        type: "POST",
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        data: JSON.stringify({ objeto: objeto })
    }).done(function (resp) {
        resp = resp.d || {};
        Toast.fire({ icon: resp.Valor || "info", title: resp.Mensaje || "Proceso finalizado." });

        if (resp.Estado) {
            $("#modalPersona").modal("hide");
            if (tablaData) {
                tablaData.ajax.reload(null, false);
            }
        }
    }).fail(function () {
        Toast.fire({ icon: "error", title: "Ocurrió un error al guardar la persona." });
    }).always(function () {
        $("#btnGuardarCambios").prop("disabled", false);
        $("#modalPersona").find("div.modal-content").LoadingOverlay("hide");
    });

});

function limpiarFormulario() {
    const $modal = $("#modalPersona");
    $modal.find(".model").val("");
    $("#cboSexo").val("");
}
// fin del script de gestión de personas