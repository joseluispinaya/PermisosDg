
$(document).ready(function () {
    // Simulación de búsqueda por código de caso
    $('#btnBuscarCaso').on('click', function () {
        const codigo = $('#txtCodigoCaso').val().trim().toUpperCase();
        if (!codigo) {
            Toast.fire({ icon: 'warning', title: 'Ingrese un código de caso para consultar.' });
            return;
        }

        $('#contenedorTimelineCaso').LoadingOverlay('show', { text: 'Buscando expediente ' + codigo + '...' });

        setTimeout(function () {
            $('#lblResumenCodigo').text(codigo);
            $('#contenedorTimelineCaso').LoadingOverlay('hide');
            Toast.fire({ icon: 'success', title: 'Seguimiento del caso ' + codigo + ' cargado.' });
        }, 700);
    });

    // Abrir modal con el detalle de cada intervención
    $(document).on('click', '.btn-ver-detalle-caso', function () {
        const $btn = $(this);
        $('#mdArea').text($btn.data('area'));
        $('#mdProfesional').text($btn.data('profesional'));
        $('#mdFecha').text($btn.data('fecha'));
        $('#mdTitulo').text($btn.data('titulo'));
        $('#mdDetalle').text($btn.data('detalle'));
        $('#mdProxima').text($btn.data('proxima'));

        $('#modalDetalleSeguimiento').modal('show');
    });
});