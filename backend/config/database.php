<?php

header("Content-Type: application/json; charset=UTF-8");

$origin = $_SERVER["HTTP_ORIGIN"] ?? "";
$normalizedOrigin = rtrim($origin, "/");
$allowedOrigins = [
    "http://localhost",
    "http://localhost:5173",
    "http://localhost:5174",
    "http://127.0.0.1",
    "http://127.0.0.1:5173",
    "http://127.0.0.1:5174",
];

if ($origin !== "" && (in_array($normalizedOrigin, $allowedOrigins, true) || preg_match('#^https?://(localhost|127\.0\.0\.1)(:\d+)?/?$#', $normalizedOrigin))) {
    header("Access-Control-Allow-Origin: " . $origin);
    header("Vary: Origin");
}

header("Access-Control-Allow-Credentials: true");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With");

if (($_SERVER["REQUEST_METHOD"] ?? "GET") === "OPTIONS") {
    http_response_code(204);
    exit;
}

$localConfigPath = __DIR__ . "/database.local.php";
$localConfig = [];
if (is_file($localConfigPath)) {
    $localConfig = require $localConfigPath;
    if (!is_array($localConfig)) {
        http_response_code(500);
        error_log("La configuración privada de la base de datos debe devolver un arreglo.");
        echo json_encode([
            "error" => "La configuración de la base de datos no es válida"
        ], JSON_UNESCAPED_UNICODE);
        exit;
    }
}

$host = getenv("DB_HOST") ?: ($localConfig["host"] ?? "localhost");
$db = getenv("DB_NAME") ?: ($localConfig["database"] ?? "");
$user = getenv("DB_USER") ?: ($localConfig["username"] ?? "");
$pass = getenv("DB_PASS");
$hasPassword = $pass !== false || array_key_exists("password", $localConfig);
if ($pass === false) {
    $pass = $localConfig["password"] ?? null;
}

if (!is_string($host) || trim($host) === "" || !is_string($db) || trim($db) === ""
    || !is_string($user) || trim($user) === "" || !$hasPassword || !is_string($pass)) {
    http_response_code(500);
    error_log("Configuración de base de datos incompleta. Define DB_NAME, DB_USER y DB_PASS o crea backend/config/database.local.php.");
    echo json_encode([
        "error" => "La conexión con la base de datos no está configurada en el servidor"
    ], JSON_UNESCAPED_UNICODE);
    exit;
}

try {
    $pdo = new PDO(
        "mysql:host=$host;dbname=$db;charset=utf8mb4",
        $user,
        $pass,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC
        ]
    );

} catch (PDOException $e) {
    http_response_code(500);
    error_log("Error de conexión con la base de datos: " . $e->getMessage());

    echo json_encode([
        "error" => "Error de conexión con la base de datos"
    ], JSON_UNESCAPED_UNICODE);

    exit;
}
