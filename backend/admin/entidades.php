<?php
require_once __DIR__ . "/../config/admin_auth.php";
require_once __DIR__ . "/../config/form_validation.php";
require_once __DIR__ . "/../config/customer_history.php";
require_once __DIR__ . "/../periodos/ciclo_service.php";
require_once __DIR__ . "/../facturas/factura_service.php";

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
header("Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER["REQUEST_METHOD"] === "OPTIONS") {
    http_response_code(204);
    exit;
}

$usuarioPanel = usuarioPanelAdministrativoAutenticado($pdo);
if ($usuarioPanel === null) {
    http_response_code(401);
    echo json_encode(["error" => "Inicia sesión en el panel administrativo"], JSON_UNESCAPED_UNICODE);
    exit;
}
$rolPanel = $usuarioPanel["rol"];
$idUsuarioPanel = $usuarioPanel["id_usuario"];

$configuracion = require __DIR__ . "/entidades_config.php";
$entidad = $_GET["entidad"] ?? "";
$operacion = $_GET["operacion"] ?? "";

if (!isset($configuracion[$entidad])) {
    http_response_code(404);
    echo json_encode(["error" => "La tabla solicitada no está disponible"], JSON_UNESCAPED_UNICODE);
    exit;
}

$definicion = $configuracion[$entidad];
$tabla = $definicion["tabla"];
$clave = $definicion["clave"];
$permisosEntidad = permisoEntidadAdministrativa($rolPanel, $entidad);
if (!$permisosEntidad["leer"]) {
    responder(["error" => "No tienes permiso para consultar este módulo"], 403);
}
$baseDatos = (string) $pdo->query("SELECT DATABASE()")->fetchColumn();
$metadatos = [];
$idClienteContexto = null;

if (array_key_exists("id_cliente", $_GET)) {
    $idClienteContexto = filter_var($_GET["id_cliente"], FILTER_VALIDATE_INT);
    if ($idClienteContexto === false || $idClienteContexto === null || $idClienteContexto <= 0) {
        responder(["error" => "Debe indicar un cliente válido"], 400);
    }
    if (filtroClienteEntidad($entidad) === null) {
        responder(["error" => "Este módulo no tiene una relación de cliente disponible"], 400);
    }
    $clienteExiste = $pdo->prepare("SELECT 1 FROM cliente WHERE id_cliente = :id_cliente");
    $clienteExiste->execute([":id_cliente" => $idClienteContexto]);
    if (!$clienteExiste->fetchColumn()) {
        responder(["error" => "No se encontró el cliente solicitado"], 404);
    }
    $scopeCliente = filtroAlcanceAdministrativo($rolPanel, "clientes");
    if ($scopeCliente !== null) {
        $clienteVisible = $pdo->prepare(
            "SELECT 1 FROM cliente t WHERE t.id_cliente = :id_cliente AND ({$scopeCliente}) LIMIT 1"
        );
        $clienteVisible->execute(array_merge(
            [":id_cliente" => $idClienteContexto],
            parametrosAlcanceAdministrativo($rolPanel, "clientes", $idUsuarioPanel)
        ));
        if (!$clienteVisible->fetchColumn()) {
            responder(["error" => "No tienes permiso para consultar los datos de este cliente"], 404);
        }
    }
}

function responder(array $data, int $status = 200): never
{
    http_response_code($status);
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_INVALID_UTF8_SUBSTITUTE);
    exit;
}

function filtroClienteEntidad(string $entidad): ?string
{
    return match ($entidad) {
        "direcciones", "solicitudes", "tickets" => "t.id_cliente = :cliente_contexto",
        "contratos" => "t.id_cliente = :cliente_contexto AND EXISTS (
            SELECT 1 FROM direccion d
            WHERE d.id_direccion = t.id_direccion
              AND d.id_cliente = :cliente_contexto_direccion
        )",
        "interacciones" => "t.id_cliente = :cliente_contexto",
        "ordenes" => "EXISTS (
            SELECT 1
            FROM contrato co
            INNER JOIN direccion d ON d.id_direccion = t.id_direccion
            WHERE co.id_contrato = t.id_contrato
              AND co.id_cliente = :cliente_contexto
              AND d.id_cliente = :cliente_contexto_direccion
        )",
        "notificaciones" => "EXISTS (
            SELECT 1
            FROM cliente c
            INNER JOIN usuario u ON u.id_usuario = c.id_usuario
            WHERE c.id_cliente = :cliente_contexto
              AND u.id_usuario = t.id_usuario
        )",
        "facturas" => "EXISTS (
            SELECT 1 FROM contrato co
            WHERE co.id_contrato = t.id_contrato AND co.id_cliente = :cliente_contexto
        )",
        "pagos", "ajustes" => "EXISTS (
            SELECT 1
            FROM factura f
            INNER JOIN contrato co ON co.id_contrato = f.id_contrato
            WHERE f.id_factura = t.id_factura AND co.id_cliente = :cliente_contexto
        )",
        "periodos" => "EXISTS (
            SELECT 1
            FROM factura f
            INNER JOIN contrato co ON co.id_contrato = f.id_contrato
            WHERE f.id_periodo = t.id_periodo AND co.id_cliente = :cliente_contexto
        )",
        "planes" => "EXISTS (
            SELECT 1 FROM contrato co
            WHERE co.id_plan = t.id_plan AND co.id_cliente = :cliente_contexto
        )",
        default => null
    };
}

function parametrosFiltroCliente(string $entidad, int $idCliente): array
{
    $params = [":cliente_contexto" => $idCliente];
    if (in_array($entidad, ["contratos", "ordenes"], true)) {
        $params[":cliente_contexto_direccion"] = $idCliente;
    }
    return $params;
}

function registroPerteneceACliente(
    PDO $pdo,
    string $entidad,
    string $tabla,
    string $clave,
    string $idRegistro,
    int $idCliente
): bool {
    $filtro = filtroClienteEntidad($entidad);
    if ($filtro === null) {
        return false;
    }

    $stmt = $pdo->prepare(
        "SELECT 1 FROM `{$tabla}` t
         WHERE t.`{$clave}` = :id_registro AND ({$filtro}) LIMIT 1"
    );
    $stmt->execute(array_merge(
        [":id_registro" => $idRegistro],
        parametrosFiltroCliente($entidad, $idCliente)
    ));
    return (bool) $stmt->fetchColumn();
}

function auditar(PDO $pdo, string $entidad, string $id, string $accion, ?array $detalle = null): void
{
    $stmt = $pdo->prepare(
        "INSERT INTO auditoria (id_usuario, entidad, id_entidad, accion, detalle)
         VALUES (:id_usuario, :entidad, :id_entidad, :accion, :detalle)"
    );
    $stmt->execute([
        ":id_usuario" => $_SESSION["id_usuario"],
        ":entidad" => $entidad,
        ":id_entidad" => $id,
        ":accion" => $accion,
        ":detalle" => $detalle === null
            ? null
            : json_encode($detalle, JSON_UNESCAPED_UNICODE | JSON_INVALID_UTF8_SUBSTITUTE)
    ]);
    registrarHistorialCambioCliente(
        $pdo,
        $entidad,
        $id,
        $accion,
        isset($_SESSION["id_usuario"]) ? (int) $_SESSION["id_usuario"] : null,
        $detalle
    );
}

function normalizarValor(array $column, mixed $value): mixed
{
    if (is_string($value)) {
        $value = trim($value);
    }
    if (is_string($value)
        && in_array($column["type"], ["datetime", "timestamp"], true)
        && str_contains($value, "T")) {
        return str_replace("T", " ", $value);
    }
    return $value;
}

function generarNumeroCliente(PDO $pdo, string $idCliente): string
{
    $base = "CLI-" . str_pad((string) max(1, (int) $idCliente), 6, "0", STR_PAD_LEFT);
    $numero = $base;
    $sufijo = 1;
    do {
        $stmt = $pdo->prepare(
            "SELECT 1 FROM cliente WHERE numero_cliente = :numero_cliente LIMIT 1"
        );
        $stmt->execute([":numero_cliente" => $numero]);
        $existe = (bool) $stmt->fetchColumn();
        if ($existe) {
            $numero = $base . "-" . $sufijo;
            $sufijo++;
        }
    } while ($existe);

    return $numero;
}

function validarValorEntradaFormulario(
    string $tabla,
    string $campo,
    mixed $valor,
    array $column,
    array $values,
    bool $required
): void {
    if ($valor === null || (is_string($valor) && trim($valor) === "")) {
        if ($required) {
            responder(["error" => "El campo " . $campo . " es obligatorio", "campo" => $campo], 400);
        }
        return;
    }

    $error = errorCampoFormulario($tabla, $campo, $valor, $column, $values);
    if ($error !== null) {
        responder(["error" => $error, "campo" => $campo], 400);
    }
}

function validarRestriccionesEntidad(string $entidad, array $values): void
{
    if ($entidad === "planes" && isset($values["vigencia_inicio"], $values["vigencia_fin"])
        && $values["vigencia_fin"] !== null && $values["vigencia_fin"] < $values["vigencia_inicio"]) {
        responder(["error" => "La fecha final del plan no puede ser anterior a su inicio", "campo" => "vigencia_fin"], 400);
    }
    if ($entidad === "contratos" && isset($values["fecha_inicio"], $values["fecha_fin"])
        && $values["fecha_fin"] !== null && $values["fecha_fin"] < $values["fecha_inicio"]) {
        responder(["error" => "La fecha final del contrato no puede ser anterior a su inicio", "campo" => "fecha_fin"], 400);
    }
    if ($entidad === "periodos") {
        if (isset($values["fecha_inicio"], $values["fecha_fin"])
            && $values["fecha_fin"] < $values["fecha_inicio"]) {
            responder(["error" => "La fecha final del período no puede ser anterior a su inicio", "campo" => "fecha_fin"], 400);
        }
        if (isset($values["fecha_fin"], $values["fecha_vencimiento"])
            && $values["fecha_vencimiento"] < $values["fecha_fin"]) {
            responder(["error" => "El vencimiento del período no puede ser anterior a su fecha final", "campo" => "fecha_vencimiento"], 400);
        }
    }
    if ($entidad === "facturas") {
        if (isset($values["fecha_emision"], $values["fecha_vencimiento"])
            && $values["fecha_vencimiento"] < $values["fecha_emision"]) {
            responder(["error" => "El vencimiento de la factura no puede ser anterior a su emisión", "campo" => "fecha_vencimiento"], 400);
        }
        if (isset($values["total"], $values["saldo"])
            && (float) $values["saldo"] > (float) $values["total"]) {
            responder(["error" => "El saldo no puede superar el total de la factura", "campo" => "saldo"], 400);
        }
    }
}

function validarFechaCreacion(string $entidad, array $values): void
{
    $fechaActualDesde = [
        "planes" => ["vigencia_inicio" => "date"],
        "contratos" => ["fecha_inicio" => "date"],
        "facturas" => ["fecha_emision" => "date"],
        "ordenes" => ["fecha_programada" => "datetime"],
    ];
    $campos = $fechaActualDesde[$entidad] ?? [];
    $zonaHoraria = new DateTimeZone("America/Bogota");
    $ahora = new DateTimeImmutable("now", $zonaHoraria);
    $hoy = $ahora->format("Y-m-d");

    foreach ($campos as $campo => $tipo) {
        if (!isset($values[$campo]) || !is_string($values[$campo])) {
            continue;
        }
        $fecha = substr(trim($values[$campo]), 0, 10);
        $parsed = DateTimeImmutable::createFromFormat("!Y-m-d", $fecha);
        if (!$parsed || $parsed->format("Y-m-d") !== $fecha) {
            responder(["error" => "La fecha de " . $campo . " no es válida"], 400);
        }
        if ($fecha < $hoy) {
            responder(["error" => "La fecha de " . $campo . " no puede ser anterior a hoy"], 400);
        }
        if ($tipo === "datetime") {
            $fechaHoraTexto = substr(trim($values[$campo]), 0, 16);
            $fechaHora = DateTimeImmutable::createFromFormat(
                "!Y-m-d H:i",
                $fechaHoraTexto,
                $zonaHoraria
            );
            $erroresFechaHora = DateTimeImmutable::getLastErrors();
            if (!$fechaHora
                || $fechaHora->format("Y-m-d H:i") !== $fechaHoraTexto
                || ($erroresFechaHora !== false
                    && ($erroresFechaHora["warning_count"] > 0 || $erroresFechaHora["error_count"] > 0))) {
                responder(["error" => "La fecha de " . $campo . " no es válida"], 400);
            }
            $ahoraSinSegundos = $ahora->setTime(
                (int) $ahora->format("H"),
                (int) $ahora->format("i"),
                0
            );
            if (!$fechaHora || $fechaHora < $ahoraSinSegundos) {
                responder(["error" => "La fecha programada no puede estar en el pasado"], 400);
            }
        }
    }
}

