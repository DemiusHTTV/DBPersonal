select
    (year(vw.TicketDate) - 2012) * 12 + month(vw.TicketDate) as time_id,
    t1.CompanyID as company_id,
    sum(case 
        when vw.PreviewGroupType = 'POS' then vw.amount
            else 0
        end) as amount
from dbo.vw_SalesTicketInfo as vw
inner join dbo.storages as t1
    on t1.id = vw.StorageID
where vw.StorageID > 0
  and vw.status = 0
  and vw.TicketDate >= '2023-01-01'
  and vw.TicketDate <  '2029-01-01'
group by
    (year(vw.TicketDate) - 2012) * 12 + month(vw.TicketDate),
    t1.CompanyID
order by
    time_id,
    company_id;


select 'insert into fact_purchases(product_id, measurement_unit_id, vendor_id, quantity, amount, time_id) values ('
    + cast(o.ProductID as varchar(max)) + ', '
    + cast(p.SizeID as varchar(max)) + ', '
    + cast(o.VendorID as varchar(max)) + ', '
    + cast(sum(o.Count) as varchar(max)) + ', '
    + cast(sum(o.Amount) as varchar(max)) + ', '
    + cast((year(d.Period) - 2012) * 12 + month(d.Period) as varchar(max))
    + ');'
    as [sql]
from dbo.bm_StorageOperations o
join dbo.bm_JournalBarnetDocs d on d.ID = o.DocumentID
join dbo.product p on p.id = o.ProductID
where o.OperationID = 1
  and d.DocumentTypeID = 4
  and d.IsUse = 1
group by
    (year(d.Period) - 2012) * 12 + month(d.Period),
    o.VendorID,
    o.ProductID,
    p.SizeID
order by 1, 2, 3;