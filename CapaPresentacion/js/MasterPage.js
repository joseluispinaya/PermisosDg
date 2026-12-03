
$(document).ready(function () {
    const userLog = sessionStorage.getItem('usuarioLogueado');

    if (userLog) {
        const usua = JSON.parse(userLog);
        $(".datoEmail").text(usua.Correo);
        $("#lblRolMaster").text(usua.NombreRol);

        // logica para manejar la visibilidad de elementos según el rol del usuario
        // const rolUser = usua.IdRol;
        // Mostrar u ocultar elementos del menú 
        // se podria agregar a las clases de las etiquetas li menu-adminRol y si el rol es 1 mostrarlo
        // if (rolUser === 1) {
        //     $(".menu-adminRol").show();
        // } else {
        //     $(".menu-adminRol").hide();
        // }
    }
});

// evento para cerrar sesión
$('#salirsis').on('click', function (e) {
    e.preventDefault();

    // armar ajax para cerrar sesión en el servidor si es necesario
    // sea cual sea la respuesta, limpiar la sesión en el cliente y enviar al Login.aspx usando
    // window.location.replace('Login.aspx');
});

// fin