function montoMonetarioValido(mixed $value): bool
{
    if (!is_string($value) && !is_int($value) && !is_float($value)) {
        return false;
    }
    $formatted = (string) $value;
    return preg_match("/^\\d+(?:\\.\\d{1,2})?$/D", $formatted) === 1
        && is_finite((float) $formatted)
        && (float) $formatted > 0;
}

function pagoPorClaveIdempotencia(PDO $pdo, string $clave): array|false
{
    $stmt = $pdo->prepare(
        "SELECT p.*,
                EXISTS (
                    SELECT 1 FROM admin_bajas b
                    WHERE b.entidad COLLATE utf8mb4_unicode_ci = 'pagos' COLLATE utf8mb4_unicode_ci
                      AND b.id_registro COLLATE utf8mb4_unicode_ci =
                          CAST(p.id_pago AS CHAR) COLLATE utf8mb4_unicode_ci
                ) AS archivado
         FROM pago p
         WHERE p.idempotencia_key = :clave
         LIMIT 1 FOR UPDATE"
    );
    $stmt->execute([":clave" => $clave]);
    return $stmt->fetch();
}

function pagoCoincideConSolicitud(array $pago, array $values): bool
{
    foreach (["id_factura", "medio"] as $field) {
        if (array_key_exists($field, $values)
            && (string) $pago[$field] !== (string) $values[$field]) {
            return false;
        }
    }
    if ((string) $pago["estado"] !== (string) ($values["estado"] ?? "REGISTRADO")) {
        return false;
    }

    if (array_key_exists("valor", $values)
        && number_format((float) $pago["valor"], 2, ".", "")
            !== number_format((float) $values["valor"], 2, ".", "")) {
        return false;
    }
    foreach (["referencia", "motivo_anulacion"] as $field) {
        if (trim((string) ($pago[$field] ?? "")) !== trim((string) ($values[$field] ?? ""))) {
            return false;
        }
    }
    if (isset($values["fecha"])
        && substr((string) $pago["fecha"], 0, 16)
            !== substr((string) $values["fecha"], 0, 16)) {
        return false;
    }
    return true;
}

function validarRelacionesEntidad(
    PDO $pdo,
    string $entidad,
    array $values,
    string $rolPanel = "ADMINISTRADOR",
    int $idUsuarioPanel = 0
): void
{
    if ($entidad === "contratos"
        && isset($values["id_cliente"], $values["id_direccion"])) {
        $stmt = $pdo->prepare(
            "SELECT 1 FROM direccion
             WHERE id_direccion = :id_direccion AND id_cliente = :id_cliente
             LIMIT 1"
        );
        $stmt->execute([
            ":id_direccion" => $values["id_direccion"],
            ":id_cliente" => $values["id_cliente"],
        ]);
        if (!$stmt->fetchColumn()) {
            if ($pdo->inTransaction()) {
                $pdo->rollBack();
            }
            responder(["error" => "La dirección seleccionada no pertenece al cliente"], 409);
        }
    }

    if ($entidad === "ordenes"
        && isset($values["id_contrato"], $values["id_direccion"])) {
        $stmt = $pdo->prepare(
            "SELECT 1
             FROM contrato co
             INNER JOIN direccion d ON d.id_direccion = :id_direccion
             WHERE co.id_contrato = :id_contrato
               AND d.id_cliente = co.id_cliente
             LIMIT 1"
        );
        $stmt->execute([
            ":id_direccion" => $values["id_direccion"],
            ":id_contrato" => $values["id_contrato"],
        ]);
        if (!$stmt->fetchColumn()) {
            if ($pdo->inTransaction()) {
                $pdo->rollBack();
            }
            responder(["error" => "La dirección seleccionada no pertenece al cliente del contrato"], 409);
        }
    }

    if ($entidad === "interacciones") {
        $idCliente = filter_var($values["id_cliente"] ?? null, FILTER_VALIDATE_INT);
        if ($idCliente === false || $idCliente === null || $idCliente < 1) {
            responder(["error" => "Selecciona un cliente para registrar la interacción"], 400);
        }

        foreach (["id_ticket" => "tickets", "id_orden" => "ordenes"] as $field => $linkedEntity) {
            if (empty($values[$field])) {
                continue;
            }
            $table = $linkedEntity === "tickets" ? "ticket" : "orden_servicio";
            $key = $linkedEntity === "tickets" ? "id_ticket" : "id_orden";
            $scope = filtroAlcanceAdministrativo($rolPanel, $linkedEntity);
            $roleFilter = $scope === null ? "" : " AND ({$scope})";
            $from = $linkedEntity === "tickets"
                ? "ticket t"
                : "orden_servicio t INNER JOIN contrato co ON co.id_contrato = t.id_contrato";
            $clientFilter = $linkedEntity === "tickets"
                ? "t.id_cliente = :id_cliente"
                : "co.id_cliente = :id_cliente";
            $statement = $pdo->prepare(
                "SELECT 1 FROM {$from}
                 WHERE t.{$key} = :linked_id AND {$clientFilter}{$roleFilter}
                 LIMIT 1"
            );
            $params = [":linked_id" => $values[$field], ":id_cliente" => $idCliente];
            if ($scope !== null) {
                $params = array_merge(
                    $params,
                    parametrosAlcanceAdministrativo($rolPanel, $linkedEntity, $idUsuarioPanel)
                );
            }
            $statement->execute($params);
            if (!$statement->fetchColumn()) {
                responder(["error" => "El registro vinculado no pertenece al cliente o no está disponible para tu rol"], 409);
            }
        }

        $scopeCliente = filtroAlcanceAdministrativo($rolPanel, "clientes");
        if ($scopeCliente !== null) {
            $statement = $pdo->prepare(
                "SELECT 1 FROM cliente t
                 WHERE t.id_cliente = :id_cliente AND ({$scopeCliente})
                 LIMIT 1"
            );
            $statement->execute(array_merge(
                [":id_cliente" => $idCliente],
                parametrosAlcanceAdministrativo($rolPanel, "clientes", $idUsuarioPanel)
            ));
            if (!$statement->fetchColumn()) {
                responder(["error" => "No tienes permiso para registrar actividad de este cliente"], 404);
            }
        }
    }
}

function bloquearContratoFactura(PDO $pdo, string $idContrato): bool
{
    $stmt = $pdo->prepare(
        "SELECT id_contrato FROM contrato WHERE id_contrato = :id_contrato FOR UPDATE"
    );
    $stmt->execute([":id_contrato" => $idContrato]);
    return (bool) $stmt->fetchColumn();
}

function existeFacturaParaPeriodo(PDO $pdo, string $idContrato, string $idPeriodo, ?string $idFactura = null): bool
{
    $idExclusion = $idFactura === null ? "" : " AND f.id_factura <> :id_factura";
    $stmt = $pdo->prepare(
        "SELECT 1
         FROM factura f
         INNER JOIN periodo_facturacion pf ON pf.id_periodo = f.id_periodo
         INNER JOIN periodo_facturacion periodo_solicitado
             ON periodo_solicitado.id_periodo = :id_periodo
            AND periodo_solicitado.fecha_inicio <= pf.fecha_fin
            AND periodo_solicitado.fecha_fin >= pf.fecha_inicio
         WHERE f.id_contrato = :id_contrato{$idExclusion}
           AND f.estado <> 'ANULADA'
         LIMIT 1"
    );
    $params = [":id_periodo" => $idPeriodo, ":id_contrato" => $idContrato];
    if ($idFactura !== null) {
        $params[":id_factura"] = $idFactura;
    }
    $stmt->execute($params);
    return (bool) $stmt->fetchColumn();
}

function obtenerFacturaBloqueada(PDO $pdo, string $idFactura): array|false
{
    $stmt = $pdo->prepare(
        "SELECT id_factura, total, saldo, fecha_vencimiento, estado
         FROM factura WHERE id_factura = :id_factura FOR UPDATE"
    );
    $stmt->execute([":id_factura" => $idFactura]);
    return $stmt->fetch();
}

function totalPagosRegistrados(PDO $pdo, string $idFactura, ?string $idPagoExcluido = null): float
{
    $exclusion = $idPagoExcluido === null ? "" : " AND p.id_pago <> :id_pago_excluido";
    $stmt = $pdo->prepare(
        "SELECT COALESCE(SUM(p.valor), 0)
         FROM pago p
         WHERE p.id_factura = :id_factura
           AND p.estado = 'REGISTRADO'
           AND NOT EXISTS (
               SELECT 1 FROM admin_bajas b
               WHERE b.entidad COLLATE utf8mb4_unicode_ci = 'pagos' COLLATE utf8mb4_unicode_ci
                 AND b.id_registro COLLATE utf8mb4_unicode_ci =
                     CAST(p.id_pago AS CHAR) COLLATE utf8mb4_unicode_ci
           ){$exclusion}"
    );
    $params = [":id_factura" => $idFactura];
    if ($idPagoExcluido !== null) {
        $params[":id_pago_excluido"] = $idPagoExcluido;
    }
    $stmt->execute($params);
    return (float) $stmt->fetchColumn();
}

function referenciaPagoDuplicada(PDO $pdo, array $values, ?string $idPago = null): bool
{
    $referencia = trim((string) ($values["referencia"] ?? ""));
    if ($referencia === "" || ($values["estado"] ?? "REGISTRADO") !== "REGISTRADO") {
        return false;
    }

    $exclusion = $idPago === null ? "" : " AND p.id_pago <> :id_pago";
    $stmt = $pdo->prepare(
        "SELECT 1 FROM pago p
         WHERE p.id_factura = :id_factura
           AND p.referencia = :referencia
           AND p.estado = 'REGISTRADO'
           AND NOT EXISTS (
               SELECT 1 FROM admin_bajas b
               WHERE b.entidad COLLATE utf8mb4_unicode_ci = 'pagos' COLLATE utf8mb4_unicode_ci
                 AND b.id_registro COLLATE utf8mb4_unicode_ci =
                     CAST(p.id_pago AS CHAR) COLLATE utf8mb4_unicode_ci
           ){$exclusion}
         LIMIT 1"
    );
    $params = [
        ":id_factura" => $values["id_factura"],
        ":referencia" => $referencia,
    ];
    if ($idPago !== null) {
        $params[":id_pago"] = $idPago;
    }
    $stmt->execute($params);
    return (bool) $stmt->fetchColumn();
}

function actualizarSaldoFactura(PDO $pdo, string $idFactura): void
{
    $factura = obtenerFacturaBloqueada($pdo, $idFactura);
    if (!$factura || $factura["estado"] === "ANULADA") {
        return;
    }

    $saldo = max(0, round((float) $factura["total"] - totalPagosRegistrados($pdo, $idFactura), 2));
    $hoy = (new DateTimeImmutable("today", new DateTimeZone("America/Bogota")))->format("Y-m-d");
    $estado = $saldo <= 0
        ? "PAGADA"
        : ((string) $factura["fecha_vencimiento"] < $hoy ? "VENCIDA" : "PENDIENTE");
    $stmt = $pdo->prepare(
        "UPDATE factura SET saldo = :saldo, estado = :estado WHERE id_factura = :id_factura"
    );
    $stmt->execute([
        ":saldo" => number_format($saldo, 2, ".", ""),
        ":estado" => $estado,
        ":id_factura" => $idFactura,
    ]);
}

