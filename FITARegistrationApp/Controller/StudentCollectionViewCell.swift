//
//  StudentCollectionViewCell.swift
//  FITARegistrationApp
//
//  Created by John Christopher on 04/11/25.
//

import UIKit

class StudentCollectionViewCell: UICollectionViewCell {

    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var phoneLabel: UILabel!
    @IBOutlet weak var courseLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }

    private func setupUI() {
        contentView.layer.cornerRadius = 10
        contentView.layer.borderWidth = 0.5
        contentView.layer.borderColor = UIColor.systemGray4.cgColor
        contentView.layer.masksToBounds = true
    }

    func configure(with student: StudentEntity) {
        nameLabel.text = student.name ?? "N/A"
        phoneLabel.text = student.phone ?? "N/A"
        courseLabel.text = student.courseName ?? "N/A"
    }
}
