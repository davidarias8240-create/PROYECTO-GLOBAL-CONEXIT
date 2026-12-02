<?php

function clienteDeRegistro(PDO $pdo, string $entidad, string $idRegistro): ?int
{
    $consultas = [
        "cliente" => "SELECT id_cliente FROM cliente WHERE id_cliente = :id",
        "direccion" => "SELECT id_cliente FROM direccion WHERE id_direccion = :id",
        "solicitud_servicio" => "SELECT id_cliente FROM solicitud_servicio WHERE id_solicitud = :id",
        "ticket" => "SELECT id_cliente FROM ticket WHERE id_ticket = :id",
        "contrato" => "SELECT id_cliente FROM contrato WHERE id_contrato = :id",
        "orden_servicio" => "SELECT co.id_cliente
            FROM orden_servicio os
            INNER JOIN contrato co ON co.id_contrato = os.id_contrato
            WHERE os.id_orden = :id",
        "factura" => "SELECT co.id_cliente
            FROM factura f
            INNER JOIN contrato co ON co.id_contrato = f.id_contrato
            WHERE f.id_factura = :id",
        "pago" => "SELECT co.id_cliente
            FROM pago p
            INNER JOIN factura f ON f.id_factura = p.id_factura
            INNER JOIN contrato co ON co.id_contrato = f.id_contrato
            WHERE p.id_pago = :id",
        "ajuste_factura" => "SELECT co.id_cliente
            FROM ajuste_factura a
            INNER JOIN factura f ON f.id_factura = a.id_factura
            INNER JOIN contrato co ON co.id_contrato = f.id_contrato
            WHERE a.id_ajuste = :id",
        "notificacion" => "SELECT c.id_cliente
            FROM notificacion n
            INNER JOIN cliente c ON c.id_usuario = n.id_usuario
            WHERE n.id_notificacion = :id",
    ];

    if (!isset($consultas[$entidad])) {
        return null;
    }

    $statement = $pdo->prepare($consultas[$entidad]);
    $statement->execute([":id" => $idRegistro]);
    $idCliente = $statement->fetchColumn();
    return $idCliente === false || $idCliente === null ? null : (int) $idCliente;
}

function descripcionCambioHistorial(string $entidad, string $accion, ?array $detalle): string
{
    $entidades = [
        "cliente" => "cliente",
        "direccion" => "dirección",
        "solicitud_servicio" => "solicitud de servicio",
        "ticket" => "ticket",
        "contrato" => "contrato",
        "orden_servicio" => "orden de servicio",
        "factura" => "factura",
        "pago" => "pago",
        "ajuste_factura" => "ajuste de factura",
        "notificacion" => "notificación",
    ];
    $acciones = [
        "CREAR" => "Se creó",
        "EDITAR" => "Se actualizó",
        "DESACTIVAR" => "Se desactivó",
        "REACTIVAR" => "Se reactivó",
        "ELIMINAR_PERMANENTEMENTE" => "Se eliminó permanentemente",
        "GENERAR_ADMIN" => "Se generó",
        "GENERAR_AUTOMATICA" => "Se generó automáticamente",
        "PAGO_REGISTRADO" => "Se registró",
    ];
    $descripcion = ($acciones[$accion] ?? ucfirst(strtolower(str_replace("_", " ", $accion))))
        . " " . ($entidades[$entidad] ?? str_replace("_", " ", $entidad)) . ".";

    foreach ($detalle ?? [] as $campo => $valor) {
        if ($campo === "observacion_gestion") {
            $descripcion .= " Observación: " . (string) $valor . ".";
        } elseif (is_array($valor) && array_key_exists("anterior", $valor) && array_key_exists("nuevo", $valor)) {
            $antes = $valor["anterior"] === null ? "vacío" : (string) $valor["anterior"];
            $despues = $valor["nuevo"] === null ? "vacío" : (string) $valor["nuevo"];
            $descripcion .= " " . str_replace("_", " ", (string) $campo) . ": " . $antes . " → " . $despues . ".";
        } elseif (is_scalar($valor) || $valor === null) {
            $descripcion .= " " . str_replace("_", " ", (string) $campo) . ": "
                . ($valor === null ? "vacío" : (string) $valor) . ".";
        }
    }

    return mb_strcut($descripcion, 0, 60000, "UTF-8");
}

function registrarHistorialCambioCliente(
    PDO $pdo,
    string $entidad,
    string $idRegistro,
    string $accion,
    ?int $idUsuario,
    ?array $detalle = null
): void {
    if ($entidad === "interaccion"
        || ($entidad === "ticket" && isset($detalle["observacion_gestion"]))) {
        return;
    }

    $idCliente = clienteDeRegistro($pdo, $entidad, $idRegistro);
    if ($idCliente === null) {
        return;
    }

    $statement = $pdo->prepare(
        "INSERT INTO interaccion
            (id_cliente, id_ticket, id_orden, id_usuario, canal, razon, descripcion)
         VALUES
            (:id_cliente, :id_ticket, :id_orden, :id_usuario, 'OTRO', :razon, :descripcion)"
    );
    $statement->execute([
        ":id_cliente" => $idCliente,
        ":id_ticket" => $entidad === "ticket" ? $idRegistro : null,
        ":id_orden" => $entidad === "orden_servicio" ? $idRegistro : null,
        ":id_usuario" => $idUsuario,
        ":razon" => mb_substr("CAMBIO_" . strtoupper($entidad) . "_" . strtoupper($accion), 0, 200),
        ":descripcion" => descripcionCambioHistorial($entidad, $accion, $detalle),
    ]);
}
