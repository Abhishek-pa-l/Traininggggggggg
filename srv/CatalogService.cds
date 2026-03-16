using { akshay.db.master,akshay.db.transaction} from '../db/data-model';
using {akshay.myviews} from '../db/CDSViews';


service CatalogService @(path: 'CatalogService',requires: 'authenticated-user') {
    // Entityset which offers all the GET,POST,PUT,DELETE
    // @readonly
    // @Capabilities : {
    //     Updatable:false,
    //     Deletable:false
    //}  // Now employeeset is not to update and delete

    entity EmployeeSet
        @(restrict: [
            { grant:['READ'], to:'Display' , where: 'bankname = $user.bankName'},
            { grant:['WRITE'], to:'Edit'}
        ])
     as projection on master.employees; //automatically get request when we run this only
    entity BusinessPartnerSet as projection on master.businesspartner;
    entity AddressSet
    @(restrict: [
            { grant:['READ'], to:'Display' , where: 'COUNTRY = $user.Country'},
        ])
    as projection on master.address;
    entity POs @(
        odata.draft.enabled:true,
        Common.DefaultValuesFunction: 'getOrderDefault'  //when POs runs its function runs automatically
    ) as projection on transaction.purchaseorder{
        *,
        case OVERALL_STATUS
            when 'A' then 'Approved'
            when 'D' then 'Delivered'
            when 'X' then 'Rejected'
            when 'N' then 'New'
            else 'Pending'
                    end as OverallStatusText: String(10),
        case OVERALL_STATUS
            when 'A' then 3
            when 'D' then 3
            when 'X' then 1
            when 'N' then 2
            else 2
                    end as IconColor: Integer
    }
    actions{ //Add authorization in implementation .js file please check it 
        action boost() returns POs; 
        action setDelivered() returns POs;
        
    };
    entity POItems as projection on transaction.poitems;

    //expose the cds entity
    entity ProductSet as projection on myviews.CDSViews.ProductView;
    // a non instance bound function  If you want multiple ===> array of 
    function getMostExpensiveOrder() returns POs; // It return single purchase order -- Definition

    function getOrderDefault() returns POs;
    function getDummy(email:String(40)) returns String;

    
}