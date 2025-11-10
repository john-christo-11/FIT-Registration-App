//
//  CourseCollectionViewCell.swift
//  FITARegistrationApp
//
//  Created by John Christopher on 03/11/25.
//

import UIKit

class CourseCollectionViewCell: UICollectionViewCell {

    // MARK: - Outlets
    @IBOutlet weak var courseNameLabel: UILabel!
    @IBOutlet weak var tutorLabel: UILabel!
    @IBOutlet weak var coordinatorLabel: UILabel!
    @IBOutlet weak var feesLabel: UILabel!
    @IBOutlet weak var durationLabel: UILabel!
    @IBOutlet weak var subscribeButton: UIButton!
    @IBOutlet weak var deleteImageView: UIImageView!
    @IBOutlet weak var stackView: UIStackView!

    // MARK: - Action Closures
    var subscribeAction: (() -> Void)?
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

        // Subscribe Button Styling
        subscribeButton.layer.cornerRadius = 8
        subscribeButton.backgroundColor = .systemBlue
        subscribeButton.setTitleColor(.white, for: .normal)

        // Delete Image Setup
        deleteImageView.tintColor = .systemRed
        deleteImageView.isUserInteractionEnabled = true
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(deleteTapped))
        deleteImageView.addGestureRecognizer(tapGesture)

    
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

    // MARK: - Actions
    @IBAction func subscribeTapped(_ sender: UIButton) {
        subscribeAction?()
    }

    @objc private func deleteTapped() {
        deleteAction?()
    }
}