function obtenerMetadatos(PDO $pdo, string $baseDatos, string $tabla, string $clave): array
{
    $columns = $pdo->prepare(
        "SELECT COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, COLUMN_DEFAULT, EXTRA, DATA_TYPE
         FROM INFORMATION_SCHEMA.COLUMNS
         WHERE TABLE_SCHEMA = :schema AND TABLE_NAME = :table
         ORDER BY ORDINAL_POSITION"
    );
    $columns->execute([":schema" => $baseDatos, ":table" => $tabla]);
    $rows = $columns->fetchAll();

    if (!$rows) {
        throw new RuntimeException("No se encontró la tabla configurada: " . $tabla);
    }

    $foreignKeys = $pdo->prepare(
        "SELECT COLUMN_NAME, REFERENCED_TABLE_NAME, REFERENCED_COLUMN_NAME
         FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
         WHERE TABLE_SCHEMA = :schema AND TABLE_NAME = :table
           AND REFERENCED_TABLE_NAME IS NOT NULL"
    );
    $foreignKeys->execute([":schema" => $baseDatos, ":table" => $tabla]);
    $relations = [];
    foreach ($foreignKeys->fetchAll() as $foreignKey) {
        $relations[$foreignKey["COLUMN_NAME"]] = [
            "table" => $foreignKey["REFERENCED_TABLE_NAME"],
            "column" => $foreignKey["REFERENCED_COLUMN_NAME"]
        ];
    }

    $meta = [];
    foreach ($rows as $column) {
        $name = $column["COLUMN_NAME"];
        if (in_array($name, ["contrasena_hash", "idempotencia_key"], true)) {
            continue;
        }
        $enumValues = [];
        if (str_starts_with(strtolower($column["COLUMN_TYPE"]), "enum(")) {
            preg_match_all("/'((?:[^'\\\\]|\\\\.)*)'/", $column["COLUMN_TYPE"], $matches);
            $enumValues = array_map(
                static fn(string $value): string => stripcslashes($value),
                $matches[1] ?? []
            );
        }

        $meta[] = [
            "name" => $name,
            "type" => $column["DATA_TYPE"],
            "columnType" => $column["COLUMN_TYPE"],
            "nullable" => $column["IS_NULLABLE"] === "YES",
            "default" => $column["COLUMN_DEFAULT"],
            "generated" => str_contains($column["EXTRA"], "auto_increment")
                || str_contains($column["EXTRA"], "DEFAULT_GENERATED")
                || preg_match(
                    "/^CURRENT_TIMESTAMP(?:\\(\\))?$/i",
                    trim((string) $column["COLUMN_DEFAULT"], "'")
                ) === 1
                || $name === "ultimo_acceso"
                || ($tabla === "factura"
                    && in_array($name, [
                        "id_contrato",
                        "id_periodo",
                        "numero",
                        "fecha_servicio_inicio",
                        "fecha_servicio_fin",
                        "es_prorrateada",
                        "dias_facturados",
                        "descripcion",
                        "total",
                        "saldo",
                    ], true)),
            "enum" => $enumValues,
            "relation" => $relations[$name] ?? null
        ];
    }

    return ["columns" => $meta, "primaryKey" => $clave, "relations" => $relations];
}

function obtenerOpcionesRelacion(
    PDO $pdo,
    array $configuracion,
    string $tabla,
    string $columnaClave,
    ?string $entidadContexto = null,
    ?int $idClienteContexto = null,
    string $rolPanel = "ADMINISTRADOR",
    int $idUsuarioPanel = 0
): array
{
    if ($tabla === "usuario" && $rolPanel !== "ADMINISTRADOR") {
        return [];
    }

    $labelCandidates = match ($tabla) {
        "usuario" => ["correo"],
        "cliente" => ["nombres", "numero_cliente"],
        "rol", "plan" => ["nombre"],
        "direccion" => ["direccion", "ciudad"],
        "contrato" => ["cliente_nombre", "cliente_numero", "plan_nombre", "fecha_inicio"],
        "periodo_facturacion" => ["fecha_inicio", "fecha_fin"],
        "factura" => ["numero"],
        "ticket" => ["asunto"],
        "orden_servicio" => ["id_orden", "tipo", "estado"],
        default => [$columnaClave]
    };

    $tableSql = "`" . str_replace("`", "``", $tabla) . "`";
    $keySql = "`" . str_replace("`", "``", $columnaClave) . "`";
    if ($tabla === "contrato") {
        // Para elegir una factura, se identifica el contrato por el cliente y el plan, no por su ID interno.
        $planPrice = $rolPanel === "TECNICO" ? "" : "plan.precio AS plan_precio,";
        $candidateSql = "contrato.id_contrato AS id, contrato.id_cliente AS cliente_id,
            contrato.id_direccion AS direccion_id, cliente.nombres AS cliente_nombre,
            cliente.numero_cliente AS cliente_numero, plan.nombre AS plan_nombre,
            {$planPrice} cliente.tipo_documento, cliente.numero_documento,
            cliente.telefono, cliente.correo, direccion.direccion AS direccion_texto,
            contrato.fecha_inicio";
        $fromSql = "contrato
            INNER JOIN cliente ON cliente.id_cliente = contrato.id_cliente
            INNER JOIN plan ON plan.id_plan = contrato.id_plan
            INNER JOIN direccion ON direccion.id_direccion = contrato.id_direccion";
    } elseif ($tabla === "factura") {
        $labelCandidates = ["numero", "cliente_nombre"];
        $candidateSql = "factura.id_factura AS id, factura.numero, factura.total, factura.saldo,
            factura.estado, cliente.id_cliente AS cliente_id, cliente.nombres AS cliente_nombre";
        $fromSql = "factura
            INNER JOIN contrato ON contrato.id_contrato = factura.id_contrato
            INNER JOIN cliente ON cliente.id_cliente = contrato.id_cliente";
    } elseif ($tabla === "cliente") {
        $candidateSql = "cliente.id_cliente AS id, cliente.nombres, cliente.numero_cliente,
            cliente.tipo_documento, cliente.numero_documento, cliente.telefono, cliente.correo";
        $fromSql = "cliente";
    } elseif ($tabla === "direccion") {
        $candidateSql = "direccion.id_direccion AS id, direccion.direccion, direccion.ciudad,
            direccion.departamento, direccion.referencia, direccion.id_cliente AS cliente_id";
        $fromSql = "direccion";
    } elseif ($tabla === "plan") {
        $candidateSql = "plan.id_plan AS id, plan.nombre, plan.precio, plan.velocidad";
        $fromSql = "plan";
    } elseif ($tabla === "periodo_facturacion") {
        $candidateSql = "periodo_facturacion.id_periodo AS id,
            periodo_facturacion.fecha_inicio, periodo_facturacion.fecha_fin,
            periodo_facturacion.fecha_vencimiento";
        $fromSql = "periodo_facturacion";
    } elseif ($tabla === "orden_servicio") {
        $candidateSql = "orden_servicio.id_orden AS id, orden_servicio.tipo, orden_servicio.estado,
            orden_servicio.id_contrato, contrato.id_cliente AS cliente_id";
        $fromSql = "orden_servicio
            INNER JOIN contrato ON contrato.id_contrato = orden_servicio.id_contrato";
    } else {
        $candidateSql = implode(",", array_map(
            static fn(string $column): string => "`" . str_replace("`", "``", $column) . "`",
            $labelCandidates
        ));
        $fromSql = "{$tableSql}";
    }
    $filters = [];
    $params = [];
    if ($tabla === "rol") {
        $filters[] = "`estado` = 'ACTIVO'";
    }
    if ($tabla === "plan") {
        $filters[] = "plan.estado = 'ACTIVO'";
    }
    if ($rolPanel === "TECNICO") {
        if ($tabla === "cliente") {
            $filters[] = "(
                EXISTS (
                    SELECT 1 FROM ticket ts
                    WHERE ts.id_cliente = cliente.id_cliente
                      AND (ts.id_usuario_responsable = :scope_ticket_user OR ts.id_usuario_responsable IS NULL)
                      AND NOT EXISTS (
                          SELECT 1 FROM admin_bajas bx
                          WHERE bx.entidad COLLATE utf8mb4_unicode_ci = 'tickets' COLLATE utf8mb4_unicode_ci
                            AND bx.id_registro COLLATE utf8mb4_unicode_ci =
                                CAST(ts.id_ticket AS CHAR) COLLATE utf8mb4_unicode_ci
                      )
                )
                OR EXISTS (
                    SELECT 1
                    FROM orden_servicio os
                    INNER JOIN contrato cos ON cos.id_contrato = os.id_contrato
                    WHERE cos.id_cliente = cliente.id_cliente
                      AND (os.id_usuario_tecnico = :scope_order_user OR os.id_usuario_tecnico IS NULL)
                      AND NOT EXISTS (
                          SELECT 1 FROM admin_bajas bx
                          WHERE bx.entidad COLLATE utf8mb4_unicode_ci = 'ordenes' COLLATE utf8mb4_unicode_ci
                            AND bx.id_registro COLLATE utf8mb4_unicode_ci =
                                CAST(os.id_orden AS CHAR) COLLATE utf8mb4_unicode_ci
                      )
                      AND NOT EXISTS (
                          SELECT 1 FROM admin_bajas bx
                          WHERE bx.entidad COLLATE utf8mb4_unicode_ci = 'contratos' COLLATE utf8mb4_unicode_ci
                            AND bx.id_registro COLLATE utf8mb4_unicode_ci =
                                CAST(cos.id_contrato AS CHAR) COLLATE utf8mb4_unicode_ci
                      )
                )
            )";
            $params[":scope_ticket_user"] = $idUsuarioPanel;
            $params[":scope_order_user"] = $idUsuarioPanel;
        } elseif ($tabla === "direccion") {
            $filters[] = "(
                EXISTS (
                    SELECT 1 FROM ticket ts
                    WHERE ts.id_cliente = direccion.id_cliente
                      AND (ts.id_usuario_responsable = :scope_ticket_user OR ts.id_usuario_responsable IS NULL)
                      AND NOT EXISTS (
                          SELECT 1 FROM admin_bajas bx
                          WHERE bx.entidad COLLATE utf8mb4_unicode_ci = 'tickets' COLLATE utf8mb4_unicode_ci
                            AND bx.id_registro COLLATE utf8mb4_unicode_ci =
                                CAST(ts.id_ticket AS CHAR) COLLATE utf8mb4_unicode_ci
                      )
                )
                OR EXISTS (
                    SELECT 1 FROM orden_servicio os
                    WHERE os.id_direccion = direccion.id_direccion
                      AND (os.id_usuario_tecnico = :scope_order_user OR os.id_usuario_tecnico IS NULL)
                      AND NOT EXISTS (
                          SELECT 1 FROM admin_bajas bx
                          WHERE bx.entidad COLLATE utf8mb4_unicode_ci = 'ordenes' COLLATE utf8mb4_unicode_ci
                            AND bx.id_registro COLLATE utf8mb4_unicode_ci =
                                CAST(os.id_orden AS CHAR) COLLATE utf8mb4_unicode_ci
                      )
                )
            )";
            $params[":scope_ticket_user"] = $idUsuarioPanel;
            $params[":scope_order_user"] = $idUsuarioPanel;
        } elseif ($tabla === "contrato") {
            $filters[] = "EXISTS (
                SELECT 1 FROM orden_servicio os
                WHERE os.id_contrato = contrato.id_contrato
                  AND (os.id_usuario_tecnico = :scope_order_user OR os.id_usuario_tecnico IS NULL)
                  AND NOT EXISTS (
                      SELECT 1 FROM admin_bajas bx
                      WHERE bx.entidad COLLATE utf8mb4_unicode_ci = 'ordenes' COLLATE utf8mb4_unicode_ci
                        AND bx.id_registro COLLATE utf8mb4_unicode_ci =
                            CAST(os.id_orden AS CHAR) COLLATE utf8mb4_unicode_ci
                  )
            )";
            $params[":scope_order_user"] = $idUsuarioPanel;
        } elseif ($tabla === "ticket") {
            $filters[] = "(ticket.id_usuario_responsable = :scope_ticket_user OR ticket.id_usuario_responsable IS NULL)";
            $params[":scope_ticket_user"] = $idUsuarioPanel;
        } elseif ($tabla === "orden_servicio") {
            $filters[] = "(orden_servicio.id_usuario_tecnico = :scope_order_user OR orden_servicio.id_usuario_tecnico IS NULL)";
            $params[":scope_order_user"] = $idUsuarioPanel;
        }
    } elseif ($rolPanel === "ASESOR_COMERCIAL" && $tabla === "ticket") {
        $filters[] = "(ticket.id_usuario_responsable = :scope_ticket_user OR ticket.id_usuario_responsable IS NULL)";
        $params[":scope_ticket_user"] = $idUsuarioPanel;
    }
    foreach ($configuracion as $entity => $definition) {
        if ($definition["tabla"] === $tabla && $definition["archivable"]) {
            $filters[] = "NOT EXISTS (
                SELECT 1 FROM admin_bajas b
                WHERE b.entidad COLLATE utf8mb4_unicode_ci = :archive_entity COLLATE utf8mb4_unicode_ci
                  AND b.id_registro COLLATE utf8mb4_unicode_ci =
                      CAST({$tableSql}.{$keySql} AS CHAR) COLLATE utf8mb4_unicode_ci
            )";
            $params[":archive_entity"] = $entity;
            break;
        }
    }
    $where = $filters ? " WHERE " . implode(" AND ", $filters) : "";
    $query = $pdo->prepare(
        "SELECT " . (in_array(
            $tabla,
            ["contrato", "factura", "cliente", "direccion", "plan", "periodo_facturacion"],
            true
        )
            ? $candidateSql
            : "{$keySql} AS id, {$candidateSql}")
        . " FROM {$fromSql}{$where} ORDER BY {$tableSql}.{$keySql} ASC LIMIT 1000"
    );
    $query->execute($params);
    $options = [];

    foreach ($query->fetchAll() as $row) {
        $labels = [];
        foreach ($labelCandidates as $candidate) {
            if (isset($row[$candidate]) && (string) $row[$candidate] !== "") {
                $labels[] = (string) $row[$candidate];
            }
        }
        $details = match ($tabla) {
            "cliente" => [
                "nombres" => $row["nombres"],
                "numero_cliente" => $row["numero_cliente"],
                "tipo_documento" => $row["tipo_documento"],
                "numero_documento" => $row["numero_documento"],
                "telefono" => $row["telefono"],
                "correo" => $row["correo"],
            ],
            "direccion" => [
                "cliente_id" => $row["cliente_id"],
                "direccion" => $row["direccion"],
                "ciudad" => $row["ciudad"],
                "departamento" => $row["departamento"],
                "referencia" => $row["referencia"],
            ],
            "contrato" => [
                "cliente_id" => $row["cliente_id"],
                "direccion_id" => $row["direccion_id"],
                "cliente_nombre" => $row["cliente_nombre"],
                "cliente_numero" => $row["cliente_numero"],
                "tipo_documento" => $row["tipo_documento"],
                "numero_documento" => $row["numero_documento"],
                "telefono" => $row["telefono"],
                "correo" => $row["correo"],
                "direccion" => $row["direccion_texto"],
                "plan_nombre" => $row["plan_nombre"],
            ],
            "factura" => [
                "cliente_nombre" => $row["cliente_nombre"],
                "total" => $row["total"],
                "saldo" => $row["saldo"],
                "estado" => $row["estado"],
            ],
            "plan" => [
                "precio" => $row["precio"],
                "velocidad" => $row["velocidad"],
            ],
            "periodo_facturacion" => [
                "fecha_vencimiento" => $row["fecha_vencimiento"],
            ],
            default => [],
        };
        if ($tabla === "contrato" && $rolPanel !== "TECNICO") {
            $details["plan_precio"] = $row["plan_precio"] ?? null;
        }
        $options[] = [
            "value" => $row["id"],
            "label" => implode(" · ", $labels),
            "details" => $details,
        ];
    }

    if ($idClienteContexto !== null) {
        $allowedIds = null;
        if ($tabla === "cliente") {
            $allowedIds = [(string) $idClienteContexto];
        } elseif ($tabla === "usuario" && $entidadContexto === "notificaciones") {
            $user = $pdo->prepare("SELECT id_usuario FROM cliente WHERE id_cliente = :id_cliente");
            $user->execute([":id_cliente" => $idClienteContexto]);
            $userId = $user->fetchColumn();
            $allowedIds = $userId === false || $userId === null ? [] : [(string) $userId];
        } elseif ($tabla === "plan" && $entidadContexto === "contratos") {
            // Los planes son un catálogo independiente y se pueden contratar para un cliente nuevo.
            $allowedIds = null;
        } else {
            $relationEntity = match ($tabla) {
                "direccion" => "direcciones",
                "contrato" => "contratos",
                "ticket" => "tickets",
                "orden_servicio" => "ordenes",
                "factura" => "facturas",
                default => null
            };
            $relationDefinition = $relationEntity === null ? null : ($configuracion[$relationEntity] ?? null);
            $relationFilter = $relationEntity === null ? null : filtroClienteEntidad($relationEntity);
            if ($relationDefinition !== null && $relationFilter !== null) {
                $relationTable = $relationDefinition["tabla"];
                $relationKey = $relationDefinition["clave"];
                $relatedRows = $pdo->prepare(
                    "SELECT t.`{$relationKey}` FROM `{$relationTable}` t WHERE {$relationFilter}"
                );
                $relatedRows->execute(parametrosFiltroCliente($relationEntity, $idClienteContexto));
                $allowedIds = array_map("strval", $relatedRows->fetchAll(PDO::FETCH_COLUMN));
            }
        }

        if ($allowedIds !== null) {
            $allowedLookup = array_fill_keys($allowedIds, true);
            $options = array_values(array_filter(
                $options,
                static fn(array $option): bool => isset($allowedLookup[(string) $option["value"]])
            ));
        }
    }

    return $options;
}

