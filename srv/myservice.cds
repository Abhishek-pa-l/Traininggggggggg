// service definition
using {akshay.db.master.employees} from '../db/data-model';

service MyService {
    function akshaytrainings(input:String(80)) returns String;
    entity EmployeeSrv as projection on employees;
}