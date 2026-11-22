select p.id as source_id, p.[description] as product_name, p.flaging as flag
from dbo.product p
order by p.id;

select 'insert into d_products(source_id, product_name, flag) values ('
    + cast(p.id as varchar(max)) + ', '''
    + replace(p.[description], '''', '''''') + ''', '
    + coalesce(cast(p.flaging as varchar(max)), 'null') + ');'
    as [sql]
from dbo.product p
order by p.id;


select c.id as source_id, c.[description] as category_name,
       case when coalesce(c.ParentID, 0) = 0 then null else c.ParentID end as parent_source_id
from dbo.category c
order by c.id;

select 'insert into d_categories(source_id, category_name, parent_source_id) values ('
    + cast(c.id as varchar(max)) + ', '''
    + replace(c.[description], '''', '''''') + ''', '
    + coalesce(cast(case when coalesce(c.ParentID, 0) = 0 then null else c.ParentID end as varchar(max)), 'null') + ');'
    as [sql]
from dbo.category c
order by c.id;


select s.ID as source_id, s.sizeid as unit_name, s.portionrate as conversion_factor
from dbo.[size] s
order by s.ID;

select 'insert into d_units(source_id, unit_name, conversion_factor) values ('
    + cast(s.ID as varchar(max)) + ', '''
    + replace(s.sizeid, '''', '''''') + ''', '
    + coalesce(cast(s.portionrate as varchar(max)), 'null') + ');'
    as [sql]
from dbo.[size] s
order by s.ID;


select v.id as source_id, v.clientid as supplier_name, v.clientgroup as group_source_id,
       g.[description] as group_name
from dbo.vendors v
left join dbo.vendorgroup g on g.vendorgroupid = v.clientgroup
order by v.id;

select 'insert into d_suppliers(source_id, supplier_name, group_source_id, group_name) values ('
    + cast(v.id as varchar(max)) + ', '''
    + replace(v.clientid, '''', '''''') + ''', '
    + coalesce(cast(v.clientgroup as varchar(max)), 'null') + ', '
    + coalesce('''' + replace(g.[description], '''', '''''') + '''', 'null') + ');'
    as [sql]
from dbo.vendors v
left join dbo.vendorgroup g on g.vendorgroupid = v.clientgroup
order by v.id;


select s.id as source_id, s.[description] as warehouse_name
from dbo.storages s
order by s.id;

select 'insert into d_warehouses(source_id, warehouse_name) values ('
    + cast(s.id as varchar(max)) + ', '''
    + replace(s.[description], '''', '''''') + ''');'
    as [sql]
from dbo.storages s
order by s.id;


select c.ID as source_id, c.CompanyName as organization_name, c.INN, c.KPP
from dbo.bm_Companies c
order by c.ID;

select 'insert into d_organizations(source_id, organization_name, inn, kpp) values ('
    + cast(c.ID as varchar(max)) + ', '''
    + replace(c.CompanyName, '''', '''''') + ''', '
    + coalesce('''' + replace(c.INN, '''', '''''') + '''', 'null') + ', '
    + coalesce('''' + replace(c.KPP, '''', '''''') + '''', 'null') + ');'
    as [sql]
from dbo.bm_Companies c
order by c.ID;


select p.personid as source_id, p.lastname, p.firstname, p.middlename, p.[percent] as percentage
from dbo.personnel p
order by p.personid;

select 'insert into d_employees(source_id, lastname, firstname, middlename, percentage) values ('
    + cast(p.personid as varchar(max)) + ', '''
    + replace(coalesce(p.lastname, ''), '''', '''''') + ''', '''
    + replace(coalesce(p.firstname, ''), '''', '''''') + ''', '''
    + replace(coalesce(p.middlename, ''), '''', '''''') + ''', '
    + coalesce(cast(p.[percent] as varchar(max)), 'null') + ');'
    as [sql]
from dbo.personnel p
order by p.personid;


drop table if exists #roles;

select s.securityaccessid as source_id, s.[description] as role_name
into #roles
from dbo.securityaccess s
union all
select distinct p.securityaccess, 'Не определена'
from dbo.personnel p
where p.securityaccess is not null
  and not exists (select 1 from dbo.securityaccess s2
                  where s2.securityaccessid = p.securityaccess);

select source_id, role_name from #roles order by source_id;

select 'insert into d_roles(source_id, role_name) values ('
    + cast(r.source_id as varchar(max)) + ', '''
    + replace(r.role_name, '''', '''''') + ''');'
    as [sql]
from #roles r
order by r.source_id;


select o.ID as source_id, o.[Description] as operation_name, o.Factor as operation_factor
from dbo.bm_StorageOperationsType o
order by o.ID;

select 'insert into d_storage_operations(source_id, operation_name, operation_factor) values ('
    + cast(o.ID as varchar(max)) + ', '''
    + replace(o.[Description], '''', '''''') + ''', '
    + coalesce(cast(o.Factor as varchar(max)), 'null') + ');'
    as [sql]
from dbo.bm_StorageOperationsType o
order by o.ID;


select t.transtypeid as source_id, t.[description] as transaction_name, t.PreviewGroupType as preview_group
from dbo.transtype t
where exists (select 1 from dbo.journal j where j.transtype = t.transtypeid)
order by t.transtypeid;

select 'insert into d_transactions(source_id, transaction_name, preview_group) values ('
    + cast(t.transtypeid as varchar(max)) + ', '''
    + replace(t.[description], '''', '''''') + ''', '
    + coalesce('''' + replace(t.PreviewGroupType, '''', '''''') + '''', 'null') + ');'
    as [sql]
from dbo.transtype t
where exists (select 1 from dbo.journal j where j.transtype = t.transtypeid)
order by t.transtypeid;


select r.ID as source_id, r.[Description] as reason_name
from dbo.bm_ReasonDebit r
order by r.ID;

select 'insert into d_writeoff_reasons(source_id, reason_name) values ('
    + cast(r.ID as varchar(max)) + ', '''
    + replace(r.[Description], '''', '''''') + ''');'
    as [sql]
from dbo.bm_ReasonDebit r
order by r.ID;