
$(document).ready(function () {

    // =========================================================
    // 1. INICIALIZACIÓN DE PLUGINS Y VARIABLES
    // =========================================================
    // const fpFechaViaje = flatpickr("#txtFechaViaje", {
    //     dateFormat: "d/m/Y",
    //     defaultDate: "today",
    //     allowInput: false,
    //     locale: "es"
    // });

    flatpickr("#txtFechaViaje", {
        dateFormat: "d/m/Y",
        defaultDate: "today",
        minDate: "today",
        allowInput: false,
        locale: "es"
    });

    let currentStep = 1;
    const totalSteps = $('.wizard-step').length;
    let listaParticipantes = [];

    // =========================================================
    // 2. CARGA DE CATÁLOGOS DESDE WEBMETHODS
    // =========================================================
    function cargarTiposPermiso() {
        $.ajax({
            type: "POST",
            url: "Permisos.aspx/ListaTiposPermiso",
            data: "{}",
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                const res = response.d;
                const cbo = $('#cboTipoPermiso');
                cbo.empty();

                if (res.Estado && res.Data.length > 0) {
                    res.Data.forEach(item => {
                        cbo.append(`<option value="${item.IdTipoPermiso}">${item.Nombre}</option>`);
                    });
                    // Disparamos el change para cargar los requisitos del primer caso
                    cbo.trigger('change');
                }
            }
        });
    }

    function cargarRolesParticipante() {
        $.ajax({
            type: "POST",
            url: "Permisos.aspx/ListaRolesParticipante",
            data: "{}",
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                const res = response.d;
                const cbo = $('#cboRolParticipante');
                cbo.empty();

                if (res.Estado && res.Data.length > 0) {
                    res.Data.forEach(item => {
                        cbo.append(`<option value="${item.IdRolParticipante}">${item.Nombre}</option>`);
                    });
                }
            }
        });
    }

    function cargarTiposExcepcion() {
        $.ajax({
            type: "POST",
            url: "Permisos.aspx/ListaTiposExcepcion",
            data: "{}",
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                const res = response.d;
                const cbo = $('#cboTipoExcepcion');
                cbo.empty();

                if (res.Estado && res.Data.length > 0) {
                    res.Data.forEach(item => {
                        cbo.append(`<option value="${item.IdTipoExcepcion}">${item.Nombre}</option>`);
                    });
                }
            }
        });
    }

    function cargarRequisitosPorTipo(idTipoPermiso) {
        const tbody = $('#tbRequisitos tbody');
        tbody.html('<tr><td colspan="3" class="text-center py-3">Cargando requisitos...</td></tr>');

        $.ajax({
            type: "POST",
            url: "Permisos.aspx/ListaRequisitosPorTipoPermiso",
            data: JSON.stringify({ idTipoPermiso: idTipoPermiso }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                const res = response.d;
                tbody.empty();

                if (res.Estado && res.Data.length > 0) {
                    res.Data.forEach(req => {
                        const badgeCopias = req.CantidadFotocopias > 0
                            ? `<span class="badge bg-secondary ms-1">${req.CantidadFotocopias} fotocopia(s)</span>`
                            : '';

                        const colOriginal = req.RequiereOriginal
                            ? `<input type="checkbox" class="form-check-input chk-original" />`
                            : `<span class="badge bg-secondary">N/A</span>`;

                        const colFotocopia = req.CantidadFotocopias > 0
                            ? `<input type="checkbox" class="form-check-input chk-fotocopia" />`
                            : `<span class="badge bg-secondary">N/A</span>`;

                        tbody.append(`
                            <tr data-idrequisito="${req.IdRequisito}"
                                data-obligatorio="${req.EsObligatorio}"
                                data-reqoriginal="${req.RequiereOriginal}"
                                data-reqcopias="${req.CantidadFotocopias}">
                                <td>${req.Nombre} ${badgeCopias}</td>
                                <td class="text-center">${colOriginal}</td>
                                <td class="text-center">${colFotocopia}</td>
                            </tr>
                        `);
                    });
                } else {
                    tbody.html('<tr><td colspan="3" class="text-center py-3">No se encontraron requisitos configurados.</td></tr>');
                }
            }
        });
    }

    // =========================================================
    // 3. SELECT2 CON AJAX PARA BUSCAR PERSONAS
    // =========================================================
    $('#cboPersona').empty().select2({
        placeholder: "Buscar por CI, nombre o apellido...",
        allowClear: true,
        width: '100%',
        language: "es",
        minimumInputLength: 2,
        ajax: {
            type: "POST",
            url: "Permisos.aspx/FiltroPersonas",
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            delay: 300,
            data: function (params) {
                return JSON.stringify({ busqueda: params.term || "" });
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
                        nroCi: p.NroCi,
                        nombreCompleto: `${p.Nombres} ${p.Apellidos}`,
                        estado: p.Estado,
                        motivoAlerta: p.MotivoAlerta || "Sin detalle especificado."
                    }))
                };
            },
            cache: false
        }
    });

    // =========================================================
    // 4. NAVEGACIÓN Y VALIDACIÓN DEL WIZARD
    // =========================================================
    function updateWizard(step) {
        currentStep = step;

        $('.wizard-step').addClass('d-none');
        $(`.wizard-step[data-step="${currentStep}"]`).removeClass('d-none');

        $('#wizardNav .nav-link').each(function () {
            const linkStep = parseInt($(this).data('step'), 10);
            $(this).removeClass('active completed disabled');

            if (linkStep < currentStep) {
                $(this).addClass('completed');
            } else if (linkStep === currentStep) {
                $(this).addClass('active');
            } else {
                $(this).addClass('disabled');
            }
        });

        $('#btnPrev').prop('disabled', currentStep === 1);

        if (currentStep === totalSteps) {
            $('#btnNext').addClass('d-none');
            $('#btnFinish').removeClass('d-none');
            actualizarResumenFinal();
        } else {
            $('#btnNext').removeClass('d-none');
            $('#btnFinish').addClass('d-none');
        }
    }

    function validarPasoActual(step) {
        const idTipoPermiso = parseInt($('#cboTipoPermiso').val(), 10);

        if (step === 1) {
            if (!idTipoPermiso) {
                alertaBasica('Atención', 'Debe seleccionar el tipo de permiso.', 'warning');
                return false;
            }
            if ($('#txtMotivoViaje').val().trim() === '') {
                alertaBasica('Atención', 'Debe ingresar el motivo del viaje.', 'warning');
                return false;
            }
            if ($('#txtDestino').val().trim() === '') {
                alertaBasica('Atención', 'Debe ingresar el destino del viaje.', 'warning');
                return false;
            }
            if ($('#txtFechaViaje').val().trim() === '') {
                alertaBasica('Atención', 'Debe seleccionar la fecha de viaje.', 'warning');
                return false;
            }
            if (idTipoPermiso === 4 && $('#txtInstitucion').val().trim() === '') {
                alertaBasica('Atención', 'Para delegaciones debe ingresar la institución solicitante.', 'warning');
                return false;
            }
        }

        if (step === 2) {
            if (listaParticipantes.length === 0) {
                alertaBasica('Atención', 'Debe agregar los participantes del permiso.', 'warning');
                return false;
            }

            const menores = listaParticipantes.filter(p => p.IdRolParticipante === 1).length;
            const progenitoresFirmados = listaParticipantes.filter(p => p.IdRolParticipante === 2 && p.FirmoPresencialmente).length;
            const acompanantesFirmados = listaParticipantes.filter(p => p.IdRolParticipante === 3 && p.FirmoPresencialmente).length;
            const delegados = listaParticipantes.filter(p => p.IdRolParticipante === 4).length;

            if (menores < 1) {
                alertaBasica('Atención', 'Debe agregar al menos un Menor (NNA) al permiso.', 'warning');
                return false;
            }

            // Casos 1, 2 y 3 requieren al menos 1 progenitor (el 2do se valida en Paso 3 según si hay excepción)
            if ((idTipoPermiso === 1 || idTipoPermiso === 2 || idTipoPermiso === 3) && progenitoresFirmados < 1) {
                alertaBasica('Progenitor requerido', 'Debe agregar al menos un Progenitor con firma presencial.', 'warning');
                return false;
            }

            // Caso 3: Con Tercera Persona
            if (idTipoPermiso === 3 && acompanantesFirmados < 1) {
                alertaBasica('Acompañante requerido', 'Para el Caso 3 debe agregar al menos un Acompañante con firma presencial.', 'warning');
                return false;
            }

            // Caso 4: Delegación
            if (idTipoPermiso === 4 && delegados < 1) {
                alertaBasica('Delegado requerido', 'Para el Caso 4 (Delegación) debe agregar al menos un Delegado o responsable del grupo.', 'warning');
                return false;
            }
        }

        if (step === 3) {
            const tieneExcepcion = $('#chkTieneExcepcion').is(':checked');

            if (!tieneExcepcion) {
                // Sin excepción, los Casos 1, 2 y 3 exigen ambos progenitores con firma presencial
                if (idTipoPermiso === 1 || idTipoPermiso === 2 || idTipoPermiso === 3) {
                    const progenitoresFirmados = listaParticipantes.filter(p => p.IdRolParticipante === 2 && p.FirmoPresencialmente).length;
                    if (progenitoresFirmados < 2) {
                        alertaBasica(
                            'Falta un progenitor',
                            'Este caso requiere la firma presencial de ambos progenitores (2). Si falta uno, active la casilla de excepción.',
                            'warning'
                        );
                        return false;
                    }
                }
            } else {
                const idExcepcion = parseInt($('#cboTipoExcepcion').val(), 10);
                const detalle = $('#txtDetalleRespaldo').val().trim();

                if (detalle === '') {
                    alertaBasica('Atención', 'Debe ingresar el detalle o número del documento de respaldo.', 'warning');
                    return false;
                }
                if (idExcepcion === 5) {
                    const garantesFirmados = listaParticipantes.filter(p => p.IdRolParticipante === 5 && p.FirmoPresencialmente).length;
                    if (garantesFirmados < 2) {
                        alertaBasica('Garantes requeridos', 'Por abandono de progenitor debe registrar al menos 2 Garantes con firma presencial en el Paso 2.', 'warning');
                        return false;
                    }
                }
            }
        }

        if (step === 4) {
            const filasRequisitos = $('#tbRequisitos tbody tr[data-idrequisito]');
            if (filasRequisitos.length === 0) {
                alertaBasica('Atención', 'No hay requisitos cargados para verificar.', 'warning');
                return false;
            }

            let faltanRequisitos = false;
            filasRequisitos.each(function () {
                const esObligatorio = $(this).data('obligatorio') === true || $(this).data('obligatorio') === 'true';
                const reqOriginal = $(this).data('reqoriginal') === true || $(this).data('reqoriginal') === 'true';
                const reqCopias = parseInt($(this).data('reqcopias'), 10) > 0;

                if (esObligatorio) {
                    const origOk = !reqOriginal || $(this).find('.chk-original').is(':checked');
                    const copOk = !reqCopias || $(this).find('.chk-fotocopia').is(':checked');
                    if (!origOk || !copOk) {
                        faltanRequisitos = true;
                    }
                }
            });

            if (faltanRequisitos) {
                alertaBasica('Requisitos incompletos', 'Debe verificar todos los originales y fotocopias obligatorias antes de continuar.', 'warning');
                return false;
            }
        }

        return true;
    }

    $('#btnNext').on('click', function () {
        if (!validarPasoActual(currentStep)) return;
        if (currentStep < totalSteps) {
            updateWizard(currentStep + 1);
        }
    });

    $('#btnPrev').on('click', function () {
        if (currentStep > 1) {
            updateWizard(currentStep - 1);
        }
    });

    $('#wizardNav .nav-link').on('click', function (e) {
        e.preventDefault();
        if (!$(this).hasClass('disabled')) {
            updateWizard(parseInt($(this).data('step'), 10));
        }
    });

    // =========================================================
    // 5. EVENTOS DINÁMICOS DE LOS PASOS
    // =========================================================
    $('#cboTipoPermiso').on('change', function () {
        const idTipo = parseInt($(this).val(), 10);
        const esDelegacion = idTipo === 4;

        $('#divInstitucion').toggleClass('d-none', !esDelegacion);
        if (!esDelegacion) $('#txtInstitucion').val('');

        if (idTipo > 0) {
            cargarRequisitosPorTipo(idTipo);
        }
    });

    $('#chkTieneExcepcion').on('change', function () {
        const activo = $(this).is(':checked');
        $('#divExcepcionContenido').toggleClass('d-none', !activo);
        if (!activo) {
            $('#txtDetalleRespaldo').val('');
            $('#alertaGarantes').addClass('d-none');
        } else {
            $('#cboTipoExcepcion').trigger('change');
        }
    });

    $('#cboTipoExcepcion').on('change', function () {
        $('#alertaGarantes').toggleClass('d-none', $(this).val() !== '5');
    });

    // =========================================================
    // 6. TABLA DE PARTICIPANTES (AGREGAR / ELIMINAR)
    // =========================================================
    function renderizarTablaParticipantes() {
        const tbody = $('#tbParticipantes tbody');
        tbody.empty();

        if (listaParticipantes.length === 0) {
            tbody.append('<tr><td colspan="5" class="text-center py-3">No hay participantes agregados aún.</td></tr>');
        } else {
            listaParticipantes.forEach((p, index) => {
                const badgeRol = p.IdRolParticipante === 1 ? 'bg-info text-dark' :
                    p.IdRolParticipante === 2 ? 'bg-primary' :
                        p.IdRolParticipante === 5 ? 'bg-warning text-dark' : 'bg-secondary';

                const firmaHtml = p.FirmoPresencialmente
                    ? '<span class="badge bg-success"><i class="fas fa-check me-1"></i>Sí</span>'
                    : '<span class="badge bg-secondary">No</span>';

                tbody.append(`
                    <tr>
                        <td>${p.NroCi}</td>
                        <td class="fw-semibold">${p.NombreCompleto}</td>
                        <td><span class="badge ${badgeRol}">${p.RolNombre}</span></td>
                        <td class="text-center">${firmaHtml}</td>
                        <td class="text-center">
                            <button type="button" class="btn btn-sm btn-outline-danger btn-quitar" data-index="${index}">
                                <i class="fas fa-trash-alt"></i>
                            </button>
                        </td>
                    </tr>
                `);
            });
        }

        $('#badgeTotalParticipantes').text(`${listaParticipantes.length} registros`);
    }

    $('#btnAgregarParticipante').on('click', function () {
        const seleccion = $('#cboPersona').select2('data');
        if (!seleccion || seleccion.length === 0 || !seleccion[0].id) {
            alertaBasica('Atención', 'Busque y seleccione una persona primero.', 'warning');
            return;
        }

        const persona = seleccion[0];
        const idPersona = parseInt(persona.id, 10);

        // 1. Validar si la persona tiene restricción activa (Estado = 0 / false)
        if (persona.estado === false) {
            const motivoSeguro = $('<div>').text(persona.motivoAlerta).html();

            Swal.fire({
                icon: 'error',
                title: 'Persona con Restricción Activa',
                html: `
                    <div class="text-start small">
                        <p class="mb-2">No está permitido emitir permisos de viaje para:</p>
                        <div class="border rounded-3 p-2 mb-3 bg-body-tertiary">
                            <div class="fw-bold">${persona.nombreCompleto}</div>
                            <div class="text-body-secondary">C.I.: ${persona.nroCi}</div>
                        </div>
                        <div class="alert alert-danger py-2 px-3 mb-0">
                            <div class="fw-bold mb-1">
                                <i class="fas fa-exclamation-triangle me-1"></i>Motivo de la Alerta:
                            </div>
                            <div>${motivoSeguro}</div>
                        </div>
                    </div>
                `,
                confirmButtonText: 'Entendido',
                confirmButtonColor: '#dc3545',
                allowOutsideClick: false
            });

            $('#cboPersona').val(null).trigger('change');
            return;
        }

        if (listaParticipantes.some(p => p.IdPersona === idPersona)) {
            alertaBasica('Duplicado', 'Esta persona ya fue agregada al permiso.', 'warning');
            return;
        }

        listaParticipantes.push({
            IdPersona: idPersona,
            NroCi: persona.nroCi,
            NombreCompleto: persona.nombreCompleto,
            IdRolParticipante: parseInt($('#cboRolParticipante').val(), 10),
            RolNombre: $('#cboRolParticipante option:selected').text(),
            IdMenorAsociado: null,
            FirmoPresencialmente: $('#chkFirmo').is(':checked')
        });

        renderizarTablaParticipantes();
        $('#cboPersona').val(null).trigger('change');
    });

    $(document).on('click', '.btn-quitar', function () {
        const index = $(this).data('index');
        listaParticipantes.splice(index, 1);
        renderizarTablaParticipantes();
    });

    // =========================================================
    // 7. CHECKLIST, RESUMEN Y ENVÍO REAL AL WEBMETHOD
    // =========================================================
    function obtenerDocumentosVerificados() {
        const documentos = [];

        $('#tbRequisitos tbody tr').each(function () {
            const idRequisito = parseInt($(this).data('idrequisito'), 10);
            if (!idRequisito) return;

            const chkOriginal = $(this).find('.chk-original');
            const chkFotocopia = $(this).find('.chk-fotocopia');

            documentos.push({
                IdRequisito: idRequisito,
                IdPersona: null,
                OriginalVerificado: chkOriginal.length > 0 ? chkOriginal.is(':checked') : false,
                FotocopiasEntregadas: chkFotocopia.length > 0 ? chkFotocopia.is(':checked') : false
            });
        });

        return documentos;
    }

    function actualizarResumenFinal() {
        $('#lblResumenCaso').text($('#cboTipoPermiso option:selected').text());
        $('#lblResumenDestino').text($('#txtDestino').val().trim() || 'Sin definir');
        $('#lblResumenParticipantes').text(listaParticipantes.length);
    }

    function limpiarFormulario() {
        listaParticipantes = [];
        renderizarTablaParticipantes();

        $('#txtMotivoViaje').val('');
        $('#txtDestino').val('');
        $('#txtObservaciones').val('');
        $('#txtInstitucion').val('');
        //fpFechaViaje.setDate(new Date());
        document.querySelector("#txtFechaViaje")._flatpickr.setDate("today");

        $('#chkTieneExcepcion').prop('checked', false).trigger('change');
        $('#cboTipoPermiso').prop('selectedIndex', 0).trigger('change');
        updateWizard(1);
    }

    $('#btnFinish').on('click', function () {
        // Re-validamos todos los pasos antes de enviar al WebMethod
        // (protege contra eliminar participantes desde la tabla estando en el Paso 5)
        for (let s = 1; s <= 4; s++) {
            if (!validarPasoActual(s)) {
                updateWizard(s);
                return;
            }
        }

        const documentos = obtenerDocumentosVerificados();
        if (documentos.length === 0) {
            alertaBasica('Atención', 'Debe verificar los requisitos obligatorios antes de emitir el permiso.', 'warning');
            updateWizard(4);
            return;
        }

        const request = {
            IdTipoPermiso: parseInt($('#cboTipoPermiso').val(), 10),
            Origen: 'Riberalta',
            Destino: $('#txtDestino').val().trim(),
            FechaViaje: $('#txtFechaViaje').val().trim(),
            MotivoViaje: $('#txtMotivoViaje').val().trim(),
            InstitucionSolicitante: $('#txtInstitucion').val().trim() || null,
            Observaciones: $('#txtObservaciones').val().trim() || null,
            Participantes: listaParticipantes.map(p => ({
                IdPersona: p.IdPersona,
                IdRolParticipante: p.IdRolParticipante,
                IdMenorAsociado: p.IdMenorAsociado,
                FirmoPresencialmente: p.FirmoPresencialmente
            })),
            Documentos: documentos,
            Excepciones: $('#chkTieneExcepcion').is(':checked') ? [{
                IdTipoExcepcion: parseInt($('#cboTipoExcepcion').val(), 10),
                DetalleRespaldo: $('#txtDetalleRespaldo').val().trim()
            }] : []
        };

        $.LoadingOverlay("show");

        $.ajax({
            type: "POST",
            url: "Permisos.aspx/RegistrarPermiso",
            data: JSON.stringify({ request: request }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                $.LoadingOverlay("hide");
                const res = response.d;

                if (res.Estado) {
                    const idPermiso = res.Data.IdPermisoGenerado;

                    alertaRedireccion(
                        'Permiso Emitido',
                        res.Mensaje,
                        `FormularioPermiso.aspx?idPermiso=${idPermiso}&esNuevo=true`,
                        'success',
                        2500
                    );

                    // const codigo = res.Data.CodigoGenerado;
                    // alertaBasica('Permiso Emitido', `${res.Mensaje}`, 'success');
                    // console.log('Permiso generado listo para PDF:', { idPermiso, codigo });
                    // limpiarFormulario();
                } else {
                    alertaBasica('Atención', res.Mensaje, res.Valor || 'warning');
                }
            },
            error: function () {
                $.LoadingOverlay("hide");
                alertaBasica('Error', 'Ocurrió un error de comunicación con el servidor.', 'error');
            }
        });
    });

    // =========================================================
    // 8. ARRANQUE INICIAL
    // =========================================================
    cargarTiposPermiso();
    cargarRolesParticipante();
    cargarTiposExcepcion();
    renderizarTablaParticipantes();
    updateWizard(1);
});

