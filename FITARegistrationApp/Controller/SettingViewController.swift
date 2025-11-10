//
//  SettingViewController.swift
//  FITARegistrationApp
//
//  Created by John Christopher on 06/11/25.
//

import UIKit

class SettingViewController: UIViewController {

    // MARK: - Outlets
    @IBOutlet weak var addStudentButton: UIButton!
    @IBOutlet weak var addButton: UIButton!

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    // MARK: - UI Setup
    private func setupUI() {
        title = "Settings"
        view.backgroundColor = .systemBackground

        addStudentButton.layer.cornerRadius = 10
        addButton.layer.cornerRadius = 10
        
    }

    // MARK: - Actions

    @IBAction func addStudentButtonTapped(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let addVC = storyboard.instantiateViewController(withIdentifier: "AddStudentViewController") as? AddStudentViewController else {
            showAlert(title: "Error", message: "Add Student screen not found.")
            return
        }
        navigationController?.pushViewController(addVC, animated: true)
    }

    @IBAction func addButtonTapped(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let addVC = storyboard.instantiateViewController(withIdentifier: "AddCourseViewController") as? AddCourseViewController else {
            showAlert(title: "Error", message: "Add Course screen not found.")
            return
        }
        navigationController?.pushViewController(addVC, animated: true)
    }

    // MARK: - Helper Alert Function
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
}
