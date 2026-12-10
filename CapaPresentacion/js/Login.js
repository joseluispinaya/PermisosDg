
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

    $("#emailInput, #passwordInput").on("keydown", function (e) {
        if (e.key === "Enter") {
            e.preventDefault();
            $("#loginButton").trigger("click");
        }
    });

});

$("#loginButton").on("click", function () {
    const correo = $("#emailInput").val().trim();
    const password = $("#passwordInput").val().trim();
    const $btnLogin = $("#loginButton");

    // Validación inicial
    if (correo === "" || password === "") {
        Toast.fire({
            icon: 'warning',
            title: 'Por favor, ingrese su correo y contraseña.'
        });
        return;
    }

    // Bloqueamos el botón evitando multiples solicitudes
    $btnLogin.prop("disabled", true);

    $.LoadingOverlay("show", {
        backgroundClass: "lo-bg-glass",
        image: "assets/img/dglogo.svg",
        imageAnimation: "1.5s pulse",
        imageColor: "#ffcc00",
        imageResizeFactor: 1.8, // Multiplica el tamaño solo de la imagen (prueba entre 1.5 y 2.5)
        maxSize: 160,           // Tope máximo base en píxeles
        minSize: 40,            // Tope mínimo para tarjetas pequeñas
        text: "Verificando, por favor espere...",
        textClass: "lo-texto-elegante",
        textResizeFactor: 0.22
    });

    $.ajax({
        type: "POST",
        url: "Login.aspx/InicioSesion",
        data: JSON.stringify({ Correo: correo, Clave: password }),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function (response) {
            if (!response || !response.d) {
                Toast.fire({ icon: 'error', title: 'Respuesta inválida del servidor.' });
                return;
            }

            const resp = response.d;

            if (!resp.Estado) {
                Toast.fire({
                    icon: resp.Valor || 'warning',
                    title: resp.Mensaje || 'No se pudo iniciar sesión.'
                });
                return;
            }

            if (resp.Data) {
                sessionStorage.setItem("usuarioLogueado", JSON.stringify(resp.Data));
                localStorage.removeItem("usuarioLogueado");
            }

            Toast.fire({ icon: 'success', title: resp.Mensaje || 'Sesión iniciada correctamente.' });

            setTimeout(function () {
                window.location.href = resp.Valor || "Inicio.aspx";
            }, 1600);
        },
        error: function () {
            Toast.fire({ icon: 'error', title: 'Error de comunicación con el servidor.' });
        },
        complete: function () {
            $.LoadingOverlay("hide");
            $btnLogin.prop("disabled", false);
        }
    });
});

// fin