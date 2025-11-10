//
//  AddStudentViewController.swift
//  FITARegistrationApp
//
//  Created by John Christopher on 04/11/25.
//

import UIKit
import CoreData

class AddStudentViewController: UIViewController {

    // MARK: - Outlets
    @IBOutlet weak var nameTextField: UITextField!
    @IBOutlet weak var phoneTextField: UITextField!
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var whatsappTextField: UITextField!
    @IBOutlet weak var addressTextField: UITextField!
    @IBOutlet weak var degreeTextField: UITextField!
    
    @IBOutlet weak var friend1NameTextField: UITextField!
    @IBOutlet weak var friend1PhoneTextField: UITextField!
    @IBOutlet weak var friend2NameTextField: UITextField!
    @IBOutlet weak var friend2PhoneTextField: UITextField!
    
    @IBOutlet weak var placementSwitch: UISwitch!
    @IBOutlet weak var experienceSwitch: UISwitch!
    @IBOutlet weak var dateTextField: UITextField!
    @IBOutlet weak var courseTextField: UITextField!
    
    // MARK: - Properties
    private let datePicker = UIDatePicker()
    private var selectedCourse: CourseEntity?

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupDatePicker()
        setupCourseTextField()
        setCurrentDate()
    }
}

// MARK: - Course Selection
extension AddStudentViewController: CourseSelectionDelegate2 {
    
    @IBAction func selectCourseButtonTapped(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let courseVC = storyboard.instantiateViewController(withIdentifier: "SelectCourseViewController") as? SelectCourseViewController else {
            showAlert(title: "Error", message: "Could not find SelectCourseViewController in storyboard.")
            return
        }
        
        courseVC.delegate = self
        navigationController?.pushViewController(courseVC, animated: true)
    }
    
    func didSelectCourse(_ course: CourseEntity) {
        selectedCourse = course
        courseTextField.text = course.courseName ?? "Unknown Course"
    }
}

// MARK: - Save Student
extension AddStudentViewController {
    @IBAction func saveButtonTapped(_ sender: UIButton) {
        guard validateFields() else { return }
        
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let context = appDelegate.persistentContainer.viewContext
        
        let student = StudentEntity(context: context)
        student.id = UUID()
        student.name = nameTextField.text
        student.phone = phoneTextField.text
        student.email = emailTextField.text
        student.whatsapp = whatsappTextField.text
        student.address = addressTextField.text
        student.degreeName = degreeTextField.text
        student.friend1Name = friend1NameTextField.text
        student.friend1Phone = friend1PhoneTextField.text
        student.friend2Name = friend2NameTextField.text
        student.friend2Phone = friend2PhoneTextField.text
        student.placementAssistance = placementSwitch.isOn
        student.isExperienced = experienceSwitch.isOn
        student.date = datePicker.date
        
        if let selectedCourse = selectedCourse {
            student.course = selectedCourse
            student.courseName = selectedCourse.courseName
            student.duration = selectedCourse.duration
            student.fees = selectedCourse.fees
            student.tutorName = selectedCourse.tutorName
            student.coordinatorName = selectedCourse.coordinatorName
        }
        
        do {
            try context.save()
            showAlertAndReturnToList()
        } catch {
            showAlert(title: "Error", message: "Failed to save student. Try again.")
        }
    }
}

// MARK: - Validation
extension AddStudentViewController {
    private func validateFields() -> Bool {
        if isEmpty(nameTextField.text) {
            showAlert(title: "Missing Field", message: "Please enter the student's name.")
            return false
        }
        if isEmpty(phoneTextField.text) {
            showAlert(title: "Missing Field", message: "Please enter the phone number.")
            return false
        }
        if let phone = phoneTextField.text, phone.count < 10 {
            showAlert(title: "Invalid Input", message: "Phone number must be at least 10 digits.")
            return false
        }
        if isEmpty(emailTextField.text) {
            showAlert(title: "Missing Field", message: "Please enter an email address.")
            return false
        }
        if let email = emailTextField.text, !isValidEmail(email) {
            showAlert(title: "Invalid Input", message: "Please enter a valid email address.")
            return false
        }
        if isEmpty(whatsappTextField.text) {
            showAlert(title: "Missing Field", message: "Please enter the WhatsApp number.")
            return false
        }
        if isEmpty(addressTextField.text) {
            showAlert(title: "Missing Field", message: "Please enter the address.")
            return false
        }
        if isEmpty(degreeTextField.text) {
            showAlert(title: "Missing Field", message: "Please enter the degree name.")
            return false
        }
        if selectedCourse == nil {
            showAlert(title: "Missing Course", message: "Please select a course before saving.")
            return false
        }
        return true
    }

    private func isEmpty(_ text: String?) -> Bool {
        text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true
    }

    private func isValidEmail(_ email: String) -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        return NSPredicate(format: "SELF MATCHES %@", emailRegEx).evaluate(with: email)
    }
}

// MARK: - Date Picker Setup
extension AddStudentViewController: UITextFieldDelegate {
    private func setupDatePicker() {
        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .wheels
        datePicker.minimumDate = Date() // ✅ Prevent past dates
        datePicker.addTarget(self, action: #selector(dateChanged(_:)), for: .valueChanged)
        
        let icon = UIImageView(image: UIImage(systemName: "calendar"))
        icon.tintColor = .gray
        icon.isUserInteractionEnabled = true
        icon.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openDatePicker)))
        dateTextField.rightView = icon
        dateTextField.rightViewMode = .always
        dateTextField.delegate = self
    }
    
    private func setCurrentDate() {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        dateTextField.text = formatter.string(from: Date())
        datePicker.date = Date()
    }
    
    @objc private func openDatePicker() {
        let alert = UIAlertController(title: "Select Date", message: "\n\n\n\n\n\n\n\n\n\n", preferredStyle: .actionSheet)
        datePicker.frame = CGRect(x: 0, y: 20, width: alert.view.bounds.width - 20, height: 200)
        alert.view.addSubview(datePicker)
        
        alert.addAction(UIAlertAction(title: "Done", style: .default) { _ in
            self.updateDateField()
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
    
    @objc private func dateChanged(_ sender: UIDatePicker) {
        updateDateField()
    }
    
    private func updateDateField() {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        dateTextField.text = formatter.string(from: datePicker.date)
    }
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == dateTextField {
            openDatePicker()
            return false
        }
        return true
    }
    
    private func setupCourseTextField() {
        courseTextField.delegate = self
        courseTextField.isUserInteractionEnabled = false
        courseTextField.textColor = .systemBlue
    }
}

// MARK: - Helpers
extension AddStudentViewController {
    private func showAlert(title: String, message: String, completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            completion?()
        })
        present(alert, animated: true)
    }

    private func showAlertAndReturnToList() {
        let alert = UIAlertController(title: "✅ Success", message: "Student registered successfully.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        })
        present(alert, animated: true)
    }

    private func clearFields() {
        nameTextField.text = ""
        phoneTextField.text = ""
        emailTextField.text = ""
        whatsappTextField.text = ""
        addressTextField.text = ""
        degreeTextField.text = ""
        friend1NameTextField.text = ""
        friend1PhoneTextField.text = ""
        friend2NameTextField.text = ""
        friend2PhoneTextField.text = ""
        placementSwitch.isOn = false
        experienceSwitch.isOn = false
        selectedCourse = nil
        courseTextField.text = ""
        setCurrentDate()
    }
}
