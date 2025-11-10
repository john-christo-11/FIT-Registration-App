//
//  SelectCourseViewController.swift
//  FITARegistrationApp
//
//  Created by John Christopher on 04/11/25.
//

import UIKit
import CoreData

// MARK: - Protocol
protocol CourseSelectionDelegate2: AnyObject {
    func didSelectCourse(_ course: CourseEntity)
}

// MARK: - ViewController
class SelectCourseViewController: UIViewController {

    // MARK: - Outlets
    @IBOutlet weak var filterImageView: UIImageView!
    
    @IBOutlet weak var courseCollectionView: UICollectionView!
    
    // MARK: - Properties
    private var allCourses: [CourseEntity] = []
    private var filteredCourses: [CourseEntity] = []
    private var selectedCategory: String = "All"
    weak var delegate: CourseSelectionDelegate2?

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupFilterImage()
        setupCollectionView()
        fetchCourses()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchCourses()
    }
}

// MARK: - UI Setup
extension SelectCourseViewController {
    private func setupUI() {
        title = "Select Course"
        navigationItem.backButtonTitle = "Back"
        view.backgroundColor = .systemBackground
        navigationController?.setNavigationBarHidden(false, animated: false)
    }

    private func setupFilterImage() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(filterTapped))
        filterImageView.isUserInteractionEnabled = true
        filterImageView.addGestureRecognizer(tapGesture)
        filterImageView.tintColor = .systemBlue
    }

    private func setupCollectionView() {
        courseCollectionView.delegate = self
        courseCollectionView.dataSource = self
        
        let layout = UICollectionViewFlowLayout()
        layout.sectionInset = UIEdgeInsets(top: 10, left: 16, bottom: 10, right: 16)
        layout.minimumLineSpacing = 12
        layout.itemSize = CGSize(width: view.frame.width - 32, height: 180)
        courseCollectionView.collectionViewLayout = layout
    }
}

// MARK: - Core Data Fetch
extension SelectCourseViewController {
    private func fetchCourses() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let context = appDelegate.persistentContainer.viewContext
        let request: NSFetchRequest<CourseEntity> = CourseEntity.fetchRequest()
        
        do {
            allCourses = try context.fetch(request)
            filteredCourses = allCourses
            courseCollectionView.reloadData()
        } catch {
            showAlert(title: "Error", message: "Failed to load courses.")
        }
    }
}

// MARK: - Filter Handling
extension SelectCourseViewController {
    @objc private func filterTapped() {
        guard !allCourses.isEmpty else {
            showAlert(title: "No Courses", message: "There are no courses to filter.")
            return
        }

        let alert = UIAlertController(
            title: "Filter by Category",
            message: "Choose a course category",
            preferredStyle: .actionSheet
        )
        
        let categories = Array(Set(allCourses.compactMap { $0.category })).sorted()
        let allOptions = ["All"] + categories
        
        for category in allOptions {
            alert.addAction(UIAlertAction(title: category, style: .default) { _ in
                self.applyFilter(category: category)
            })
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
    
    private func applyFilter(category: String) {
        selectedCategory = category
        filteredCourses = (category == "All")
            ? allCourses
            : allCourses.filter { $0.category == category }
        courseCollectionView.reloadData()
    }
}



// MARK: - CollectionView DataSource + Delegate
extension SelectCourseViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if filteredCourses.isEmpty {
            let label = UILabel()
            label.text = "No courses available"
            label.textAlignment = .center
            label.textColor = .gray
            collectionView.backgroundView = label
        } else {
            collectionView.backgroundView = nil
        }
        return filteredCourses.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "CourseCell",
            for: indexPath
        ) as? CourseCollectionViewCell else {
            return UICollectionViewCell()
        }
        
        let course = filteredCourses[indexPath.row]
        cell.configure(with: course)
        
        // Subscribe button — delegate callback only (no alert/pop)
        cell.subscribeAction = { [weak self] in
            guard let self = self else { return }
            self.delegate?.didSelectCourse(course)
            self.navigationController?.popViewController(animated: true)
        }

        // Delete button
        cell.deleteAction = { [weak self] in
            guard let self = self else { return }
            self.confirmDelete(course: course, indexPath: indexPath)
        }

        return cell
    }
}

// MARK: - Delete Handling
extension SelectCourseViewController {
    private func confirmDelete(course: CourseEntity, indexPath: IndexPath) {
        let alert = UIAlertController(
            title: "Delete Course",
            message: "Are you sure you want to delete this course?",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { _ in
            self.deleteCourse(course, at: indexPath)
        })
        
        present(alert, animated: true)
    }

    private func deleteCourse(_ course: CourseEntity, at indexPath: IndexPath) {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let context = appDelegate.persistentContainer.viewContext

        context.delete(course)

        do {
            try context.save()
            self.filteredCourses.remove(at: indexPath.row)
            self.allCourses.removeAll { $0.objectID == course.objectID }
            self.courseCollectionView.deleteItems(at: [indexPath])
            showAlert(title: "Deleted", message: "Course deleted successfully.")
        } catch {
            showAlert(title: "Error", message: "Failed to delete course.")
        }
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