// EVENTO: ABRIR MODAL PARA NUEVO REGISTRO PERSONA
$("#btnAddPersona").on("click", function () {
    // limpiarFormularioModal();

    // Limpia todos los inputs que tengan la clase 'modelze'
    $(".modelze").val("");
    $("#cboSexo").val("");

    flatpickr("#txtFecha", {
        dateFormat: "d/m/Y",
        defaultDate: "today",
        maxDate: "today",
        allowInput: false,
        locale: "es"
    });

    //document.querySelector("#txtFecha")._flatpickr.setDate("today");

    $("#modalPersona").modal("show");
});

// EVENTO: GUARDAR
$("#btnGuardarPer").on("click", function () {

    const inputs = $("#modalPersona input.modelze").serializeArray();
    const inputs_sin_valor = inputs.filter((item) => item.value.trim() === "");

    if (inputs_sin_valor.length > 0) {
        const nombreCampo = inputs_sin_valor[0].name;
        Toast.fire({ icon: "warning", title: `Debe completar el campo: ${nombreCampo}` });

        // El selector ahora funcionará correctamente porque quitamos el espacio del 'name' en el HTML
        $(`input[name="${nombreCampo}"]`).focus();
        return;
    }

    if ($("#cboSexo").val() === "") {
        Toast.fire({ icon: "warning", title: "Debe seleccionar el sexo." });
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

    $("#btnGuardarPer").prop("disabled", true);

    const objeto = {
        IdPersona: 0,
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
        }
    }).fail(function (xhr) {
        console.error(xhr);
        Toast.fire({ icon: "error", title: "Ocurrió un error al guardar la persona." });
    }).always(function () {
        $("#btnGuardarPer").prop("disabled", false);
        $("#modalPersona").find("div.modal-content").LoadingOverlay("hide");
    });

});

// fin del script de gestión de permisos