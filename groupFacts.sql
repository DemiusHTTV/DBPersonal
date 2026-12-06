select
    o.ProductID as product_id,
    p.SizeID as measurement_unit_id,
    o.VendorID as vendor_id,
    sum(o.Count) as quantity,
    sum(o.Amount) as amount,
    (year(d.Period) - 2012) * 12 + month(d.Period) as time_id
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
order by 6, 3, 1;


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