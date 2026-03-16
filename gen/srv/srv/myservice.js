// Implementation
const cds = require("@sap/cds");
const {employees} = cds.entities("akshay.db.master");

module.exports = (srv) => {
    srv.on('akshaytrainings',(req,res) => {
        return "Hello " + req.data.input;
    })
    
    //Implementation of custom READ handler
    srv.on("READ","EmployeeSrv",async(req,res)=>{
        const results = await cds.tx(req).run(SELECT.from(employees).where(
            {
                "salaryAmount": {
                                    ">":55000
                                }
            }
        ))
        return results;
    });

}