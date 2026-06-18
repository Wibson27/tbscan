//
//  PersistenceController.swift
//  tbscan
//
//  Core Data stack built from a programmatic NSManagedObjectModel.
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        let model = PersistenceController.makeModel()
        container = NSPersistentContainer(name: "TBScan", managedObjectModel: model)

        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { _, error in
            if let error = error {
                assertionFailure("Core Data store failed to load: \(error)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
    }

    private static func makeModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()

        let entity = NSEntityDescription()
        entity.name = ScreeningRecord.entityName
        entity.managedObjectClassName = NSStringFromClass(ScreeningRecord.self)

        func attr(_ name: String, _ type: NSAttributeType, optional: Bool = false) -> NSAttributeDescription {
            let a = NSAttributeDescription()
            a.name = name
            a.attributeType = type
            a.isOptional = optional
            return a
        }

        entity.properties = [
            attr("id", .UUIDAttributeType),
            attr("scanDate", .dateAttributeType),
            attr("patientName", .stringAttributeType),
            attr("patientAge", .integer16AttributeType),
            attr("patientSex", .stringAttributeType),
            attr("symptomPersistentCough", .booleanAttributeType),
            attr("symptomWeightLoss", .booleanAttributeType),
            attr("symptomNightSweats", .booleanAttributeType),
            attr("symptomFever", .booleanAttributeType),
            attr("symptomChestPain", .booleanAttributeType),
            attr("symptomCoughingBlood", .booleanAttributeType),
            attr("symptomFatigue", .booleanAttributeType),
            attr("additionalNotes", .stringAttributeType, optional: true),
            attr("xrayImageData", .binaryDataAttributeType, optional: true),
            attr("classificationLabel", .stringAttributeType),
            attr("confidenceNormal", .doubleAttributeType),
            attr("confidencePneumonia", .doubleAttributeType),
            attr("confidenceTB", .doubleAttributeType),
            attr("riskLevel", .stringAttributeType)
        ]

        model.entities = [entity]
        return model
    }
}
