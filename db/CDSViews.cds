namespace akshay.myviews;

using {akshay.db.master , akshay.db.transaction} from './data-model';

context CDSViews {
    define view ![POWorklist] as
        select from transaction.purchaseorder{
            key PO_ID as ![PurchaseOrderId],
            key Items.PO_ITEM_POS as ![ItemPosition],
            PARTNER_GUID.BP_ID as ![PartnerId],
            PARTNER_GUID.COMPANY_NAME as ![CompanyName],
            Items.GROSS_AMOUNT as![GrossAmount],
            Items.NET_AMOUNT as ![NetAmount],
            Items.TAX_AMOUNT as ![TaxAmount],
            Items.CURRENCY as ![CurrencyCode],
            OVERALL_STATUS as ![Status],
            Items.PRODUCT_GUID.CATEGORY as ![Category],
            Items.PRODUCT_GUID.DESCRIPTION as ![ProductName],
            PARTNER_GUID.ADDRESS_GUID.COUNTRY as ![Country],
            PARTNER_GUID.ADDRESS_GUID.CITY as ![City],
        }

    define view ![ProductHelpView] as 
        select from master.product{
            @EndUserText.Label:[
                {language:'EN' , text:'Product Id'},
                {language:'HI' , text:'उत्पाद आयडी'}
            ]
            PRODUCT_ID as ![ProductId],
            @EndUserText.Label:[
                {language:'EN' , text:'Description'},
                {language:'HI' , text:'विवरण'}
            ]
            DESCRIPTION as ![Description],
            @EndUserText.Label:[
                {language:'EN' , text:'Category'},
                {language:'HI' , text:'वर्ग'}
            ]
            CATEGORY as ![Category],
            PRICE as ![Price],
            CURRENCY_CODE as ![CurrencyCode],
            SUPPLIER_GUID.COMPANY_NAME as ![SupplierName],
        }

    define view ![ItemView] as
        select from transaction.poitems{
            key PARENT_KEY.PARTNER_GUID.NODE_KEY as ![SupplierId],
            key PRODUCT_GUID.NODE_KEY as ![ProductKey],
            GROSS_AMOUNT as ![GrossAmount],
            NET_AMOUNT as ![NetAmount],
            TAX_AMOUNT as ![TaxAmount],
            CURRENCY as ![CurrencyCode],
            PARENT_KEY.OVERALL_STATUS as ![Status],
        }; 

    define view ![ProductView] as 
        select from master.product 
        mixin{
            //Mixin -- is a keyword to define lose coupling of dependent data 
            //which tells framework to never load the dependant data until requested
            PO_ITEMS:Association to many ItemView on PO_ITEMS.ProductKey = $projection.ProductId
        } into{
            NODE_KEY as ![ProductId],
            DESCRIPTION as ![ProductName],
            CATEGORY as ![Category],
            SUPPLIER_GUID.BP_ID as ![SupplierId],
            SUPPLIER_GUID.COMPANY_NAME as ![SupplierName],
            SUPPLIER_GUID.ADDRESS_GUID.COUNTRY as ![Country],

            //exposed association at the runtime the data will be loaded on demand -- lazy loading
            PO_ITEMS as ![To_Items], // It will not show 
        };

    define view CProductSalesAnalytics as 
        select from ProductView{
            key ProductName,
            Country,
            round(sum(To_Items.GrossAmount),2) as ![TotalPurchaseAmount] : Decimal(15,2),
            To_Items.CurrencyCode
        } group by ProductName,Country,To_Items.CurrencyCode
}