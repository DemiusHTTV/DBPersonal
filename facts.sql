do $$
begin
	begin
        drop table if exists fact_sales cascade;
        drop sequence if exists seq_fact_sales cascade;
        drop table if exists fact_personnal cascade;
        drop sequence if exists seq_fact_personnal cascade;
    end;

	begin
        create sequence seq_fact_sales;
        comment on sequence seq_fact_sales is 'Счётчик внутренних кодов фактов продаж';

        create table fact_sales
        (
            id                  bigint default nextval('public.seq_fact_sales') not null,
            company_id          bigint not null,
            storage_id          bigint not null,
            product_id          bigint not null,
            product_group_id    bigint not null,
            measurement_unit_id bigint not null,
            ticket_number       bigint,
            ticket_date         timestamp not null,
            operation_name      text not null,
            quantity            numeric(18,4) not null,
            price               numeric(18,2),
            amount              numeric(18,2) not null,
            date_add            timestamp default now(),
            time_id             bigint not null
        );
        alter sequence seq_fact_sales owned by fact_sales.id;
        comment on table fact_sales is 'Факт: строки чеков продаж и возвратов';
        comment on column fact_sales.id is 'Код факта продажи';
        comment on column fact_sales.company_id is 'Код организации';
        comment on column fact_sales.storage_id is 'Код склада';
        comment on column fact_sales.product_id is 'Код проданного продукта';
        comment on column fact_sales.product_group_id is 'Код категории продукта';
        comment on column fact_sales.measurement_unit_id is 'Код единицы измерения';
        comment on column fact_sales.ticket_number  is 'Номер чека в исходной базе';
        comment on column fact_sales.ticket_date  is 'Дата и время чека';
        comment on column fact_sales.operation_name is 'Тип операции: продажа, возврат или другой тип';
        comment on column fact_sales.quantity is 'Количество продукта; возврат может быть отрицательным';
        comment on column fact_sales.price   is 'Цена за единицу продукта';
        comment on column fact_sales.amount is 'Сумма строки чека; возврат может быть отрицательным';
        comment on column fact_sales.date_add is 'Дата вставки записи';
        comment on column fact_sales.time_id  is 'Код временного отрезка продажи';

        exception when others then
            raise notice 'Ошибка при создании таблицы фактов продаж: %', SQLERRM;
            raise;
    end;

    begin
        alter table fact_sales add constraint pk_fact_sales primary key (id);

        alter table fact_sales add constraint fk_fact_sales_product
            foreign key (product_id) references d_products (id);
        alter table fact_sales add constraint fk_fact_sales_measurement_unit
            foreign key (measurement_unit_id) references d_units (id);
        alter table fact_sales add constraint fk_fact_sales_product_group
            foreign key (product_group_id) references d_categories (id);

        exception when others then
            raise notice 'Ошибка при создании ключей и связей фактов продаж: %', SQLERRM;
            raise;
    end;

    begin
        create sequence seq_fact_personnal;
        comment on sequence seq_fact_personnal is 'Счётчик внутренних кодов фактов выплат персоналу';

        create table fact_personnal
        (
            id          bigint default nextval('public.seq_fact_personnal') not null,
            employee_id bigint not null,
            amount      numeric(18,2) not null,
            date_add    timestamp default now(),
            time_id     bigint not null
        );
        alter sequence seq_fact_personnal owned by fact_personnal.id;
        comment on table fact_personnal  is 'Факт выплаты заработной платы персоналу';
        comment on column fact_personnal.id   is 'Код факта выплаты';
        comment on column fact_personnal.employee_id is 'Код сотрудника в OLAP';
        comment on column fact_personnal.amount   is 'Сумма выплаченной заработной платы';
        comment on column fact_personnal.date_add  is 'Дата вставки записи';
        comment on column fact_personnal.time_id  is 'Код временного отрезка выплаты';

        exception when others then
            raise notice 'Ошибка при создании таблицы фактов персонала: %', SQLERRM;
            raise;
    end;

    begin
        alter table fact_personnal add constraint pk_fact_personnal primary key (id);

        exception when others then
            raise notice 'Ошибка при создании ключей и связей фактов персонала: %', SQLERRM;
            raise;
    end;
end $$;
