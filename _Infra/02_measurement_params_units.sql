-- Выполнять после script.sql в одной транзакции.

create table baseunits (
    id integer primary key,
    name character varying(100) not null unique,
    symbol character varying(32) not null unique
);

insert into baseunits (id, name, symbol) values (1, 'Метр', 'м');
insert into baseunits (id, name, symbol) values (2, 'Кельвин', 'К');
insert into baseunits (id, name, symbol) values (3, 'Паскаль', 'Па');
insert into baseunits (id, name, symbol) values (4, 'Радиан', 'рад');
insert into baseunits (id, name, symbol) values (5, 'Метр в секунду', 'м/с');

create table units (
    id integer primary key,
    base_unit_id integer not null references baseunits (id),
    name character varying(100) not null,
    symbol character varying(32) not null unique
);

insert into units (id, base_unit_id, name, symbol) values (1, 1, 'Метр', 'м');
insert into units (id, base_unit_id, name, symbol) values (2, 2, 'Градус Цельсия', '°C');
insert into units (id, base_unit_id, name, symbol) values (3, 3, 'Миллиметр ртутного столба', 'мм рт. ст.');
insert into units (id, base_unit_id, name, symbol) values (4, 4, 'Большое деление угломера', 'б. д. у.');
insert into units (id, base_unit_id, name, symbol) values (5, 5, 'Метр в секунду', 'м/с');

create table parametertypes (
    id integer primary key,
    name character varying(255) not null,
    unit_id integer not null references units (id)
);

-- Переносим наименования и заменяем текстовые единицы ссылками.
insert into parametertypes (id, name, unit_id)
select p.id, p.name, u.id
from params p, units u
where p.unit = u.symbol;

alter table params add column parameter_type_id integer;

update params
set parameter_type_id = id;

-- Внешний ключ остановит миграцию, если для старого параметра
-- не нашлось единицы в справочнике.
alter table params add constraint params_type_required
    check (parameter_type_id is not null);
alter table params add constraint params_type_fk
    foreign key (parameter_type_id) references parametertypes (id);

-- Идентификаторы Params сохраняют связи с Measurements и EquipmentParams.
alter table params drop column unit restrict;
alter table params drop column name restrict;

select p.created_date as "Дата измерения",
       p.name as "Номер пачки",
       u.name as "ФИО сотрудника",
       pt.name || ' (' || un.symbol || ')' as "Параметр и ед. измерения",
       m.value as "Значение"
from measurements m, packs p, users u, params pa, parametertypes pt, units un
where m.id_pack = p.id
  and p.id_user = u.id
  and m.id_param = pa.id
  and pa.parameter_type_id = pt.id
  and pt.unit_id = un.id
order by 1, 2, 4, 5;
