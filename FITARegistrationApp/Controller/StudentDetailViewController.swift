//
//  StudentDetailViewController.swift
//  FITARegistrationApp
//
//  Created by John Christopher on 05/11/25.
//

import UIKit

class StudentDetailViewController: UIViewController {

    // MARK: - Outlets
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var phoneLabel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var whatsappLabel: UILabel!
    @IBOutlet weak var addressLabel: UILabel!
    @IBOutlet weak var degreeNameLabel: UILabel!
    @IBOutlet weak var courseNameLabel: UILabel!
    @IBOutlet weak var durationLabel: UILabel!
    @IBOutlet weak var feesLabel: UILabel!
    @IBOutlet weak var tutorNameLabel: UILabel!
    @IBOutlet weak var coordinatorNameLabel: UILabel!
    @IBOutlet weak var friend1Label: UILabel!
    @IBOutlet weak var friend2Label: UILabel!
    @IBOutlet weak var experienceLabel: UILabel!
    @IBOutlet weak var placementLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!

    // MARK: - Properties
    var student: StudentEntity?

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
    }

    // MARK: - Private Methods
    private func configureUI() {
        guard let student = student else { return }

        // Basic Info
        nameLabel.text = student.name ?? "-"
        phoneLabel.text = student.phone ?? "-"
        emailLabel.text = student.email ?? "-"
        whatsappLabel.text = student.whatsapp ?? "-"
        addressLabel.text = student.address ?? "-"

        // Education & Course Info
        degreeNameLabel.text = student.degreeName ?? "-"
        courseNameLabel.text = student.courseName ?? "-"
        durationLabel.text = student.duration ?? "-"
        feesLabel.text = student.fees ?? "-"
        tutorNameLabel.text = student.tutorName ?? "-"
        coordinatorNameLabel.text = student.coordinatorName ?? "-"

        // Friends - combined name & phone
        if let f1Name = student.friend1Name, !f1Name.isEmpty,
           let f1Phone = student.friend1Phone, !f1Phone.isEmpty {
            friend1Label.text = "\(f1Name) - \(f1Phone)"
        } else if let f1Name = student.friend1Name {
            friend1Label.text = f1Name
        } else {
            friend1Label.text = "-"
        }

        if let f2Name = student.friend2Name, !f2Name.isEmpty,
           let f2Phone = student.friend2Phone, !f2Phone.isEmpty {
            friend2Label.text = "\(f2Name) - \(f2Phone)"
        } else if let f2Name = student.friend2Name {
            friend2Label.text = f2Name
        } else {
            friend2Label.text = "-"
        }

        // Boolean display
        experienceLabel.text = student.isExperienced ? "Fresher" : "Experienced"
        placementLabel.text = student.placementAssistance ? "No" : "Yes"

        // Date formatting
        if let date = student.date {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            dateLabel.text = formatter.string(from: date)
        } else {
            dateLabel.text = "-"
        }
    }
}
