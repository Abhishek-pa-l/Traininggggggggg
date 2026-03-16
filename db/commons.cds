namespace akshay.commons;
using { Currency } from '@sap/cds/common';


//domain fixed values
type Gender :String(1) enum{
    male='M';
    female='F';
    undisclosed='U';
};

//when we put amount in SAP we always provided a reference field called currencyCode
// when we put quantity in SAP we always provide a unit of measures
type AmountT : Decimal(10,2) @(
    Semantics.amount.currencyCode : 'CURRENCY_code',
    sap.unit: 'CURRENCY_code' 
);

//aspects
aspect Amount :{
    CURRENCY: Currency @title : '{i18n>XLBL_CURR}';
    GROSS_AMOUNT:AmountT @title : '{i18n>XLBL_GROSS}';
    NET_AMOUNT:AmountT @title : '{i18n>XLBL_NET}';
    TAX_AMOUNT:AmountT @title : '{i18n>XLBL_TAX}';
}


type Guid : String(32);



//add phone number and email with validation

type PhoneNumber : String(30) @assert.format : '/^\+?[1-9]\d{0,2}[-\s]?\d{4,14}$/';
type EmailAddress : String(255);//@assert.format : '/^[^\s@]+@[^\s@]+\.[^\s@]+$/';
