namespace my.validador;

// Importamos la definición externa para poder relacionarla si fuera necesario
using { CE_PURCHASEREQUISITION_0001 as external } from '../srv/external/CE_PURCHASEREQUISITION_0001';

entity Presupuestos {
    key ID          : UUID;
    Departamento    : String(100);
    Presupuesto_Total: Decimal(15,2);
    Consumido       : Decimal(15,2);
    Moneda          : String(3) default 'USD';
}