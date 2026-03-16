//Implementation

module.exports = cds.service.impl( async function(){
    //It will look our CatalogService.cds file and get the object of the corresponding entity so that 
    //we can tell capm which entity i want to add generic handler
    const {EmployeeSet,POs} = this.entities; 
    this.before(['UPDATE','CREATE'],EmployeeSet,(req,res)=>{
        console.log("aa gya " + JSON.stringify(req.data));
        var jsonData = req.data;
        if(jsonData.hasOwnProperty("salaryAmount")){
            const salary = jsonData.salaryAmount;
            if(salary > 1000000){
                req.error(500,"salary cannot be above 1 million");
            }
        }
    });

    this.after('READ',EmployeeSet,(req,res)=>{
        console.log(JSON.stringify(res));
        var finalData = [];
        for (let i = 0; i < res.results.length; i++) {
            const element = res.results[i];
            element.salaryAmount = element.salaryAmount * 1.10;
            finalData.push(element);
        }
        finalData.push({
            "ID":"dummy",
            "nameFirst":"Elon",
            "nameLast" : "Musk"
        })
        res.results = finalData;
    });

    //Implementation of the function ,function always return and only get call 
    this.on('getOrderDefault',async(req,res) => {
        try {
            return {OVERALL_STATUS : 'N'}
        } catch (error) {
            return "amigo " + error.toString();
        }
    })
    
    this.on('getMostExpensiveOrder',async(req,res) => {
        try {
            const tx = cds.tx(req);
            const myData = await tx.read(POs).orderBy({
                "GROSS_AMOUNT":'desc'
            }).limit(1);
            return myData;
        } catch (error) {
            return "amigo " + error.toString();
        }
    })

    //Instance bound action
    this.on('setDelivered',async(req,res)=>{
        try {
          
            const POID = req.params[0];
            console.log("Your PO ID was " +JSON.stringify(POID));
            const tx = cds.tx(req);
            await tx.update(POs).with({
                "OVERALL_STATUS" : 'D'
            }).where({ID:POID});
            const reply = tx.read(POs).where({ID:POID});
            return reply;
        } catch (error) {
            return "amigo " + error.toString();
        }
    });

    this.on('getDummy',async(req,res)=>{
        const email = req.data.email;
        const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/ ;
        if(!emailRegex.test(email)){
            req.error(400,"Invalid email address format.")
        }
        else{
            return { message: "Email address is valid."}
        }
    })
    
    this.on('boost',async(req,res)=>{
        try {
            //programmatically check at runtime if the user have the editor permission or not
            req.user.is('Editor') || req.reject(403)
            const POID = req.params[0];
            console.log("Your PO ID was " +JSON.stringify(POID));
            const tx = cds.tx(req);
            await tx.update(POs).with({
                "GROSS_AMOUNT" : { '+=' : 20000}
            }).where({ID:POID});
            const reply = tx.read(POs).where({ID:POID});
            return reply;
        } catch (error) {
            return "amigo " + error.toString();
        }
    });


});