
$(document).ready(function () {
    const userLog = sessionStorage.getItem('usuarioLogueado');

    if (!userLog) {
        window.location.replace('Login.aspx');
        return;
    }

    let usua = null;

    try {
        usua = JSON.parse(userLog);
    } catch (e) {
        sessionStorage.removeItem('usuarioLogueado');
        window.location.replace('Login.aspx');
        return;
    }

    if (!usua || !usua.IdUsuario) {
        sessionStorage.removeItem('usuarioLogueado');
        window.location.replace('Login.aspx');
        return;
    }

    $(".datoEmail").text(usua.Correo || '');
    $("#lblRolMaster").text(usua.NombreRol || '');

    const rolUser = parseInt(usua.IdRol || 0);

    if (rolUser === 1) {
        $(".menu-adminRol").removeClass("d-none");
    } else {
        $(".menu-adminRol").addClass("d-none");
    }
});

// evento para cerrar sesión
$('#salirsis').on('click', function (e) {
    e.preventDefault();

    $.ajax({
        type: "POST",
        url: "Login.aspx/CerrarSesion",
        data: "{}",
        contentType: "application/json; charset=utf-8",
        dataType: "json"
    }).always(function () {
        sessionStorage.removeItem('usuarioLogueado');
        localStorage.removeItem('usuarioLogueado');
        window.location.replace('Login.aspx');
    });
});

// fin