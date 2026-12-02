
$(function () {

    // Toggle password visibility
    $(document).on('click', '#togglePassword, [data-password-toggle]', function (e) {
        e.preventDefault();

        const $btn = $(this);
        // Find targeted input: either from data-target or relative sibling/input in group
        let $input = $btn.data('target') ? $($btn.data('target')) : $('#passwordInput');
        if (!$input.length) {
            $input = $btn.closest('.input-group').find('input');
        }

        const $icon = $btn.find('i');
        const isPassword = $input.attr('type') === 'password';

        $input.attr('type', isPassword ? 'text' : 'password');

        if (isPassword) {
            $icon.removeClass('fa-eye').addClass('fa-eye-slash');
        } else {
            $icon.removeClass('fa-eye-slash').addClass('fa-eye');
        }
    });

});

$("#loginButton").on("click", function () {
    const correo = $("#emailInput").val().trim();
    const password = $("#passwordInput").val().trim();

    // Validación inicial
    if (correo === "" || password === "") {
        Toast.fire({
            icon: 'warning',
            title: 'Por favor, ingrese su correo y contraseña.'
        });
        return;
    }

    $.LoadingOverlay("show");

    setTimeout(function () {
        $.LoadingOverlay("hide");
        alertaTimer("Session Iniciada correctamente");
    }, 2000);

    // Llamada AJAX al WebMethod
});

// fin