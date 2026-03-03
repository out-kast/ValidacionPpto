using { my.validador as my } from '../db/schema.cds';
using { CE_PURCHASEREQUISITION_0001 as external } from './external/CE_PURCHASEREQUISITION_0001';

service PresupuestoService {
    entity Presupuestos as projection on my.Presupuestos;

    @readonly
    entity SolicitudesCompra as projection on external.PurchaseReqn {
        key PurchaseRequisition,
        PurchaseRequisitionType,
        // Definimos la redirección con la condición ON explícita para que CAP no proteste
        _PurchaseRequisitionItem : redirected to SolicitudesItems 
            on _PurchaseRequisitionItem.PurchaseRequisition = PurchaseRequisition
    };

    @readonly
    entity SolicitudesItems as projection on external.PurchaseReqnItem {
        key PurchaseRequisition,
        key PurchaseRequisitionItem,
        RequestedQuantity,
        PurchaseRequisitionPrice,
        PurReqnItemCurrency,
        Plant,
        // Incluimos la asociación de regreso oculta para satisfacer al compilador
        _PurReqn : Association to SolicitudesCompra on _PurReqn.PurchaseRequisition = PurchaseRequisition
    };
}

annotate PresupuestoService.Presupuestos with @(
    UI.SelectionPresentationVariant #Default : {
        $Type : 'UI.SelectionPresentationVariantType',
        SelectionVariant : {
            $Type : 'UI.SelectionVariantType',
            SelectOptions : [
            ],
        },
        PresentationVariant : {
            $Type : 'UI.PresentationVariantType',
            VisualMode : #Table,
            RequestAtLeast : [ ID ],
            // Esta es la propiedad clave para cargar datos al inicio
            SearchAttributes : {
                $Type : 'UI.SearchAttributesType',
            },
        },
    }
);

// Forzamos a que el List Report use la variante por defecto
annotate PresupuestoService.Presupuestos with @(
    UI.LineItem : [
        { Value: Departamento },
        { Value: Presupuesto_Total },
        { Value: Consumido },
        { Value: Moneda }
    ]
);