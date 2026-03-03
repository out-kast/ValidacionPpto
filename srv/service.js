const cds = require('@sap/cds');

module.exports = cds.service.impl(async function() {
    const { Presupuestos, SolicitudesItems } = this.entities;

    // Conectamos con el sistema externo de S/4HANA (definido en package.json)
    const apiS4 = await cds.connect.to('CE_PURCHASEREQUISITION_0001');

    // Lógica que se ejecuta ANTES de crear un presupuesto en nuestra DB local
    this.before('CREATE', Presupuestos, async (req) => {
        const nuevoPresupuesto = req.data;

        console.log(`Validando presupuesto para el Centro de Coste: ${nuevoPresupuesto.centroCoste}`);

        // 1. Consultamos las Solicitudes de Compra reales en S/4HANA para ese Centro de Coste
        // Nota: En la API real el campo puede llamarse 'CostCenter' o similar. 
        // Usamos la entidad que proyectamos en el .cds
        const itemsS4 = await apiS4.run(
            SELECT.from(SolicitudesItems)
                  .where({ Plant: nuevoPresupuesto.centroCoste }) // Ajusta según el campo real (Plant/CostCenter)
        );

        // 2. Sumamos el valor total de las solicitudes pendientes
        const totalSolicitado = itemsS4.reduce((acc, item) => {
            return acc + (Number(item.RequestedQuantity) * Number(item.PurchaseRequisitionPrice));
        }, 0);

        console.log(`Total encontrado en S/4HANA: ${totalSolicitado}`);

        // 3. Validación: Si lo solicitado supera el presupuesto que se intenta registrar
        if (totalSolicitado > nuevoPresupuesto.monto) {
            return req.error(400, `Presupuesto insuficiente. Las solicitudes actuales (${totalSolicitado}) ya superan el monto de ${nuevoPresupuesto.monto}`);
        }
        
        // Si todo está bien, CAP continúa con el CREATE automáticamente
    });
});