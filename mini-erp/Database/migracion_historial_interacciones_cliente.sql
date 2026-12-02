ALTER TABLE interaccion
    ADD COLUMN id_cliente INT UNSIGNED NULL AFTER id_interaccion,
    ADD COLUMN id_orden INT UNSIGNED NULL AFTER id_ticket;

UPDATE interaccion i
INNER JOIN ticket t ON t.id_ticket = i.id_ticket
SET i.id_cliente = t.id_cliente;

ALTER TABLE interaccion
    DROP FOREIGN KEY fk_interaccion_ticket,
    DROP FOREIGN KEY fk_interaccion_usuario,
    MODIFY COLUMN id_ticket INT UNSIGNED NULL,
    MODIFY COLUMN id_usuario INT UNSIGNED NULL,
    MODIFY COLUMN id_cliente INT UNSIGNED NOT NULL;

ALTER TABLE interaccion
    ADD CONSTRAINT fk_historial_interaccion_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_cliente)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    ADD CONSTRAINT fk_historial_interaccion_ticket
        FOREIGN KEY (id_ticket)
        REFERENCES ticket(id_ticket)
        ON UPDATE CASCADE
        ON DELETE SET NULL,
    ADD CONSTRAINT fk_historial_interaccion_orden
        FOREIGN KEY (id_orden)
        REFERENCES orden_servicio(id_orden)
        ON UPDATE CASCADE
        ON DELETE SET NULL,
    ADD CONSTRAINT fk_historial_interaccion_usuario
        FOREIGN KEY (id_usuario)
        REFERENCES usuario(id_usuario)
        ON UPDATE CASCADE
        ON DELETE SET NULL;