function transicionTicketPermitida(string $anterior, string $nuevo): bool
{
    $transiciones = [
        "ABIERTO" => ["EN_PROCESO", "PENDIENTE", "CERRADO"],
        "EN_PROCESO" => ["PENDIENTE", "CERRADO"],
        "PENDIENTE" => ["EN_PROCESO", "CERRADO"],
        "CERRADO" => ["ABIERTO"],
    ];
    return in_array($nuevo, $transiciones[$anterior] ?? [], true);
}

function transicionOrdenPermitida(string $anterior, string $nuevo): bool
{
    $transiciones = [
        "PENDIENTE" => ["PROGRAMADA", "CANCELADA"],
        "PROGRAMADA" => ["EN_PROCESO", "REPROGRAMADA", "CANCELADA"],
        "EN_PROCESO" => ["CERRADA", "REPROGRAMADA"],
        "REPROGRAMADA" => ["PROGRAMADA", "EN_PROCESO", "CANCELADA"],
        "CERRADA" => [],
        "CANCELADA" => [],
    ];
    return in_array($nuevo, $transiciones[$anterior] ?? [], true);
}

function mensajeNotificacionTicket(string $estado): string
{
    return match ($estado) {
        "ABIERTO" => "Tu ticket fue recibido correctamente.",
        "EN_PROCESO" => "Estamos trabajando en tu solicitud.",
        "PENDIENTE" => "Necesitamos información adicional para continuar.",
        "CERRADO" => "La gestión de tu ticket fue cerrada.",
        default => throw new InvalidArgumentException("Estado de ticket no válido"),
    };
}

