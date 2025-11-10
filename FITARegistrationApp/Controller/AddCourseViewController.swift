//
//  AddCourseViewController.swift
//  FITARegistrationApp
//
//  Created by John Christopher on 03/11/25.
//

import UIKit
import CoreData



class AddCourseViewController: UIViewController{
    
    // MARK: - IBOutlets
    @IBOutlet weak var courseNameTextField: UITextField!
    @IBOutlet weak var categoryTextField: UITextField!
    @IBOutlet weak var coordinatorTextField: UITextField!
    @IBOutlet weak var tutorTextField: UITextField!
    @IBOutlet weak var feesTextField: UITextField!
    @IBOutlet weak var durationTextField: UITextField!
    
    // MARK: - Core Data
    let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    
    // MARK: - Category Picker
    private let categoryPicker = UIPickerView()
    private let categories = ["Trending", "Design", "Web Development", "Software Testing", "Database", "RPA"]
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Add Course"
        setupUI()
        configureCategoryPicker()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        let fields: [UITextField?] = [
            courseNameTextField,
            categoryTextField,
            coordinatorTextField,
            tutorTextField,
            feesTextField,
            durationTextField
        ]
        
        for f in fields {
            f?.layer.cornerRadius = 8
            f?.layer.borderWidth = 1
            f?.layer.borderColor = UIColor.systemGray5.cgColor
            f?.setLeftPaddingPoints(10)
        }
        categoryTextField.placeholder = "Select Category"
    }
    
    // MARK: - Category Picker Setup
    private func configureCategoryPicker() {
        categoryPicker.delegate = self
        categoryPicker.dataSource = self
        categoryTextField.inputView = categoryPicker
        
        // Toolbar for Done button
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let spacer = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let done = UIBarButtonItem(title: "Done", style: .done, target: self, action: #selector(categoryPickerDone))
        toolbar.setItems([spacer, done], animated: false)
        categoryTextField.inputAccessoryView = toolbar
    }
    
    @objc private func categoryPickerDone() {
        if categoryTextField.text?.isEmpty ?? true {
            categoryTextField.text = categories.first
        }
        categoryTextField.resignFirstResponder()
    }
    
    // MARK: - Save Button Action
    @IBAction func saveCourseTapped(_ sender: UIButton) {
        guard validateFields() else { return }
        checkDuplicateAndSave()
    }
    
    // MARK: - Validation
    private func validateFields() -> Bool {
        func trimmed(_ tf: UITextField) -> String {
            tf.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        }
        
        let courseName = trimmed(courseNameTextField)
        let category = trimmed(categoryTextField)
        let coordinator = trimmed(coordinatorTextField)
        let tutor = trimmed(tutorTextField)
        let fees = trimmed(feesTextField)
        let duration = trimmed(durationTextField)
        
        if courseName.isEmpty {
            showAlert(title: "Validation Error", message: "Please enter course name.")
            return false
        }
        if category.isEmpty {
            showAlert(title: "Validation Error", message: "Please select a category.")
            return false
        }
        if coordinator.isEmpty {
            showAlert(title: "Validation Error", message: "Please enter coordinator name.")
            return false
        }
        if tutor.isEmpty {
            showAlert(title: "Validation Error", message: "Please enter tutor name.")
            return false
        }
        if fees.isEmpty {
            showAlert(title: "Validation Error", message: "Please enter fees.")
            return false
        }
        if Double(fees) == nil {
            showAlert(title: "Validation Error", message: "Please enter a valid numeric value for fees.")
            return false
        }
        if duration.isEmpty {
            showAlert(title: "Validation Error", message: "Please enter duration.")
            return false
        }
        return true
    }
    
    // MARK: - Duplicate Check & Save
    private func checkDuplicateAndSave() {
        let name = courseNameTextField.text!.trimmingCharacters(in: .whitespacesAndNewlines)
        let request: NSFetchRequest<CourseEntity> = CourseEntity.fetchRequest()
        request.predicate = NSPredicate(format: "courseName ==[c] %@", name)
        request.fetchLimit = 1
        
        do {
            let found = try context.fetch(request)
            if found.isEmpty {
                saveCourse()
            } else {
                showAlert(title: "Duplicate Found", message: "A course with the same name already exists.")
            }
        } catch {
            showAlert(title: "Error", message: "Failed to verify duplicates. Try again.")
        }
    }
    
    // MARK: - Save Course
    private func saveCourse() {
        let newCourse = CourseEntity(context: context)
        newCourse.id = UUID()
        newCourse.courseName = courseNameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines)
        newCourse.category = categoryTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines)
        newCourse.coordinatorName = coordinatorTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines)
        newCourse.tutorName = tutorTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines)
        newCourse.fees = feesTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines)
        newCourse.duration = durationTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines)
        
        do {
            try context.save()
            showSuccessAndReturn()
        } catch {
            showAlert(title: "Save Error", message: "Could not save the course. Please try again.")
        }
    }
    
    // MARK: - Alerts
    private func showAlert(title: String, message: String) {
        let a = UIAlertController(title: title, message: message, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "OK", style: .default))
        present(a, animated: true)
    }
    
    private func showSuccessAndReturn() {
        let alert = UIAlertController(title: "Success", message: "Course added successfully!", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            //  Navigate back to SelectCourseViewController
            if let navController = self.navigationController {
                for controller in navController.viewControllers {
                    if controller is SelectCourseViewController {
                        navController.popToViewController(controller, animated: true)
                        return
                    }
                }
                navController.popViewController(animated: true)
            }
        })
        present(alert, animated: true)
    }
}

// MARK: - UIPickerViewDataSource & Delegate
extension AddCourseViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        categories.count
    }
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        categories[row]
    }
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        categoryTextField.text = categories[row]
    }
}

// MARK: - UITextField Padding Helper
extension UITextField {
    func setLeftPaddingPoints(_ amount: CGFloat) {
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: amount, height: frame.height))
        leftView = paddingView
        leftViewMode = .always
    }
}
