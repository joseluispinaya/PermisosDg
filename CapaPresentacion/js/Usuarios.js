
let tablaData;

// variable si es 0 registro nuevo, si es diferente de 0 indica que se está editando un registro existente
let idEditar = 0;

$(document).ready(function () {
    // cargar roles al iniciar la página y funcion de lista de usuarios
});

function listaUsuarios() {
    // Llamada AJAX al WebMethod 
}

// Crear funcion para cargar roles
function cargarRoles() {
    // Aquí iría la lógica para cargar los roles desde el servidor o una fuente de datos
}

// EVENTO: ABRIR MODAL PARA NUEVO REGISTRO
$("#addUserBtn").on("click", function () {
    idEditar = 0;

    // Mostramos la etiqueta informativa de que la contraseña será el NroCi
    $("#modalUsuario").modal("show");
});

// EVENTO: ABRIR MODAL PARA EDITAR
$('#tbData tbody').on('click', '.btn-editar', function () {
    let fila = $(this).closest('tr');
    if (fila.hasClass('child')) { fila = fila.prev(); }
    let data = tablaData.row(fila).data();

    idEditar = data.IdUsuario;

    // Ocultamos la etiqueta de contraseña por defecto porque es edición

    $("#modalUsuario").modal("show");
});

// fin de la configuración de usuarios