//
//  CourseListCollectionViewCell.swift
//  FITARegistrationApp
//
//  Created by John Christopher on 03/11/25.
//

import UIKit

class CourseListCollectionViewCell: UICollectionViewCell {

    // MARK: - Outlets
    @IBOutlet weak var courseNameLabel: UILabel!
    @IBOutlet weak var tutorLabel: UILabel!
    @IBOutlet weak var coordinatorLabel: UILabel!
    @IBOutlet weak var feesLabel: UILabel!
    @IBOutlet weak var durationLabel: UILabel!
    @IBOutlet weak var deleteImageView: UIImageView!
    @IBOutlet weak var stackView: UIStackView!

    // MARK: - Delete Action
    var deleteAction: (() -> Void)?

    // MARK: - Lifecycle
    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }

    // MARK: - UI Setup
    private func setupUI() {
        // Card Style
        contentView.layer.cornerRadius = 12
        contentView.layer.borderWidth = 0.6
        contentView.layer.borderColor = UIColor.systemGray4.cgColor
        contentView.layer.masksToBounds = true

        // Delete Icon Setup
        deleteImageView.tintColor = .systemRed
        deleteImageView.isUserInteractionEnabled = true
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(deleteTapped))
        deleteImageView.addGestureRecognizer(tapGesture)

        // StackView
        stackView.spacing = 8
    }

    // MARK: - Configuration
    func configure(with course: CourseEntity) {
        courseNameLabel.text = course.courseName ?? "N/A"
        tutorLabel.text = "Tutor: \(course.tutorName ?? "N/A")"
        coordinatorLabel.text = "Coordinator: \(course.coordinatorName ?? "N/A")"
        feesLabel.text = "Fees: ₹\(course.fees ?? "N/A")"
        durationLabel.text = "Duration: \(course.duration ?? "N/A")"
    }

    // MARK: - Delete Action
    @objc private func deleteTapped() {
        deleteAction?()
    }
}
