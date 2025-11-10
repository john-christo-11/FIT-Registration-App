//
//  CourseEntity+CoreDataProperties.swift
//  FITARegistrationApp
//
//  Created by John Christopher on 04/11/25.
//
//

import Foundation
import CoreData


extension CourseEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<CourseEntity> {
        return NSFetchRequest<CourseEntity>(entityName: "CourseEntity")
    }

    @NSManaged public var category: String?
    @NSManaged public var coordinatorName: String?
    @NSManaged public var courseName: String?
    @NSManaged public var duration: String?
    @NSManaged public var fees: String?
    @NSManaged public var id: UUID?
    @NSManaged public var tutorName: String?
    @NSManaged public var students: NSSet?

}

extension CourseEntity : Identifiable {

}
