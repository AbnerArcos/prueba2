<?php
// ================================================
// config.php — Ajusta estos valores a tu hosting
// ================================================

define('DB_HOST', 'localhost');
define('DB_NAME', 'menu_system');     // nombre de tu base de datos
define('DB_USER', 'root');            // tu usuario MySQL
define('DB_PASS', '');                // tu contraseña MySQL

define('APP_URL', 'https://tudominio.com/menu-system');  // URL base sin /
define('SESSION_NAME', 'menu_session');
define('COOKIE_SECURE', false);       // true si tienes HTTPS

// Conexión PDO compartida
function getDB(): PDO {
    static $pdo = null;
    if ($pdo === null) {
        try {
            $pdo = new PDO(
                'mysql:host='.DB_HOST.';dbname='.DB_NAME.';charset=utf8mb4',
                DB_USER, DB_PASS,
                [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                 PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC]
            );
        } catch (PDOException $e) {
            http_response_code(500);
            die(json_encode(['error' => 'Error de conexión a la base de datos']));
        }
    }
    return $pdo;
}

// Inicio de sesión seguro
function startSession(): void {
    if (session_status() === PHP_SESSION_NONE) {
        session_name(SESSION_NAME);
        session_set_cookie_params([
            'lifetime' => 86400 * 7,
            'path'     => '/',
            'secure'   => COOKIE_SECURE,
            'httponly' => true,
            'samesite' => 'Lax',
        ]);
        session_start();
    }
}

// Retorna el user_id si está logueado, o null
function currentUser(): ?int {
    startSession();
    return $_SESSION['user_id'] ?? null;
}

// Respuesta JSON helper
function jsonResponse(array $data, int $code = 200): void {
    http_response_code($code);
    header('Content-Type: application/json');
    echo json_encode($data);
    exit;
}

// Genera un slug único
function makeSlug(string $name): string {
    $base = strtolower(preg_replace('/[^a-z0-9]+/i', '-', $name));
    $base = trim($base, '-') ?: 'menu';
    $slug = $base;
    $i = 2;
    $db = getDB();
    while (true) {
        $st = $db->prepare('SELECT id FROM menus WHERE slug = ?');
        $st->execute([$slug]);
        if (!$st->fetch()) break;
        $slug = $base . '-' . $i++;
    }
    return $slug;
}
