do $$
begin

drop table if exists d_products;
drop sequence if exists seq_d_products;
create sequence seq_d_products;
create table d_products
(
    id           bigint primary key default nextval('seq_d_products'),
    source_id    bigint not null unique,
    product_name text,
    flag         smallint,
    date_add     timestamp default now()
);

drop table if exists d_categories;
drop sequence if exists seq_d_categories;
create sequence seq_d_categories;
create table d_categories
(
    id               bigint primary key default nextval('seq_d_categories'),
    source_id        bigint not null unique,
    category_name    text,
    parent_source_id bigint,
    date_add         timestamp default now()
);

drop table if exists d_units;
drop sequence if exists seq_d_units;
create sequence seq_d_units;
create table d_units
(
    id                bigint primary key default nextval('seq_d_units'),
    source_id         bigint not null unique,
    unit_name         text,
    conversion_factor float,
    date_add           timestamp default now()
);

drop table if exists d_suppliers;
drop sequence if exists seq_d_suppliers;
create sequence seq_d_suppliers;
create table d_suppliers
(
    id              bigint primary key default nextval('seq_d_suppliers'),
    source_id       bigint not null unique,
    supplier_name   text,
    group_source_id bigint,
    group_name      text,
    date_add        timestamp default now()
);

drop table if exists d_warehouses;
drop sequence if exists seq_d_warehouses;
create sequence seq_d_warehouses;
create table d_warehouses
(
    id             bigint primary key default nextval('seq_d_warehouses'),
    source_id      bigint not null unique,
    warehouse_name text,
    date_add       timestamp default now()
);

drop table if exists d_organizations;
drop sequence if exists seq_d_organizations;
create sequence seq_d_organizations;
create table d_organizations
(
    id                bigint primary key default nextval('seq_d_organizations'),
    source_id         bigint not null unique,
    organization_name text,
    inn               text,
    kpp               text,
    date_add          timestamp default now()
);

drop table if exists d_employees;
drop sequence if exists seq_d_employees;
create sequence seq_d_employees;
create table d_employees
(
    id         bigint primary key default nextval('seq_d_employees'),
    source_id  bigint not null unique,
    lastname   text,
    firstname  text,
    middlename text,
    percentage float,
    date_add   timestamp default now()
);

drop table if exists d_roles;
drop sequence if exists seq_d_roles;
create sequence seq_d_roles;
create table d_roles
(
    id        bigint primary key default nextval('seq_d_roles'),
    source_id bigint not null unique,
    role_name text,
    date_add  timestamp default now()
);

drop table if exists d_storage_operations;
drop sequence if exists seq_d_storage_operations;
create sequence seq_d_storage_operations;
create table d_storage_operations
(
    id               bigint primary key default nextval('seq_d_storage_operations'),
    source_id        bigint not null unique,
    operation_name   text,
    operation_factor smallint,
    date_add         timestamp default now()
);

drop table if exists d_transactions;
drop sequence if exists seq_d_transactions;
create sequence seq_d_transactions;
create table d_transactions
(
    id               bigint primary key default nextval('seq_d_transactions'),
    source_id        bigint not null unique,
    transaction_name text,
    preview_group    text,
    date_add         timestamp default now()
);

drop table if exists d_writeoff_reasons;
drop sequence if exists seq_d_writeoff_reasons;
create sequence seq_d_writeoff_reasons;
create table d_writeoff_reasons
(
    id          bigint primary key default nextval('seq_d_writeoff_reasons'),
    source_id   bigint not null unique,
    reason_name text,
    date_add    timestamp default now()
);

end $$;