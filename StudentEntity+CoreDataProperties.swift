//
//  StudentEntity+CoreDataProperties.swift
//  FITARegistrationApp
//
//  Created by John Christopher on 04/11/25.
//
//

import Foundation
import CoreData


extension StudentEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<StudentEntity> {
        return NSFetchRequest<StudentEntity>(entityName: "StudentEntity")
    }

    @NSManaged public var address: String?
    @NSManaged public var coordinatorName: String?
    @NSManaged public var courseName: String?
    @NSManaged public var date: Date?
    @NSManaged public var degreeName: String?
    @NSManaged public var duration: String?
    @NSManaged public var email: String?
    @NSManaged public var fees: String?
    @NSManaged public var friend1Name: String?
    @NSManaged public var friend1Phone: String?
    @NSManaged public var friend2Name: String?
    @NSManaged public var friend2Phone: String?
    @NSManaged public var id: UUID?
    @NSManaged public var isExperienced: Bool
    @NSManaged public var name: String?
    @NSManaged public var phone: String?
    @NSManaged public var placementAssistance: Bool
    @NSManaged public var tutorName: String?
    @NSManaged public var whatsapp: String?
    @NSManaged public var course: CourseEntity?

}

extension StudentEntity : Identifiable {

}
