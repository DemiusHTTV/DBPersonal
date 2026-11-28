do $$
begin
	begin

        drop table if exists fact_purchases cascade;
        drop sequence if exists seq_fact_purchases cascade;

    end;

	begin

        create sequence seq_fact_purchases;
        comment on sequence seq_fact_purchases is 'Счётчик внутренних кодов фактов закупки';

        create table fact_purchases
        (
            id                  bigint default nextval('public.seq_fact_purchases') not null,
            product_id          bigint not null,
            measurement_unit_id bigint not null,
            product_group_id    bigint not null,
            vendor_id           bigint not null,
            quantity            numeric(18,4) not null,
            amount              numeric(18,2) not null,
            date_add            timestamp default now(),
            time_id             bigint not null
        );
        alter sequence seq_fact_purchases owned by fact_purchases.id;
        comment on table fact_purchases                         is 'Таблица закупка продукции и поступление на склад';
        comment on column fact_purchases.id                     is 'Код факта закупки';
        comment on column fact_purchases.product_id             is 'Код номенклатуры ';
        comment on column fact_purchases.measurement_unit_id    is 'Код единицы измерения ';
        comment on column fact_purchases.product_group_id       is 'Код группы номенклатуры';
        comment on column fact_purchases.vendor_id              is 'Код поставщика ';
        comment on column fact_purchases.quantity               is 'Количество закупленного товара в базовой единице измерения';
        comment on column fact_purchases.amount                 is 'Сумма закупки';
        comment on column fact_purchases.date_add               is 'Дата вставки записи';
        comment on column fact_purchases.time_id                is 'Код временного отрезка закупки';


        exception when others then
            raise notice 'Ошибка при создании таблицы фактов закупки: %', SQLERRM;
            raise;
    end;

 -- Связи
 
   begin

       alter table fact_purchases add constraint pk_fact_purchases primary key (id);
       comment on constraint pk_fact_purchases on fact_purchases is 'Первичный ключ факта закупки';

       alter table fact_purchases add constraint fk_fact_purchases_product
           foreign key (product_id) references d_products (id);
       comment on constraint fk_fact_purchases_product on fact_purchases is 'Связь факта закупки с ресурсом товаров';

       alter table fact_purchases add constraint fk_fact_purchases_measurement_unit
           foreign key (measurement_unit_id) references d_units (id);
       comment on constraint fk_fact_purchases_measurement_unit on fact_purchases is 'Связь факта закупки с ресурсом единиц измерения';

       alter table fact_purchases add constraint fk_fact_purchases_product_group
           foreign key (product_group_id) references d_categories (id);
       comment on constraint fk_fact_purchases_product_group on fact_purchases is 'Связь факта закупки с ресурсом групп товаров';

       alter table fact_purchases add constraint fk_fact_purchases_vendor
           foreign key (vendor_id) references d_suppliers (id);
       comment on constraint fk_fact_purchases_vendor on fact_purchases is 'Связь факта закупки с ресурсом поставщиков';

       exception when others then
           raise notice 'Ошибка при создании ключей и связей фактов закупки: %', SQLERRM;
           raise;
   end;

end $$;