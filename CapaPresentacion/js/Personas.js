
let tablaData;
let idEditar = 0;

$(document).ready(function () {
    // Inicializar Flatpickr
    flatpickr("#txtFecha", {
        dateFormat: "d/m/Y", // Formato de fecha día/mes/año como se maneja en bolivia
        defaultDate: "today",
        allowInput: false, // Mejor false para forzar a usar el calendario
        locale: "es"
    });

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
            }
        },
        columns: [
            // 1. COLUMNA PERSONA (Avatar + Nombres y Apellidos)
            // Seleccionar color/ícono de avatar según el sexo ('M' o 'F')

            // 2. COLUMNA SEXO Y LA EDAD DE LA PERSONA CON ICONOS DEBERÍA MOSTRARSE UNA DEBAJO DE LA OTRA

            // 3. COLUMNA NRO CI Y CELULAR MOSTRARSE UNA DEBAJO DE LA OTRA

            // 4. COLUMNA OPCION EDITAR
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
    // Flatpickr tiene un método nativo para resetear a hoy
});

// EVENTO: ABRIR MODAL PARA EDITAR
$('#tbData tbody').on('click', '.btn-editar', function () {
    let fila = $(this).closest('tr');
    if (fila.hasClass('child')) { fila = fila.prev(); }
    let data = tablaData.row(fila).data();

    idEditar = data.IdPersona;

    // para editar, respecto a la fecha de nacimiento, se usara de DtoPersonaListadoPaginado FechaNacimientoStr
    $("#txtFecha").val(data.FechaNacimientoStr);
});

// EVENTO: GUARDAR
$("#btnGuardarCambios").on("click", function () {

    // validar los inputs agregando a class model
    // const inputs = $("input.model").serializeArray();
    // const inputs_sin_valor = inputs.filter((item) => item.value.trim() === "");
    // if (inputs_sin_valor.length > 0) {
    //     const nombreCampo = inputs_sin_valor[0].name;
    //     const mensaje = `Debe completar el campo: "${nombreCampo}"`;
    //     Toast.fire({ icon: 'warning', title: mensaje });
    //      $(`input[name="${nombreCampo}"]`).focus();
    //     return;
    // }

    let fechaNacimientoStr = $("#txtFecha").val().trim();
    // VALIDACIÓN LÓGICA DE FECHA DE NACIMIENTO NO PUEDE SER MAYOR A HOY

    // $('#btnGuardarCambios').prop('disabled', true);

    // Armar el objeto DtoGuardarPersona
    const objeto = {
        IdPersona: idEditar,
        FechaNacimientoStr: fechaNacimientoStr, // nueva propiedad agregada a DtoGuardarPersona
        // las demás propiedades del DtoGuardarPersona se deben agregar aquí según sea necesario
    };
    // $("#modalPersona").find("div.modal-content").LoadingOverlay("show");
    // solicitud AJAX para guardar la persona

});
// fin del script de gestión de personas