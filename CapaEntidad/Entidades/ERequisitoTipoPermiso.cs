namespace CapaEntidad.Entidades
{
    public class ERequisitoTipoPermiso
    {
        public int IdRequisito { get; set; }
        public string Nombre { get; set; }
        public bool RequiereOriginal { get; set; }
        public int CantidadFotocopias { get; set; }
        public bool EsObligatorio { get; set; }
    }
}
