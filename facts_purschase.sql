do $$
begin
	begin
        drop table if exists fact_sales cascade;
        drop sequence if exists seq_fact_sales cascade;
        drop table if exists fact_personnel cascade;
        drop sequence if exists seq_fact_personnel cascade;
    end;

	begin
        create sequence seq_fact_sales;
        comment on sequence seq_fact_sales is 'Счётчик внутренних кодов фактов продаж';

        create table fact_sales
        (
            id                  bigint default nextval('public.seq_fact_sales') not null,
            company_id          bigint not null,
            time_id             bigint not null,
            cash_amount         numeric(18,2) not null default 0,
            cashless_amount     numeric(18,2) not null default 0,
            refund_amount       numeric(18,2) not null default 0,
            bank_commission     numeric(18,2) not null default 0,
            date_add            timestamp default now()
        );
        alter sequence seq_fact_sales owned by fact_sales.id;
        comment on table fact_sales                         is 'Факт выручки по организации и периоду';
        comment on column fact_sales.id                     is 'Код факта продаж';
        comment on column fact_sales.company_id             is 'Код организации';
        comment on column fact_sales.time_id                is 'Код временного отрезка';
        comment on column fact_sales.cash_amount            is 'Сумма оплаты наличными за период';
        comment on column fact_sales.cashless_amount        is 'Сумма безналичной оплаты за период';
        comment on column fact_sales.refund_amount          is 'Сумма возвратов за период';
        comment on column fact_sales.bank_commission        is 'Комиссия банка за период';
        comment on column fact_sales.date_add               is 'Дата вставки записи';

        exception when others then
            raise notice 'Ошибка при создании таблицы фактов продаж: %', SQLERRM;
            raise;
    end;

    begin
        alter table fact_sales add constraint pk_fact_sales primary key (id);

        exception when others then
            raise notice 'Ошибка при создании ключей и связей фактов продаж: %', SQLERRM;
            raise;
    end;

    begin
        create sequence seq_fact_personnel;
        comment on sequence seq_fact_personnel is 'Счётчик внутренних кодов фактов персонала';

        create table fact_personnel
        (
            id              bigint default nextval('public.seq_fact_personnel') not null,
            employee_id     bigint not null,
            job_id          bigint not null,
            job_title       text not null,
            hours           numeric(10,2) not null,
            rate_per_hour   numeric(10,2) not null,
            date_add        timestamp default now(),
            time_id         bigint not null
        );
        alter sequence seq_fact_personnel owned by fact_personnel.id;
        comment on table fact_personnel is 'Факт отработанных часов и расчётной оплаты персонала';
        comment on column fact_personnel.id is 'Код факта персонала';
        comment on column fact_personnel.employee_id is 'Код сотрудника';
        comment on column fact_personnel.job_id is 'Внешний код должности';
        comment on column fact_personnel.job_title is 'Название должности';
        comment on column fact_personnel.hours is 'Количество отработанных часов за период';
        comment on column fact_personnel.rate_per_hour is 'Ставка оплаты за час';
        comment on column fact_personnel.date_add is 'Дата вставки записи';
        comment on column fact_personnel.time_id is 'Код временного отрезка';

        exception when others then
            raise notice 'Ошибка при создании таблицы фактов персонала: %', SQLERRM;
            raise;
    end;

    begin
        alter table fact_personnel add constraint pk_fact_personnel primary key (id);
        alter table fact_personnel add constraint fk_fact_personnel_employee
            foreign key (employee_id) references d_employees (id);
        alter table fact_personnel add constraint chk_fact_personnel_hours
            check (hours >= 0);
        alter table fact_personnel add constraint chk_fact_personnel_rate
            check (rate_per_hour >= 0);

        exception when others then
            raise notice 'Ошибка при создании ключей и ограничений фактов персонала: %', SQLERRM;
            raise;
    end;
end $$;
