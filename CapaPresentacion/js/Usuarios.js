
let tablaData;

// variable si es 0 registro nuevo, si es diferente de 0 indica que se está editando un registro existente
let idEditar = 0;

$(document).ready(function () {
    cargarRoles();
    listaUsuarios();
});

function limpiarFormularioModal() {
    $("#txtNombres").val("");
    $("#txtApellidos").val("");
    $("#txtNroCi").val("");
    $("#txtCorreo").val("");
    $("#cboRol").val("0");
    $("#chkActivo").prop("checked", true);
}

function listaUsuarios() {
    if (tablaData) {
        tablaData.ajax.reload(null, false);
        return;
    }

    tablaData = $("#tbData").DataTable({
        responsive: true,
        processing: true,
        ajax: {
            url: "Usuarios.aspx/ListaUsuarios",
            type: "POST",
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            data: function () {
                return "{}";
            },
            dataSrc: function (json) {
                if (!json || !json.d) {
                    Toast.fire({ icon: 'error', title: 'Respuesta inválida del servidor.' });
                    return [];
                }

                if (!json.d.Estado) {
                    Toast.fire({ icon: json.d.Valor || 'warning', title: json.d.Mensaje || 'No se pudo listar usuarios.' });
                    return [];
                }

                return json.d.Data || [];
            },
            error: function () {
                Toast.fire({ icon: 'error', title: 'Error al cargar el listado de usuarios.' });
            }
        },
        columns: [
            {
                data: null,
                render: function (data) {
                    return `${data.Nombres} ${data.Apellidos}`;
                }
            },
            { data: "NombreRol" },
            { data: "Correo" },
            { data: "NroCi" },
            {
                data: "Activo",
                className: "text-center",
                render: function (data) {
                    return data
                        ? '<span class="badge bg-success">Activo</span>'
                        : '<span class="badge bg-danger">Inactivo</span>';
                }
            },
            {
                data: null,
                orderable: false,
                searchable: false,
                className: "text-center",
                render: function () {
                    return '<button type="button" class="btn btn-outline-primary btn-sm btn-editar" title="Editar usuario"><i class="fas fa-pen"></i></button>';
                }
            }
        ],
        language: {
            url: "https://cdn.datatables.net/plug-ins/3.1.5/i18n/es-ES.json"
        }
    });
}

// Crear funcion para cargar roles
function cargarRoles() {
    $.ajax({
        type: "POST",
        url: "Usuarios.aspx/ListaRoles",
        data: "{}",
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function (response) {
            if (!response || !response.d) {
                Toast.fire({ icon: 'error', title: 'No se pudo cargar la lista de roles.' });
                return;
            }

            if (!response.d.Estado) {
                Toast.fire({ icon: response.d.Valor || 'warning', title: response.d.Mensaje || 'No se pudo cargar la lista de roles.' });
                return;
            }

            const roles = response.d.Data || [];
            const $cboRol = $("#cboRol");
            $cboRol.empty();
            $cboRol.append('<option value="0">Seleccione un rol</option>');

            $.each(roles, function (_, item) {
                $cboRol.append(`<option value="${item.IdRol}">${item.NombreRol}</option>`);
            });
        },
        error: function () {
            Toast.fire({ icon: 'error', title: 'Error de comunicación al cargar roles.' });
        }
    });
}

// EVENTO: ABRIR MODAL PARA NUEVO REGISTRO
$("#addUserBtn").on("click", function () {
    idEditar = 0;
    limpiarFormularioModal();
    $("#modalUsuarioLabel").html('<i class="fas fa-user-plus text-primary me-2"></i>Registrar Usuario');

    // Mostramos la etiqueta informativa de que la contraseña será el NroCi
    $("#lblPasswordInfo").removeClass("d-none");
    $("#modalUsuario").modal("show");
});

// EVENTO: ABRIR MODAL PARA EDITAR
$('#tbData tbody').on('click', '.btn-editar', function () {
    let fila = $(this).closest('tr');
    if (fila.hasClass('child')) { fila = fila.prev(); }
    let data = tablaData.row(fila).data();

    idEditar = data.IdUsuario;
    $("#txtNombres").val(data.Nombres);
    $("#txtApellidos").val(data.Apellidos);
    $("#txtNroCi").val(data.NroCi);
    $("#txtCorreo").val(data.Correo);
    $("#cboRol").val(String(data.IdRol));
    $("#chkActivo").prop("checked", data.Activo);
    $("#modalUsuarioLabel").html('<i class="fas fa-user-edit text-primary me-2"></i>Editar Usuario');

    // Ocultamos la etiqueta de contraseña por defecto porque es edición
    $("#lblPasswordInfo").addClass("d-none");

    $("#modalUsuario").modal("show");
});

// EVENTO: GUARDAR USUARIO
$("#btnGuardarCambios").on("click", function () {
    const nombres = $("#txtNombres").val().trim();
    const apellidos = $("#txtApellidos").val().trim();
    const nroCi = $("#txtNroCi").val().trim();
    const correo = $("#txtCorreo").val().trim();
    const idRol = parseInt($("#cboRol").val() || "0");
    const activo = $("#chkActivo").is(":checked");

    if (idRol <= 0 || nombres === "" || apellidos === "" || nroCi === "" || correo === "") {
        Toast.fire({ icon: 'warning', title: 'Complete todos los campos obligatorios.' });
        return;
    }

    $('#btnGuardarCambios').prop('disabled', true);

    const objeto = {
        IdUsuario: idEditar,
        IdRol: idRol,
        Nombres: nombres,
        Apellidos: apellidos,
        NroCi: nroCi,
        Correo: correo,
        Activo: activo
    };

    $("#modalUsuario").find("div.modal-content").LoadingOverlay("show");

    // Llamada AJAX al WebMethod 
    $.ajax({
        type: "POST",
        url: "Usuarios.aspx/GuardarOrEditUsuario",
        data: JSON.stringify({ objeto: objeto }),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function (response) {
            $("#modalUsuario").find("div.modal-content").LoadingOverlay("hide");

            Toast.fire({ icon: response.d.Estado ? 'success' : 'warning', title: response.d.Mensaje });

            if (response.d.Estado) {
                $("#modalUsuario").modal("hide");
                if (tablaData) {
                    tablaData.ajax.reload(null, false);
                }
                idEditar = 0;
            }
        },
        error: function (xhr) {
            console.log(xhr.responseText);
            $("#modalUsuario").find("div.modal-content").LoadingOverlay("hide");
            Toast.fire({ icon: 'error', title: "Error de comunicación con el servidor." });
        },
        complete: function () {
            $('#btnGuardarCambios').prop('disabled', false);
        }
    });
});

$("#modalUsuario").on("hidden.bs.modal", function () {
    limpiarFormularioModal();
    idEditar = 0;
    $("#modalUsuarioLabel").html('<i class="fas fa-user-plus text-primary me-2"></i>Registrar Usuario');
    $("#lblPasswordInfo").removeClass("d-none");
});

// fin de la configuración de usuarios