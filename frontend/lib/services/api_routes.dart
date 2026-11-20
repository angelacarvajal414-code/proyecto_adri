/// Rutas del API Express + Supabase.
abstract class ApiRoutes {
  static const register = '/api/auth/register';
  static const login = '/api/auth/login';
  static const verificarCuenta = '/api/auth/verificar-cuenta';
  static const reenviarCodigoVerificacion = '/api/auth/reenviar-codigo';
  static const perfil = '/api/auth/perfil';
  static const google = '/api/auth/google';
  static const forgotPassword = '/api/recuperar/forgot-password';
  static const validateCode = '/api/recuperar/validate-code';
  static const verifyCode = '/api/recuperar/verify-code';
  static const usuarios = '/api/usuarios/';
  static String usuario(Object id) => '/api/usuarios/$id';
  static const productos = '/api/productos/';
  static const productosInventario = '/api/productos/inventario';
  static const productosDisponibles = '/api/productos/disponibles';
  static String producto(Object id) => '/api/productos/$id';
  static String productoStock(Object id) => '/api/productos/$id/stock';
  static String productoDisponibilidad(Object id) =>
      '/api/productos/$id/disponibilidad';
  static const menu = '/api/menu/';
  static const menuDisponibles = '/api/menu/disponibles';
  static String menuItem(Object id) => '/api/menu/$id';
  static const pedidos = '/api/pedidos/';
  static const misPedidos = '/api/pedidos/mis-pedidos';
  static String pedido(Object id) => '/api/pedidos/$id';
  static String pedidoEstado(Object id) => '/api/pedidos/$id/estado';
  static const reportarRetraso = '/api/orders/report-delay';
  static const resenas = '/api/resenas/';
  static const misResenas = '/api/resenas/mis-resenas';
  static String resena(Object id) => '/api/resenas/$id';
  static String resenasProducto(Object id) => '/api/resenas/producto/$id';
  static const mesas = '/api/mesas/';
  static String mesa(Object id) => '/api/mesas/$id';
  static const categorias = '/api/categorias/';
  static String categoria(Object id) => '/api/categorias/$id';
  static const adicionales = '/api/adicionales/';
  static String adicional(Object id) => '/api/adicionales/$id';
  static const chat = '/api/chat/';
  static String chatHistorial(Object sesionId) =>
      '/api/chat/historial/$sesionId';
}