try {
    $metadata = obtenerMetadatos($pdo, $baseDatos, $tabla, $clave);
    $method = $_SERVER["REQUEST_METHOD"];

    if ($entidad === "periodos" && $method === "POST") {
        responder(["error" => "Los períodos se generan automáticamente desde un ciclo de facturación"], 405);
    }
    if ($entidad === "facturas" && $method === "POST" && $operacion === "crear") {
        responder(["error" => "Usa la vista previa de Generar Facturas para crear facturas"], 405);
    }

    if ($method === "GET" && $operacion === "meta") {
        foreach ($metadata["columns"] as &$column) {
            $column["creatable"] = campoCreableAdministrativo($rolPanel, $entidad, $column["name"]);
            $column["editable"] = campoEditableAdministrativo($rolPanel, $entidad, $column["name"]);
            if ($column["relation"] !== null) {
                $relation = $column["relation"];
                $column["options"] = obtenerOpcionesRelacion(
                    $pdo,
                    $configuracion,
                    $relation["table"],
                    $relation["column"],
                    $entidad,
                    $idClienteContexto,
                    $rolPanel,
                    $idUsuarioPanel
                );
            } else {
                $column["options"] = [];
            }
        }
        unset($column);
        responder([
            "entidad" => $entidad,
            "titulo" => $definicion["titulo"],
            "clave" => $clave,
            "soloLectura" => !$permisosEntidad["crear"] && !$permisosEntidad["editar"],
            "archivable" => $definicion["archivable"] && $permisosEntidad["archivar"],
            "permisos" => $permisosEntidad,
            "columnas" => $metadata["columns"]
        ]);
    }

    if ($method === "GET" && $operacion === "listar") {
        $archivados = ($_GET["archivados"] ?? "0") === "1";
        if ($archivados && !$permisosEntidad["archivar"]) {
            responder(["error" => "No tienes permiso para consultar registros desactivados"], 403);
        }
        $columns = array_column($metadata["columns"], "name");
        $select = implode(", ", array_map(
            static fn(string $name): string => "t.`" . str_replace("`", "``", $name) . "`",
            $columns
        ));
        $keySql = "t.`" . str_replace("`", "``", $clave) . "`";
        $archiveFilter = !$definicion["archivable"]
            ? "1 = 1"
            : ($archivados
                ? "1 = 1"
                : "NOT EXISTS (
                    SELECT 1 FROM admin_bajas b
                    WHERE b.entidad COLLATE utf8mb4_unicode_ci = :archive_entity COLLATE utf8mb4_unicode_ci
                      AND b.id_registro COLLATE utf8mb4_unicode_ci =
                          CAST({$keySql} AS CHAR) COLLATE utf8mb4_unicode_ci
                )");
        $sql = "SELECT {$select}" . ($archivados && $definicion["archivable"]
            ? ", b.fecha_baja, b.estado_anterior"
            : "") . " FROM `{$tabla}` t";
        if ($archivados && $definicion["archivable"]) {
            $sql .= " INNER JOIN admin_bajas b
                ON b.entidad COLLATE utf8mb4_unicode_ci = :archive_entity COLLATE utf8mb4_unicode_ci
                AND b.id_registro COLLATE utf8mb4_unicode_ci =
                    CAST({$keySql} AS CHAR) COLLATE utf8mb4_unicode_ci";
        }
        $customerFilter = $idClienteContexto === null
            ? ""
            : " AND (" . filtroClienteEntidad($entidad) . ")";
        $roleScope = filtroAlcanceAdministrativo($rolPanel, $entidad);
        $roleFilter = $roleScope === null ? "" : " AND ({$roleScope})";
        $searchFilter = "";
        $searchValue = $_GET["buscar"] ?? "";
        if (!is_string($searchValue)) {
            responder(["error" => "El criterio de búsqueda no es válido"], 400);
        }
        $search = trim($searchValue);
        $params = [];
        if ($definicion["archivable"]) {
            $params[":archive_entity"] = $entidad;
        }
        if ($idClienteContexto !== null) {
            $params = array_merge($params, parametrosFiltroCliente($entidad, $idClienteContexto));
        }
        $params = array_merge($params, parametrosAlcanceAdministrativo($rolPanel, $entidad, $idUsuarioPanel));
        if ($entidad === "clientes" && $search !== "") {
            $searchFilter = " AND (
                CAST(t.id_cliente AS CHAR) LIKE :buscar_id
                OR t.numero_cliente LIKE :buscar_numero
                OR t.tipo_documento LIKE :buscar_tipo_documento
                OR t.numero_documento LIKE :buscar_documento
                OR t.nombres LIKE :buscar_nombre
                OR t.telefono LIKE :buscar_telefono
                OR t.correo LIKE :buscar_correo
                OR EXISTS (
                    SELECT 1 FROM direccion d
                    WHERE d.id_cliente = t.id_cliente
                      AND CONCAT_WS(' ', d.direccion, d.ciudad, d.departamento, d.referencia)
                          LIKE :buscar_direccion
                )
            )";
            $term = "%" . $search . "%";
            foreach (["id", "numero", "tipo_documento", "documento", "nombre", "telefono", "correo", "direccion"] as $field) {
                $params[":buscar_" . $field] = $term;
            }
        }
        $listLimit = $idClienteContexto === null ? " LIMIT 1000" : "";
        $sql .= " WHERE {$archiveFilter}{$customerFilter}{$roleFilter}{$searchFilter} ORDER BY {$keySql} ASC{$listLimit}";
        $stmt = $pdo->prepare($sql);
        $stmt->execute($params);
        responder(["registros" => $stmt->fetchAll()]);
    }

    $data = json_decode(file_get_contents("php://input"), true);
    $id = is_array($data) && isset($data["id"]) ? trim((string) $data["id"]) : "";
    if ($method === "POST") {
        $action = match ($operacion) {
            "crear" => "crear",
            "editar" => "editar",
            "eliminar", "reactivar", "eliminar_permanentemente" => "archivar",
            default => null,
        };
        if ($action !== null && !$permisosEntidad[$action]) {
            responder(["error" => "No tienes permiso para realizar esta acción"], 403);
        }
    }
    $idempotenciaPago = null;
    if ($method === "POST" && $operacion === "crear" && $tabla === "pago") {
        $idempotenciaPago = is_array($data) && is_string($data["idempotencia_key"] ?? null)
            ? trim($data["idempotencia_key"])
            : "";
        if (!preg_match(
            '/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i',
            $idempotenciaPago
        )) {
            responder(["error" => "La clave de idempotencia del pago no es válida"], 400);
        }
    }
    if ($idClienteContexto !== null
        && in_array($entidad, ["planes", "periodos"], true)
        && $method === "POST") {
        responder(["error" => "Este catálogo solo se puede consultar desde el detalle del cliente"], 405);
    }

    if ($method === "POST" && $operacion === "crear") {
        if (!$definicion["editable"] || !is_array($data)) {
            responder(["error" => "Esta tabla no permite crear registros"], 405);
        }
        $input = is_array($data["datos"] ?? null) ? $data["datos"] : [];
        if ($tabla === "cliente") {
            // Crear un cliente desde esta pantalla también crea su cuenta de acceso con rol CLIENTE.
            $password = is_string($data["contrasena"] ?? null) ? $data["contrasena"] : "";
            $correo = is_string($input["correo"] ?? null) ? trim($input["correo"]) : "";
            $direccion = is_array($data["direccion"] ?? null) ? $data["direccion"] : [];
            if (strlen($password) < 8) {
                responder(["error" => "La contraseña debe tener al menos 8 caracteres"], 400);
            }
            if (!filter_var($correo, FILTER_VALIDATE_EMAIL)) {
                responder(["error" => "Ingresa un correo válido para el cliente"], 400);
            }
            foreach (["direccion", "ciudad", "departamento"] as $requiredAddressField) {
                if (!is_string($direccion[$requiredAddressField] ?? null)
                    || trim($direccion[$requiredAddressField]) === "") {
                    responder([
                        "error" => "Completa la información de dirección del cliente",
                        "campo" => $requiredAddressField,
                    ], 400);
                }
            }
            unset($input["id_usuario"]);
            unset($input["numero_cliente"]);
        }
        if ($tabla === "usuario") {
            $password = is_string($data["contrasena"] ?? null) ? $data["contrasena"] : "";
            if (strlen($password) < 8) {
                responder(["error" => "La contraseña debe tener al menos 8 caracteres"], 400);
            }
            $input["contrasena_hash"] = password_hash($password, PASSWORD_DEFAULT);
        }
        $columns = array_column($metadata["columns"], null, "name");
        $values = [];
        foreach ($input as $field => $value) {
            if (!campoCreableAdministrativo($rolPanel, $entidad, (string) $field)) {
                responder(["error" => "No tienes permiso para definir el campo " . $field], 403);
            }
            if ($tabla === "ticket" && in_array($field, ["estado", "fecha_cierre"], true)) {
                responder(["error" => "El estado y la fecha de cierre del ticket se gestionan desde su seguimiento"], 400);
            }
            if ($field === "contrasena_hash") {
                if ($tabla === "usuario") {
                    $values[$field] = $value;
                    continue;
                }
                continue;
            }
            $fechaPagoEditable = $tabla === "pago" && $field === "fecha";
            if (!isset($columns[$field])
                || ($columns[$field]["generated"] && !$fechaPagoEditable)) {
                responder(["error" => "Campo no permitido: " . $field], 400);
            }
            if (($value === "" || (is_string($value) && trim($value) === ""))
                && $columns[$field]["nullable"]) {
                $values[$field] = null;
            } elseif (($value === "" || (is_string($value) && trim($value) === ""))
                && $columns[$field]["default"] !== null) {
                unset($values[$field]);
            } elseif ($value === "" || (is_string($value) && trim($value) === "")) {
                responder(["error" => "El campo " . $field . " es obligatorio", "campo" => $field], 400);
            } else {
                $values[$field] = normalizarValor($columns[$field], $value);
                validarValorEntradaFormulario(
                    $tabla,
                    $field,
                    $values[$field],
                    $columns[$field],
                    array_merge($values, $input),
                    !$columns[$field]["nullable"]
                        && $columns[$field]["default"] === null
                        && !$columns[$field]["generated"]
                );
            }
        }
        if ($tabla === "interaccion") {
            $values["id_usuario"] = $idUsuarioPanel;
        }
        if ($tabla === "ticket" && $rolPanel === "ASESOR_COMERCIAL") {
            $values["id_usuario_responsable"] = $idUsuarioPanel;
        }
        foreach ($metadata["columns"] as $column) {
            if ($column["name"] === $clave
                || $column["name"] === "contrasena_hash"
                || ($tabla === "cliente" && $column["name"] === "numero_cliente")) {
                continue;
            }
            if (!$column["nullable"] && $column["default"] === null && !array_key_exists($column["name"], $values)) {
                responder(["error" => "El campo " . $column["name"] . " es obligatorio", "campo" => $column["name"]], 400);
            }
        }
        validarFechaCreacion($entidad, $values);
        validarRestriccionesEntidad($entidad, $values);
        validarRelacionesEntidad($pdo, $entidad, $values, $rolPanel, $idUsuarioPanel);
        if ($tabla === "pago") {
            $valorPago = $values["valor"] ?? null;
            if (!montoMonetarioValido($valorPago)) {
                responder(["error" => "El valor del pago debe ser mayor que cero"], 400);
            }
        }
        if (!$values) {
            responder(["error" => "No se recibieron campos para crear el registro"], 400);
        }
        if ($tabla === "pago") {
            $values["idempotencia_key"] = $idempotenciaPago;
        }
        $rolClienteId = null;
        if ($tabla === "cliente") {
            $role = $pdo->prepare(
                "SELECT id_rol FROM rol
                 WHERE nombre = 'CLIENTE' AND estado = 'ACTIVO'
                 LIMIT 1"
            );
            $role->execute();
            $rolClienteId = $role->fetchColumn();
            if (!$rolClienteId) {
                responder(["error" => "No existe un rol CLIENTE activo"], 409);
            }
        }
        $names = array_keys($values);
        $fieldsSql = implode(", ", array_map(static fn(string $name): string => "`{$name}`", $names));
        $paramsSql = implode(", ", array_map(static fn(string $name): string => ":" . $name, $names));
        $pdo->beginTransaction();
        if ($tabla === "factura") {
            $idContratoFactura = (string) ($values["id_contrato"] ?? "");
            $idPeriodoFactura = (string) ($values["id_periodo"] ?? "");
            if ($idContratoFactura === "" || $idPeriodoFactura === ""
                || !bloquearContratoFactura($pdo, $idContratoFactura)) {
                $pdo->rollBack();
                responder(["error" => "Selecciona un contrato válido para la factura"], 400);
            }
            $cicloPeriodo = $pdo->prepare(
                "SELECT c.dias_vencimiento, c.prorratear_primer_mes, c.estado,
                        p.fecha_inicio AS periodo_inicio, p.fecha_fin AS periodo_fin,
                        co.fecha_inicio AS fecha_activacion, pl.precio, pl.nombre AS plan_nombre
                 FROM periodo_facturacion p
                 INNER JOIN ciclo_facturacion c ON c.id_ciclo = p.id_ciclo
                 INNER JOIN contrato co ON co.id_contrato = :id_contrato
                 INNER JOIN plan pl ON pl.id_plan = co.id_plan
                 WHERE p.id_periodo = :id_periodo
                 FOR UPDATE"
            );
            $cicloPeriodo->execute([
                ":id_contrato" => $idContratoFactura,
                ":id_periodo" => $idPeriodoFactura,
            ]);
            $reglaPeriodo = $cicloPeriodo->fetch();
            if (!$reglaPeriodo || $reglaPeriodo["estado"] !== "ACTIVO") {
                $pdo->rollBack();
                responder(["error" => "Selecciona un período de un ciclo activo"], 409);
            }
            $servicioFactura = calcularServicioFactura(
                (string) $reglaPeriodo["fecha_activacion"],
                (string) $reglaPeriodo["periodo_inicio"],
                (string) $reglaPeriodo["periodo_fin"],
                (int) $reglaPeriodo["prorratear_primer_mes"],
                (float) $reglaPeriodo["precio"]
            );
            if ($servicioFactura === null) {
                $pdo->rollBack();
                responder(["error" => "El ciclo no permite facturar parcialmente el primer período"], 409);
            }
            $values["numero"] = generarNumeroFactura(
                $pdo,
                $idContratoFactura,
                (string) $reglaPeriodo["periodo_inicio"]
            );
            $values["fecha_servicio_inicio"] = $servicioFactura["fecha_servicio_inicio"];
            $values["fecha_servicio_fin"] = $servicioFactura["fecha_servicio_fin"];
            $values["es_prorrateada"] = $servicioFactura["es_prorrateada"];
            $values["dias_facturados"] = $servicioFactura["dias_facturados"];
            $values["descripcion"] = descripcionFactura($reglaPeriodo["plan_nombre"], $servicioFactura);
            $values["total"] = $servicioFactura["total"];
            $values["saldo"] = $servicioFactura["total"];
            if (empty($values["fecha_vencimiento"])) {
                $values["fecha_vencimiento"] = fechaVencimientoPeriodo(
                    (string) $values["fecha_emision"],
                    (int) $reglaPeriodo["dias_vencimiento"],
                    (string) $reglaPeriodo["periodo_fin"]
                );
            }
            if (existeFacturaParaPeriodo($pdo, $idContratoFactura, $idPeriodoFactura)) {
                $pdo->rollBack();
                responder(["error" => "El contrato ya tiene una factura para días solapados"], 409);
            }
        }
        $names = array_keys($values);
        $fieldsSql = implode(", ", array_map(static fn(string $name): string => "`{$name}`", $names));
        $paramsSql = implode(", ", array_map(static fn(string $name): string => ":" . $name, $names));
        if ($tabla === "pago") {
            $idFacturaPago = (string) ($values["id_factura"] ?? "");
            $facturaPago = $idFacturaPago === "" ? false : obtenerFacturaBloqueada($pdo, $idFacturaPago);
            if (!$facturaPago) {
                $pdo->rollBack();
                responder(["error" => "Selecciona una factura válida que admita pagos"], 409);
            }
            $pagoExistente = pagoPorClaveIdempotencia($pdo, $idempotenciaPago);
            if ($pagoExistente) {
                if ((int) $pagoExistente["archivado"] === 1
                    || !pagoCoincideConSolicitud($pagoExistente, $values)) {
                    $pdo->rollBack();
                    responder(["error" => "La clave de idempotencia ya se usó con otra solicitud"], 409);
                }
                $pdo->commit();
                responder(["success" => true, "id" => (string) $pagoExistente["id_pago"], "repetido" => true]);
            }
            if ($facturaPago["estado"] === "ANULADA") {
                $pdo->rollBack();
                responder(["error" => "Selecciona una factura válida que admita pagos"], 409);
            }
            if (($values["estado"] ?? "REGISTRADO") === "REGISTRADO") {
                if (!in_array($facturaPago["estado"], ["PENDIENTE", "VENCIDA"], true)) {
                    $pdo->rollBack();
                    responder(["error" => "La factura no admite nuevos pagos"], 409);
                }
                $saldoReal = max(
                    0,
                    round((float) $facturaPago["total"] - totalPagosRegistrados($pdo, $idFacturaPago), 2)
                );
                if ((float) $values["valor"] > $saldoReal) {
                    $pdo->rollBack();
                    responder(["error" => "El pago supera el saldo pendiente de la factura"], 409);
                }
                if (referenciaPagoDuplicada($pdo, $values)) {
                    $pdo->rollBack();
                    responder(["error" => "Ya existe un pago registrado con esa referencia para la factura"], 409);
                }
            }
        }
        if ($tabla === "cliente") {
            $userInsert = $pdo->prepare(
                "INSERT INTO usuario (id_rol, correo, contrasena_hash, estado)
                 VALUES (:id_rol, :correo, :contrasena_hash, 'ACTIVO')"
            );
            $userInsert->execute([
                ":id_rol" => $rolClienteId,
                ":correo" => $correo,
                ":contrasena_hash" => password_hash($password, PASSWORD_DEFAULT)
            ]);
            $values["id_usuario"] = (string) $pdo->lastInsertId();
            $values["numero_cliente"] = "TMP-" . bin2hex(random_bytes(12));
            $names = array_keys($values);
            $fieldsSql = implode(", ", array_map(static fn(string $name): string => "`{$name}`", $names));
            $paramsSql = implode(", ", array_map(static fn(string $name): string => ":" . $name, $names));
        }
        $stmt = $pdo->prepare("INSERT INTO `{$tabla}` ({$fieldsSql}) VALUES ({$paramsSql})");
        $stmt->execute(array_combine(
            array_map(static fn(string $name): string => ":" . $name, $names),
            array_values($values)
        ));
        $newId = (string) $pdo->lastInsertId();
        if ($tabla === "cliente") {
            $numeroCliente = generarNumeroCliente($pdo, $newId);
            $numberUpdate = $pdo->prepare(
                "UPDATE cliente SET numero_cliente = :numero_cliente WHERE id_cliente = :id_cliente"
            );
            $numberUpdate->execute([
                ":numero_cliente" => $numeroCliente,
                ":id_cliente" => $newId,
            ]);
            $values["numero_cliente"] = $numeroCliente;
            $addressInsert = $pdo->prepare(
                "INSERT INTO direccion
                    (id_cliente, direccion, ciudad, departamento, referencia, estado)
                 VALUES
                    (:id_cliente, :direccion, :ciudad, :departamento, :referencia, 'ACTIVA')"
            );
            $addressInsert->execute([
                ":id_cliente" => $newId,
                ":direccion" => trim($direccion["direccion"]),
                ":ciudad" => trim($direccion["ciudad"]),
                ":departamento" => trim($direccion["departamento"]),
                ":referencia" => isset($direccion["referencia"]) && trim((string) $direccion["referencia"]) !== ""
                    ? trim((string) $direccion["referencia"])
                    : null,
            ]);
        }
        if ($idClienteContexto !== null
            && !registroPerteneceACliente($pdo, $entidad, $tabla, $clave, $newId, $idClienteContexto)) {
            $pdo->rollBack();
            responder(["error" => "El registro no quedó asociado al cliente seleccionado"], 409);
        }
        if ($tabla === "pago" && ($values["estado"] ?? "REGISTRADO") === "REGISTRADO") {
            actualizarSaldoFactura($pdo, (string) $values["id_factura"]);
        }

        if ($tabla === "cliente") {
            auditar($pdo, "usuario", (string) $values["id_usuario"], "CREAR", [
                "correo" => $correo,
                "id_rol" => $rolClienteId
            ]);
        }

        if ($tabla === "usuario") {
            $role = $pdo->prepare("SELECT nombre FROM rol WHERE id_rol = :id_rol");
            $role->execute([":id_rol" => $values["id_rol"]]);
            if ($role->fetchColumn() === "CLIENTE") {
                $client = is_array($data["cliente"] ?? null) ? $data["cliente"] : [];
                $direccion = is_array($data["direccion"] ?? null) ? $data["direccion"] : [];
                $requiredClientFields = ["tipo_documento", "numero_documento", "nombres"];
                foreach ($requiredClientFields as $requiredField) {
                    if (!is_string($client[$requiredField] ?? null) || trim($client[$requiredField]) === "") {
                        $pdo->rollBack();
                        responder([
                            "error" => "Completa los datos requeridos del perfil cliente: " . $requiredField,
                            "campo" => $requiredField,
                        ], 400);
                    }
                }
                foreach (["direccion", "ciudad", "departamento"] as $requiredAddressField) {
                    if (!is_string($direccion[$requiredAddressField] ?? null)
                        || trim($direccion[$requiredAddressField]) === "") {
                        $pdo->rollBack();
                        responder([
                            "error" => "Completa la información de dirección del cliente",
                            "campo" => $requiredAddressField,
                        ], 400);
                    }
                }
                if (!in_array($client["tipo_documento"], ["CC", "CE", "NIT", "TI", "PASAPORTE", "OTRO"], true)) {
                    $pdo->rollBack();
                    responder(["error" => "El tipo de documento no es válido", "campo" => "tipo_documento"], 400);
                }
                $clientFields = [
                    "numero_documento" => ["type" => "varchar", "columnType" => "varchar(30)"],
                    "nombres" => ["type" => "varchar", "columnType" => "varchar(120)"],
                    "telefono" => ["type" => "varchar", "columnType" => "varchar(30)"],
                ];
                foreach ($clientFields as $field => $column) {
                    $value = trim((string) ($client[$field] ?? ""));
                    if ($value === "" && $field === "telefono") {
                        $client[$field] = null;
                        continue;
                    }
                    $error = errorCampoFormulario("cliente", $field, $value, $column, $client);
                    if ($error !== null) {
                        $pdo->rollBack();
                        responder(["error" => $error, "campo" => $field], 400);
                    }
                    $client[$field] = $value;
                }
                $clientInsert = $pdo->prepare(
                    "INSERT INTO cliente
                        (id_usuario, numero_cliente, tipo_documento, numero_documento, nombres, telefono, correo, estado)
                     VALUES
                        (:id_usuario, :numero_cliente, :tipo_documento, :numero_documento, :nombres, :telefono, :correo, 'ACTIVO')"
                );
                $numeroClienteTemporal = "TMP-" . bin2hex(random_bytes(12));
                $clientInsert->execute([
                    ":id_usuario" => $newId,
                    ":numero_cliente" => $numeroClienteTemporal,
                    ":tipo_documento" => trim($client["tipo_documento"]),
                    ":numero_documento" => trim($client["numero_documento"]),
                    ":nombres" => trim($client["nombres"]),
                    ":telefono" => trim((string) ($client["telefono"] ?? "")) ?: null,
                    ":correo" => $values["correo"]
                ]);
                $newClientId = (string) $pdo->lastInsertId();
                $numeroCliente = generarNumeroCliente($pdo, $newClientId);
                $numberUpdate = $pdo->prepare(
                    "UPDATE cliente SET numero_cliente = :numero_cliente WHERE id_cliente = :id_cliente"
                );
                $numberUpdate->execute([
                    ":numero_cliente" => $numeroCliente,
                    ":id_cliente" => $newClientId,
                ]);
                $addressInsert = $pdo->prepare(
                    "INSERT INTO direccion
                        (id_cliente, direccion, ciudad, departamento, referencia, estado)
                     VALUES
                        (:id_cliente, :direccion, :ciudad, :departamento, :referencia, 'ACTIVA')"
                );
                $addressInsert->execute([
                    ":id_cliente" => $newClientId,
                    ":direccion" => trim($direccion["direccion"]),
                    ":ciudad" => trim($direccion["ciudad"]),
                    ":departamento" => trim($direccion["departamento"]),
                    ":referencia" => isset($direccion["referencia"]) && trim((string) $direccion["referencia"]) !== ""
                        ? trim((string) $direccion["referencia"])
                        : null,
                ]);
                auditar($pdo, "cliente", $newClientId, "CREAR", [
                    "id_usuario" => $newId,
                    "numero_cliente" => $numeroCliente
                ]);
            }
        }
        unset($values["idempotencia_key"]);
        unset($values["contrasena_hash"]);
        auditar($pdo, $tabla, $newId, "CREAR", $values);
        $pdo->commit();
        responder(["success" => true, "id" => $newId], 201);
    }

    if ($method === "POST" && $operacion === "editar") {
        if (!$definicion["editable"] || $id === "" || !is_array($data)
            || !is_array($data["datos"] ?? null)) {
            responder(["error" => "No se puede editar este registro"], 400);
        }
        $input = $data["datos"];
        $validationContext = $input;
        if ($tabla === "cliente" && array_key_exists("numero_documento", $input)
            && !array_key_exists("tipo_documento", $input)) {
            $documentTypeStmt = $pdo->prepare(
                "SELECT tipo_documento FROM cliente WHERE id_cliente = :id_cliente"
            );
            $documentTypeStmt->execute([":id_cliente" => $id]);
            $validationContext["tipo_documento"] = $documentTypeStmt->fetchColumn() ?: "";
        }
        $gestionTicket = $tabla === "ticket" && ($data["gestion_ticket"] ?? false) === true;
        $observacionTicket = "";
        $observacionOrden = "";
        if ($tabla === "ticket" && $gestionTicket) {
            $observacion = $data["observacion_gestion"] ?? "";
            if (!is_string($observacion) || mb_strlen($observacion) > 5000) {
                responder(["error" => "La observación debe tener hasta 5000 caracteres"], 400);
            }
            $observacionTicket = trim($observacion);
            if ($observacionTicket === "") {
                responder(["error" => "Describe la gestión para guardarla en el historial del ticket"], 400);
            }
            if (array_diff(array_keys($input), ["estado"])) {
                responder(["error" => "La gestión del ticket solo puede actualizar su estado"], 400);
            }
            if (!array_key_exists("estado", $input)) {
                responder(["error" => "Selecciona un estado para el ticket"], 400);
            }
            if (!is_string($input["estado"])) {
                responder(["error" => "El estado seleccionado no es válido"], 400);
            }
        }
        if ($tabla === "orden_servicio") {
            $observacion = $data["observacion_gestion"] ?? "";
            if (!is_string($observacion) || mb_strlen($observacion) > 5000) {
                responder(["error" => "La observación debe tener hasta 5000 caracteres"], 400);
            }
            $observacionOrden = trim($observacion);
            if ($observacionOrden === "") {
                responder(["error" => "Describe el cambio realizado para guardarlo en el historial de la orden"], 400);
            }
        }
        if ($tabla === "rol" && ($input["estado"] ?? null) === "INACTIVO") {
            $activeAdmins = $pdo->prepare(
                "SELECT COUNT(*)
                 FROM usuario u
                 INNER JOIN rol r ON r.id_rol = u.id_rol
                 WHERE r.id_rol = :role_id
                   AND r.nombre = 'ADMINISTRADOR'
                   AND u.estado = 'ACTIVO'"
            );
            $activeAdmins->execute([":role_id" => $id]);
            if ((int) $activeAdmins->fetchColumn() > 0) {
                responder(["error" => "No puedes desactivar el rol mientras haya administradores activos"], 409);
            }
        }
        if ($tabla === "usuario" && $id === (string) $_SESSION["id_usuario"]) {
            $currentRole = $pdo->prepare("SELECT id_rol FROM usuario WHERE id_usuario = :id");
            $currentRole->execute([":id" => $_SESSION["id_usuario"]]);
            if (($input["estado"] ?? "ACTIVO") !== "ACTIVO"
                || (isset($input["id_rol"])
                    && (int) $input["id_rol"] !== (int) $currentRole->fetchColumn())) {
                responder(["error" => "No puedes desactivar ni cambiar el rol de tu propia cuenta"], 400);
            }
        }
        if ($tabla === "usuario" && isset($data["contrasena"]) && $data["contrasena"] !== "") {
            if (!is_string($data["contrasena"]) || strlen($data["contrasena"]) < 8) {
                responder(["error" => "La contraseña debe tener al menos 8 caracteres"], 400);
            }
            $input["contrasena_hash"] = password_hash($data["contrasena"], PASSWORD_DEFAULT);
        }
        $columns = array_column($metadata["columns"], null, "name");
        $values = [];
        foreach ($input as $field => $value) {
            if ($field === "contrasena_hash" && $tabla === "usuario") {
                $values[$field] = $value;
                continue;
            }
            if ($tabla === "ticket" && $field === "estado" && !$gestionTicket) {
                responder(["error" => "El estado del ticket solo se puede cambiar desde su seguimiento"], 403);
            }
            if ($tabla === "ticket" && $field === "fecha_cierre") {
                responder(["error" => "La fecha de cierre del ticket se actualiza automáticamente"], 400);
            }
            $campoGestionTicket = $tabla === "ticket"
                && $field === "estado"
                && $gestionTicket
                && ($permisosEntidad["gestion_ticket"] ?? false);
            if (!$campoGestionTicket && !campoEditableAdministrativo($rolPanel, $entidad, (string) $field)) {
                responder(["error" => "No tienes permiso para modificar el campo " . $field], 403);
            }
            $fechaPagoEditable = $tabla === "pago" && $field === "fecha";
            if ($field === $clave || !isset($columns[$field])
                || ($columns[$field]["generated"] && !$fechaPagoEditable)) {
                responder(["error" => "Campo no permitido: " . $field], 400);
            }
            if (($value === "" || (is_string($value) && trim($value) === ""))
                && $columns[$field]["nullable"]) {
                $values[$field] = null;
            } elseif ($value === "" || (is_string($value) && trim($value) === "")) {
                responder(["error" => "El campo " . $field . " no puede quedar vacío", "campo" => $field], 400);
            } else {
                $values[$field] = normalizarValor($columns[$field], $value);
                validarValorEntradaFormulario(
                    $tabla,
                    $field,
                    $values[$field],
                    $columns[$field],
                    array_merge($validationContext, $values),
                    !$columns[$field]["nullable"]
                );
            }
        }
        if (!$values) {
            responder(["error" => "No se recibieron cambios"], 400);
        }
        $customerFilter = $idClienteContexto === null
            ? ""
            : " AND (" . filtroClienteEntidad($entidad) . ")";
        $roleScope = filtroAlcanceAdministrativo($rolPanel, $entidad);
        $roleFilter = $roleScope === null ? "" : " AND ({$roleScope})";
        $exists = $pdo->prepare(
            "SELECT 1 FROM `{$tabla}` t WHERE t.`{$clave}` = :id{$customerFilter}{$roleFilter}
             AND NOT EXISTS (
                 SELECT 1 FROM admin_bajas b
                 WHERE b.entidad COLLATE utf8mb4_unicode_ci = :entity COLLATE utf8mb4_unicode_ci
                   AND b.id_registro COLLATE utf8mb4_unicode_ci =
                       CAST(t.`{$clave}` AS CHAR) COLLATE utf8mb4_unicode_ci
             )"
        );
        $existsParams = [":id" => $id, ":entity" => $entidad];
        if ($idClienteContexto !== null) {
            $existsParams = array_merge($existsParams, parametrosFiltroCliente($entidad, $idClienteContexto));
        }
        $existsParams = array_merge($existsParams, parametrosAlcanceAdministrativo($rolPanel, $entidad, $idUsuarioPanel));
        $exists->execute($existsParams);
        if (!$exists->fetchColumn()) {
            responder(["error" => "No se encontró el registro activo"], 404);
        }
        if ($tabla === "cliente"
            && array_key_exists("tipo_documento", $values)
            && !array_key_exists("numero_documento", $values)) {
            $currentDocumentStmt = $pdo->prepare(
                "SELECT numero_documento FROM cliente WHERE id_cliente = :id_cliente"
            );
            $currentDocumentStmt->execute([":id_cliente" => $id]);
            $currentDocument = $currentDocumentStmt->fetchColumn();
            $documentError = errorCampoFormulario(
                "cliente",
                "numero_documento",
                $currentDocument,
                $columns["numero_documento"],
                array_merge($validationContext, $values, ["tipo_documento" => $values["tipo_documento"]])
            );
            if ($documentError !== null) {
                responder([
                    "error" => "El nuevo tipo de documento no coincide con el documento registrado: " . $documentError,
                    "campo" => "tipo_documento",
                ], 400);
            }
        }
        $assignments = implode(", ", array_map(static fn(string $name): string => "`{$name}` = :{$name}", array_keys($values)));
        $updateValues = [];
        foreach ($values as $field => $value) {
            $updateValues[":" . $field] = $value;
        }
        $updateValues[":record_id"] = $id;
        $stmt = $pdo->prepare("UPDATE `{$tabla}` SET {$assignments} WHERE `{$clave}` = :record_id");
        $pdo->beginTransaction();
        $paymentInvoiceIds = [];
        if (in_array($tabla, ["plan", "contrato", "periodo_facturacion", "factura", "orden_servicio", "pago", "ticket", "interaccion"], true)) {
            $currentScope = filtroAlcanceAdministrativo($rolPanel, $entidad);
            $currentRoleFilter = $currentScope === null ? "" : " AND ({$currentScope})";
            $currentStmt = $pdo->prepare(
                "SELECT * FROM `{$tabla}` t WHERE t.`{$clave}` = :record_id{$currentRoleFilter} FOR UPDATE"
            );
            $currentStmt->execute(array_merge(
                [":record_id" => $id],
                parametrosAlcanceAdministrativo($rolPanel, $entidad, $idUsuarioPanel)
            ));
            $currentRecord = $currentStmt->fetch();
            if (!$currentRecord) {
                $pdo->rollBack();
                responder(["error" => "No se encontró el registro activo"], 404);
            }
            $effectiveValues = array_merge($currentRecord, $values);
            $dateValues = $values;
            if ($tabla === "orden_servicio"
                && isset($values["fecha_programada"], $currentRecord["fecha_programada"])
                && substr((string) $values["fecha_programada"], 0, 16)
                    === substr((string) $currentRecord["fecha_programada"], 0, 16)
                && !(
                    in_array($effectiveValues["estado"] ?? "", ["PROGRAMADA", "REPROGRAMADA"], true)
                    && ($effectiveValues["estado"] ?? "") !== $currentRecord["estado"]
                )) {
                unset($dateValues["fecha_programada"]);
            }
            validarFechaCreacion($entidad, $dateValues);
            validarRestriccionesEntidad($entidad, $effectiveValues);
            if (in_array($tabla, ["contrato", "orden_servicio", "interaccion"], true)) {
                validarRelacionesEntidad($pdo, $entidad, $effectiveValues, $rolPanel, $idUsuarioPanel);
            }
            if ($tabla === "factura") {
                $contractIds = array_unique([
                    (string) $currentRecord["id_contrato"],
                    (string) ($effectiveValues["id_contrato"] ?? ""),
                ]);
                sort($contractIds, SORT_NUMERIC);
                foreach ($contractIds as $contractId) {
                    if ($contractId === "" || !bloquearContratoFactura($pdo, $contractId)) {
                        $pdo->rollBack();
                        responder(["error" => "Selecciona un contrato válido para la factura"], 400);
                    }
                }
                if (existeFacturaParaPeriodo(
                    $pdo,
                    (string) $effectiveValues["id_contrato"],
                    (string) $effectiveValues["id_periodo"],
                    $id
                )) {
                    $pdo->rollBack();
                    responder(["error" => "Ya existe una factura para este contrato y período"], 409);
                }
            }
            if ($tabla === "pago") {
                $oldInvoiceId = (string) $currentRecord["id_factura"];
                $newInvoiceId = (string) ($effectiveValues["id_factura"] ?? "");
                $paymentInvoiceIds = array_values(array_unique([$oldInvoiceId, $newInvoiceId]));
                sort($paymentInvoiceIds, SORT_NUMERIC);
                $lockedInvoices = [];
                foreach ($paymentInvoiceIds as $invoiceId) {
                    $lockedInvoice = $invoiceId === "" ? false : obtenerFacturaBloqueada($pdo, $invoiceId);
                    if (!$lockedInvoice) {
                        $pdo->rollBack();
                        responder(["error" => "Selecciona una factura válida"], 409);
                    }
                    $lockedInvoices[$invoiceId] = $lockedInvoice;
                }
                $paymentValues = array_merge($currentRecord, $effectiveValues);
                $valorPago = $paymentValues["valor"] ?? null;
                if (!montoMonetarioValido($valorPago)) {
                    $pdo->rollBack();
                    responder(["error" => "El valor del pago debe ser mayor que cero"], 400);
                }
                if (($paymentValues["estado"] ?? "") === "REGISTRADO") {
                    $facturaDestino = $lockedInvoices[$newInvoiceId];
                    if ($facturaDestino["estado"] === "ANULADA") {
                        $pdo->rollBack();
                        responder(["error" => "No se puede asociar un pago a una factura anulada"], 409);
                    }
                    $exclusion = $oldInvoiceId === $newInvoiceId ? $id : null;
                    $saldoDisponible = max(
                        0,
                        round(
                            (float) $facturaDestino["total"]
                            - totalPagosRegistrados($pdo, $newInvoiceId, $exclusion),
                            2
                        )
                    );
                    if ((float) $valorPago > $saldoDisponible) {
                        $pdo->rollBack();
                        responder(["error" => "El pago supera el saldo pendiente de la factura"], 409);
                    }
                    if (referenciaPagoDuplicada($pdo, $paymentValues, $id)) {
                        $pdo->rollBack();
                        responder(["error" => "Ya existe un pago registrado con esa referencia para la factura"], 409);
                    }
                }
            }
            if ($tabla === "ticket") {
                $estadoAnteriorTicket = (string) $currentRecord["estado"];
                $estadoNuevoTicket = (string) ($effectiveValues["estado"] ?? $estadoAnteriorTicket);
                $estadosTicket = ["ABIERTO", "EN_PROCESO", "PENDIENTE", "CERRADO"];
                if (!in_array($estadoNuevoTicket, $estadosTicket, true)) {
                    $pdo->rollBack();
                    responder(["error" => "El estado seleccionado no es válido"], 400);
                }
                if ($gestionTicket && $estadoAnteriorTicket !== $estadoNuevoTicket
                    && !transicionTicketPermitida($estadoAnteriorTicket, $estadoNuevoTicket)) {
                    $pdo->rollBack();
                    responder(["error" => "La transición de estado seleccionada no está permitida"], 409);
                }
                if ($gestionTicket && $estadoAnteriorTicket === $estadoNuevoTicket
                    && $observacionTicket === "") {
                    $pdo->rollBack();
                    responder(["error" => "Cambia el estado o agrega una observación de gestión"], 400);
                }
            }
            if ($tabla === "orden_servicio") {
                $estadoAnteriorOrden = (string) $currentRecord["estado"];
                $estadoNuevoOrden = (string) ($effectiveValues["estado"] ?? $estadoAnteriorOrden);
                if ($rolPanel === "TECNICO"
                    && $estadoAnteriorOrden === $estadoNuevoOrden
                    && in_array($estadoAnteriorOrden, ["CERRADA", "CANCELADA"], true)) {
                    $pdo->rollBack();
                    responder(["error" => "No se puede modificar una orden cerrada o cancelada"], 409);
                }
                if ($rolPanel === "TECNICO" && $estadoAnteriorOrden !== $estadoNuevoOrden) {
                    if (!transicionOrdenPermitida($estadoAnteriorOrden, $estadoNuevoOrden)) {
                        $pdo->rollBack();
                        responder(["error" => "La transición de estado de la orden no está permitida"], 409);
                    }
                    if ($estadoNuevoOrden === "PROGRAMADA"
                        && (empty($effectiveValues["fecha_programada"])
                            || empty($effectiveValues["franja_atencion"]))) {
                        $pdo->rollBack();
                        responder(["error" => "Indica fecha y franja de atención antes de programar la orden"], 409);
                    }
                    if ($estadoNuevoOrden === "REPROGRAMADA"
                        && (trim((string) ($effectiveValues["motivo_reprogramacion"] ?? "")) === ""
                            || empty($effectiveValues["fecha_programada"])
                            || empty($effectiveValues["franja_atencion"]))) {
                        $pdo->rollBack();
                        responder(["error" => "Indica el motivo, la nueva fecha y la franja de reprogramación"], 400);
                    }
                    if ($estadoNuevoOrden === "CERRADA"
                        && trim((string) ($effectiveValues["resultado"] ?? "")) === "") {
                        $pdo->rollBack();
                        responder(["error" => "Registra el resultado antes de cerrar la orden"], 400);
                    }
                }
            }
        }
        if ($tabla === "cliente" && array_key_exists("correo", $values)) {
            // El correo también es el usuario de inicio de sesión del cliente vinculado.
            $linkedUser = $pdo->prepare("SELECT id_usuario FROM cliente WHERE id_cliente = :id_cliente");
            $linkedUser->execute([":id_cliente" => $id]);
            $linkedUserId = $linkedUser->fetchColumn();
            if ($linkedUserId) {
                if (!is_string($values["correo"]) || !filter_var($values["correo"], FILTER_VALIDATE_EMAIL)) {
                    $pdo->rollBack();
                    responder(["error" => "Ingresa un correo válido para la cuenta del cliente"], 400);
                }
                $updateUserEmail = $pdo->prepare(
                    "UPDATE usuario SET correo = :correo WHERE id_usuario = :id_usuario"
                );
                $updateUserEmail->execute([
                    ":correo" => $values["correo"],
                    ":id_usuario" => $linkedUserId
                ]);
            }
        }
        $stmt->execute($updateValues);
        if ($tabla === "orden_servicio" && $rolPanel === "TECNICO"
            && isset($estadoNuevoOrden) && $estadoNuevoOrden !== $estadoAnteriorOrden) {
            $fechaCierreSql = $estadoNuevoOrden === "CERRADA" ? "CURRENT_TIMESTAMP" : "NULL";
            $cierreOrdenStmt = $pdo->prepare(
                "UPDATE orden_servicio SET fecha_cierre = {$fechaCierreSql} WHERE id_orden = :id_orden"
            );
            $cierreOrdenStmt->execute([":id_orden" => $id]);
        }
        if ($tabla === "ticket" && $gestionTicket) {
            $cambioEstadoTicket = $estadoAnteriorTicket !== $estadoNuevoTicket;
            if ($cambioEstadoTicket) {
                $fechaCierreSql = $estadoNuevoTicket === "CERRADO" ? "CURRENT_TIMESTAMP" : "NULL";
                $cierreStmt = $pdo->prepare(
                    "UPDATE ticket SET fecha_cierre = {$fechaCierreSql} WHERE id_ticket = :id_ticket"
                );
                $cierreStmt->execute([":id_ticket" => $id]);
            }

            $interaccionStmt = $pdo->prepare(
                "INSERT INTO interaccion (
                    id_cliente, id_ticket, id_usuario, canal, razon, descripcion, accion_pendiente
                 ) VALUES (
                    :id_cliente, :id_ticket, :id_usuario, 'OTRO', :razon, :descripcion, :accion_pendiente
                 )"
            );
            $descripcionInteraccion = $observacionTicket;
            if ($cambioEstadoTicket) {
                $descripcionInteraccion = "Estado: {$estadoAnteriorTicket} → {$estadoNuevoTicket}. "
                    . $descripcionInteraccion;
            }
            $interaccionStmt->execute([
                ":id_cliente" => $currentRecord["id_cliente"],
                ":id_ticket" => $id,
                ":id_usuario" => $_SESSION["id_usuario"],
                ":razon" => $cambioEstadoTicket ? "CAMBIO_ESTADO_TICKET" : "SEGUIMIENTO_TICKET",
                ":descripcion" => $descripcionInteraccion,
                ":accion_pendiente" => null,
            ]);

            if ($cambioEstadoTicket) {
                $clienteUsuarioStmt = $pdo->prepare(
                    "SELECT c.id_usuario
                     FROM ticket t
                     INNER JOIN cliente c ON c.id_cliente = t.id_cliente
                     WHERE t.id_ticket = :id_ticket
                     LIMIT 1"
                );
                $clienteUsuarioStmt->execute([":id_ticket" => $id]);
                $idUsuarioCliente = $clienteUsuarioStmt->fetchColumn();
                if ($idUsuarioCliente === false || $idUsuarioCliente === null) {
                    $pdo->rollBack();
                    responder(["error" => "El cliente del ticket no tiene una cuenta asociada para recibir notificaciones"], 409);
                }

                $notificacionStmt = $pdo->prepare(
                    "INSERT INTO notificacion (id_usuario, asunto, mensaje, canal)
                     VALUES (:id_usuario, :asunto, :mensaje, 'APP')"
                );
                $notificacionStmt->execute([
                    ":id_usuario" => $idUsuarioCliente,
                    ":asunto" => "Actualización del ticket #{$id}",
                    ":mensaje" => mensajeNotificacionTicket($estadoNuevoTicket),
                ]);
            }
        }
        if ($idClienteContexto !== null
            && !registroPerteneceACliente($pdo, $entidad, $tabla, $clave, $id, $idClienteContexto)) {
            $pdo->rollBack();
            responder(["error" => "No puedes asociar el registro a otro cliente"], 409);
        }
        if ($tabla === "pago") {
            foreach ($paymentInvoiceIds as $invoiceId) {
                actualizarSaldoFactura($pdo, $invoiceId);
            }
        }
        unset($input["contrasena_hash"]);
        $detalleAuditoria = $input;
        if ($tabla === "ticket" && $gestionTicket) {
            $detalleAuditoria["estado_anterior"] = $estadoAnteriorTicket;
            $detalleAuditoria["estado_nuevo"] = $estadoNuevoTicket;
            $detalleAuditoria["observacion_gestion"] = $observacionTicket;
        }
        if ($tabla === "orden_servicio") {
            $detalleAuditoria["estado_anterior"] = $estadoAnteriorOrden;
            $detalleAuditoria["estado_nuevo"] = $estadoNuevoOrden;
            $detalleAuditoria["observacion_gestion"] = $observacionOrden;
        }
        auditar($pdo, $tabla, $id, "EDITAR", $detalleAuditoria);
        $pdo->commit();
        responder(["success" => true]);
    }

    if ($method === "POST" && $operacion === "eliminar_permanentemente") {
        if ($rolPanel !== "ADMINISTRADOR") {
            responder(["error" => "Solo un administrador puede eliminar registros permanentemente"], 403);
        }
        if (!$definicion["archivable"] || $id === "" || !is_array($data)) {
            responder(["error" => "Esta tabla no permite eliminación permanente"], 400);
        }
        if ($tabla === "usuario" && $id === (string) $_SESSION["id_usuario"]) {
            responder(["error" => "No puedes eliminar tu propia cuenta administrativa"], 400);
        }

        $pdo->beginTransaction();
        $archivoStmt = $pdo->prepare(
            "SELECT estado_anterior
             FROM admin_bajas
             WHERE entidad COLLATE utf8mb4_unicode_ci = :entidad COLLATE utf8mb4_unicode_ci
               AND id_registro COLLATE utf8mb4_unicode_ci = :id COLLATE utf8mb4_unicode_ci
             FOR UPDATE"
        );
        $archivoStmt->execute([":entidad" => $entidad, ":id" => $id]);
        $archivo = $archivoStmt->fetch();
        if (!$archivo) {
            $pdo->rollBack();
            responder(["error" => "El registro no está en la lista de desactivados"], 404);
        }

        $registroStmt = $pdo->prepare(
            "SELECT `{$clave}` FROM `{$tabla}` WHERE `{$clave}` = :id FOR UPDATE"
        );
        $registroStmt->execute([":id" => $id]);
        if ($registroStmt->fetchColumn() === false) {
            $pdo->rollBack();
            responder(["error" => "No se encontró el registro que se quiere eliminar"], 404);
        }

        auditar($pdo, $tabla, $id, "ELIMINAR_PERMANENTEMENTE", [
            "entidad" => $entidad,
            "estado_anterior" => $archivo["estado_anterior"],
        ]);
        $eliminarRegistro = $pdo->prepare(
            "DELETE FROM `{$tabla}` WHERE `{$clave}` = :id"
        );
        $eliminarRegistro->execute([":id" => $id]);
        if ($eliminarRegistro->rowCount() !== 1) {
            $pdo->rollBack();
            responder(["error" => "No se encontró el registro que se quiere eliminar"], 404);
        }

        $eliminarArchivo = $pdo->prepare(
            "DELETE FROM admin_bajas
             WHERE entidad COLLATE utf8mb4_unicode_ci = :entidad COLLATE utf8mb4_unicode_ci
               AND id_registro COLLATE utf8mb4_unicode_ci = :id COLLATE utf8mb4_unicode_ci"
        );
        $eliminarArchivo->execute([":entidad" => $entidad, ":id" => $id]);
        if ($eliminarArchivo->rowCount() !== 1) {
            $pdo->rollBack();
            responder(["error" => "No se pudo retirar el registro de desactivados"], 409);
        }
        $pdo->commit();
        responder(["success" => true]);
    }

    if ($method === "POST" && ($operacion === "eliminar" || $operacion === "reactivar")) {
        if (!$definicion["archivable"] || $id === "" || !is_array($data)) {
            responder(["error" => "Esta tabla no permite desactivar o reactivar registros"], 400);
        }
        if ($tabla === "usuario" && $id === (string) $_SESSION["id_usuario"] && $operacion === "eliminar") {
            responder(["error" => "No puedes desactivar tu propia cuenta administrativa"], 400);
        }
        if ($tabla === "rol" && $operacion === "eliminar") {
            $activeAdmins = $pdo->prepare(
                "SELECT COUNT(*)
                 FROM usuario u
                 INNER JOIN rol r ON r.id_rol = u.id_rol
                 WHERE r.id_rol = :role_id
                   AND r.nombre = 'ADMINISTRADOR'
                   AND u.estado = 'ACTIVO'"
            );
            $activeAdmins->execute([":role_id" => $id]);
            if ((int) $activeAdmins->fetchColumn() > 0) {
                responder(["error" => "No puedes desactivar el rol mientras haya administradores activos"], 409);
            }
        }
        $pdo->beginTransaction();
        $paymentInvoiceId = null;
        if ($tabla === "pago") {
            $paymentStmt = $pdo->prepare(
                "SELECT id_factura, valor, estado FROM pago WHERE id_pago = :id_pago FOR UPDATE"
            );
            $paymentStmt->execute([":id_pago" => $id]);
            $payment = $paymentStmt->fetch();
            if (!$payment) {
                $pdo->rollBack();
                responder(["error" => "No se encontró el pago"], 404);
            }
            $paymentInvoiceId = (string) $payment["id_factura"];
            $lockedInvoice = obtenerFacturaBloqueada($pdo, $paymentInvoiceId);
            if (!$lockedInvoice) {
                $pdo->rollBack();
                responder(["error" => "No se encontró la factura asociada al pago"], 404);
            }
            if ($operacion === "reactivar" && $payment["estado"] === "REGISTRADO") {
                $saldoDisponible = max(
                    0,
                    round((float) $lockedInvoice["total"] - totalPagosRegistrados($pdo, $paymentInvoiceId), 2)
                );
                if ((float) $payment["valor"] > $saldoDisponible
                    || $lockedInvoice["estado"] === "ANULADA") {
                    $pdo->rollBack();
                    responder(["error" => "No se puede reactivar el pago porque excede el saldo de la factura"], 409);
                }
            }
        }
        if ($operacion === "eliminar") {
            $hasState = in_array("estado", array_column($metadata["columns"], "name"), true);
            $stateSelect = $hasState ? "`estado`" : "'' AS estado";
            $customerFilter = $idClienteContexto === null
                ? ""
                : " AND (" . filtroClienteEntidad($entidad) . ")";
            $stmt = $pdo->prepare("SELECT {$stateSelect} FROM `{$tabla}` t WHERE t.`{$clave}` = :id{$customerFilter} LIMIT 1");
            $archiveParams = [":id" => $id];
            if ($idClienteContexto !== null) {
                $archiveParams = array_merge($archiveParams, parametrosFiltroCliente($entidad, $idClienteContexto));
            }
            $stmt->execute($archiveParams);
            $record = $stmt->fetch();
            if (!$record) {
                $pdo->rollBack();
                responder(["error" => "No se encontró el registro"], 404);
            }
            $state = isset($record["estado"]) ? (string) $record["estado"] : "";
            $archive = $pdo->prepare(
                "INSERT INTO admin_bajas (entidad, id_registro, estado_anterior, id_usuario_admin)
                 VALUES (:entidad, :id, :state, :admin)"
            );
            $archive->execute([
                ":entidad" => $entidad,
                ":id" => $id,
                ":state" => $state,
                ":admin" => $_SESSION["id_usuario"]
            ]);
            auditar($pdo, $tabla, $id, "DESACTIVAR");
            if ($tabla === "pago" && $payment["estado"] === "REGISTRADO") {
                actualizarSaldoFactura($pdo, $paymentInvoiceId);
            }
            $pdo->commit();
            responder(["success" => true]);
        }

        if ($idClienteContexto !== null
            && !registroPerteneceACliente($pdo, $entidad, $tabla, $clave, $id, $idClienteContexto)) {
            $pdo->rollBack();
            responder(["error" => "No puedes reactivar un registro ajeno al cliente seleccionado"], 404);
        }
        $restore = $pdo->prepare(
            "DELETE FROM admin_bajas
             WHERE entidad COLLATE utf8mb4_unicode_ci = :entidad COLLATE utf8mb4_unicode_ci
               AND id_registro COLLATE utf8mb4_unicode_ci = :id COLLATE utf8mb4_unicode_ci"
        );
        $restore->execute([":entidad" => $entidad, ":id" => $id]);
        if ($restore->rowCount() === 0) {
            $pdo->rollBack();
            responder(["error" => "No se encontró un registro desactivado"], 404);
        }
        auditar($pdo, $tabla, $id, "REACTIVAR");
        if ($tabla === "pago" && $payment["estado"] === "REGISTRADO") {
            actualizarSaldoFactura($pdo, $paymentInvoiceId);
        }
        $pdo->commit();
        responder(["success" => true]);
    }

    responder(["error" => "Operación o método no permitido"], 405);
} catch (PDOException $exception) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }
    error_log("Error en CRUD de " . $entidad . ": " . $exception->getMessage());
    $code = $exception->getCode() === "23000" ? 409 : 422;
    responder([
        "error" => $code === 409
            ? ($operacion === "eliminar_permanentemente"
                ? "No se puede eliminar permanentemente: el registro tiene datos relacionados o incumple una restricción"
                : "El registro duplica un dato único o está relacionado con otros datos")
            : "La operación no cumple las reglas de la base de datos"
    ], $code);
} catch (Throwable $exception) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }
    error_log("Error interno en CRUD de " . $entidad . ": " . $exception->getMessage());
    responder(["error" => "No se pudo completar la operación"], 500);
}