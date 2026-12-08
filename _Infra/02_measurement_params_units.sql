-- Выполнять после script.sql в одной транзакции.

CREATE TABLE BaseUnits (
    id INTEGER PRIMARY KEY,
    name CHARACTER VARYING(100) NOT NULL UNIQUE,
    symbol CHARACTER VARYING(32) NOT NULL UNIQUE
);

INSERT INTO BaseUnits (id, name, symbol) VALUES (1, 'Метр', 'м');
INSERT INTO BaseUnits (id, name, symbol) VALUES (2, 'Кельвин', 'К');
INSERT INTO BaseUnits (id, name, symbol) VALUES (3, 'Паскаль', 'Па');
INSERT INTO BaseUnits (id, name, symbol) VALUES (4, 'Радиан', 'рад');
INSERT INTO BaseUnits (id, name, symbol) VALUES (5, 'Метр в секунду', 'м/с');

CREATE TABLE Units (
    id INTEGER PRIMARY KEY,
    base_unit_id INTEGER NOT NULL REFERENCES BaseUnits (id),
    name CHARACTER VARYING(100) NOT NULL,
    symbol CHARACTER VARYING(32) NOT NULL UNIQUE
);

INSERT INTO Units (id, base_unit_id, name, symbol) VALUES (1, 1, 'Метр', 'м');
INSERT INTO Units (id, base_unit_id, name, symbol) VALUES (2, 2, 'Градус Цельсия', '°C');
INSERT INTO Units (id, base_unit_id, name, symbol) VALUES (3, 3, 'Миллиметр ртутного столба', 'мм рт. ст.');
INSERT INTO Units (id, base_unit_id, name, symbol) VALUES (4, 4, 'Большое деление угломера', 'б. д. у.');
INSERT INTO Units (id, base_unit_id, name, symbol) VALUES (5, 5, 'Метр в секунду', 'м/с');

CREATE TABLE ParameterTypes (
    id INTEGER PRIMARY KEY,
    name CHARACTER VARYING(255) NOT NULL,
    unit_id INTEGER NOT NULL REFERENCES Units (id)
);

-- Переносим наименования и заменяем текстовые единицы ссылками.
INSERT INTO ParameterTypes (id, name, unit_id)
SELECT p.id, p.name, u.id
FROM Params p, Units u
WHERE p.unit = u.symbol;

ALTER TABLE Params ADD COLUMN parameter_type_id INTEGER;

UPDATE Params
SET parameter_type_id = id;

-- Внешний ключ остановит миграцию, если для старого параметра
-- не нашлось единицы в справочнике.
ALTER TABLE Params ADD CONSTRAINT params_type_required
    CHECK (parameter_type_id IS NOT NULL);
ALTER TABLE Params ADD CONSTRAINT params_type_fk
    FOREIGN KEY (parameter_type_id) REFERENCES ParameterTypes (id);

-- Идентификаторы Params сохраняют связи с Measurements и EquipmentParams.
ALTER TABLE Params DROP COLUMN unit RESTRICT;
ALTER TABLE Params DROP COLUMN name RESTRICT;

SELECT p.created_date AS "Дата измерения",
       p.name AS "Номер пачки",
       u.name AS "ФИО сотрудника",
       pt.name || ' (' || un.symbol || ')' AS "Параметр и ед. измерения",
       m.value AS "Значение"
FROM Measurements m, Packs p, Users u, Params pa, ParameterTypes pt, Units un
WHERE m.id_pack = p.id
  AND p.id_user = u.id
  AND m.id_param = pa.id
  AND pa.parameter_type_id = pt.id
  AND pt.unit_id = un.id
ORDER BY 1, 2, 4, 5;
