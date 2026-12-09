/**
 * ==========================================================================
 * El_Zero_Byte - Custom Template Scripts
 * ==========================================================================
 */

(function ($) {
    'use strict';

    // --------------------------------------------------------------------------
    // Theme Management (Modo Oscuro / Claro)
    // --------------------------------------------------------------------------
    const THEME_STORAGE_KEY = 'theme';

    function getSavedTheme() {
        return localStorage.getItem(THEME_STORAGE_KEY) || 'light';
    }

    function applyTheme(theme) {
        $('html').attr('data-bs-theme', theme);
        $('#theme-toggle').prop('checked', theme === 'dark');
    }

    // Aplicar tema inmediatamente si no se había aplicado
    const initialTheme = getSavedTheme();
    document.documentElement.setAttribute('data-bs-theme', initialTheme);

    $(function () {
        // Sincronizar el checkbox al cargar el DOM
        applyTheme(getSavedTheme());

        // Evento para alternar tema
        $('#theme-toggle').on('change', function () {
            const isDark = $(this).is(':checked');
            const newTheme = isDark ? 'dark' : 'light';
            localStorage.setItem(THEME_STORAGE_KEY, newTheme);
            applyTheme(newTheme);
        });

        // --------------------------------------------------------------------------
        // Sidenav Control (Desktop & Mobile)
        // --------------------------------------------------------------------------
        const $body = $('body');

        $('#sidebar-toggle').on('click', function (e) {
            e.preventDefault();
            if (window.innerWidth >= 768) {
                // Escritorio: contraer o expandir
                $body.toggleClass('sidenav-toggled');
            } else {
                // Móvil: mostrar u ocultar offcanvas
                $body.toggleClass('sidebar-mobile-show');
            }
        });

        // Cerrar menú móvil al hacer clic en el backdrop o fuera del menú
        $(document).on('click', '.sidebar-backdrop', function () {
            $body.removeClass('sidebar-mobile-show');
        });

        // Al hacer clic en un submenú cuando el sidebar está contraído en escritorio, expandir automáticamente
        $('#sidebar [data-bs-toggle="collapse"]').on('click', function () {
            if (window.innerWidth >= 768 && $body.hasClass('sidenav-toggled')) {
                $body.removeClass('sidenav-toggled');
            }
        });

        // Ajuste reactivo al redimensionar la ventana
        $(window).on('resize', function () {
            if (window.innerWidth >= 768 && $body.hasClass('sidebar-mobile-show')) {
                $body.removeClass('sidebar-mobile-show');
            }
        });

        // --------------------------------------------------------------------------
        // Active Menu & Submenu Highlight (Auto-detección por URL)
        // --------------------------------------------------------------------------
        const currentPage = window.location.pathname.split('/').pop().toLowerCase() || 'inicio.aspx';
        // if (currentPage === 'formulariopermiso.aspx') currentPage = 'permisos.aspx';

        $('#sidebar .sidebar-nav a.nav-link').each(function () {
            const $link = $(this);
            const href = ($link.attr('href') || '').trim();

            // Ignorar enlaces vacíos, "#" o disparadores de collapse
            if (!href || href === '#' || href.startsWith('#')) return;

            const linkPage = href.split('/').pop().split('?')[0].toLowerCase();

            if (linkPage === currentPage) {
                // 1. Marcar el enlace actual como activo
                $link.addClass('active').removeClass('text-white-50');

                // Si es un sub-item con círculo vacío (far fa-circle), cambiarlo a relleno (fas fa-circle)
                const $subIcon = $link.find('i.fa-circle');
                if ($subIcon.length) {
                    $subIcon.removeClass('far').addClass('fas');
                }

                // 2. Si está dentro de un Dropdown Collapse, abrirlo y resaltar el padre
                const $collapse = $link.closest('.collapse');
                if ($collapse.length) {
                    $collapse.addClass('show');

                    const $parentToggle = $collapse.prev('a[data-bs-toggle="collapse"]');
                    if ($parentToggle.length) {
                        $parentToggle
                            .removeClass('collapsed text-white-50')
                            .addClass('text-white')
                            .attr('aria-expanded', 'true');

                        // Resaltar ícono principal y texto igual que en la plantilla
                        $parentToggle.find('i:first').addClass('text-primary');
                        $parentToggle.find('span').addClass('fw-semibold');
                    }
                }
            }
        });
    });

})(jQuery);
