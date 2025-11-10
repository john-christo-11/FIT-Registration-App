//
//  StudentsListViewController.swift
//  FITARegistrationApp
//
//  Created by John Christopher on 04/11/25.
//

import UIKit
import CoreData

class StudentsListViewController: UIViewController {

    // MARK: - Outlets
    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var studentsCollectionView: UICollectionView!
    @IBOutlet weak var filterImageView: UIImageView!
   

    // MARK: - Properties
    private var allStudents: [StudentEntity] = []
    private var filteredStudents: [StudentEntity] = []
    private var selectedFilter: String = "All"

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupCollectionView()
        setupSearchBar()
        setupFilterGesture()
        fetchStudents()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchStudents() // Reload after adding student
    }
}

// MARK: - UI Setup
extension StudentsListViewController {
    private func setupUI() {
        
        navigationController?.setNavigationBarHidden(false, animated: false)
        view.backgroundColor = .systemBackground

    
        // Filter image setup
        filterImageView.isUserInteractionEnabled = true
        
    }

    private func setupFilterGesture() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(filterIconTapped))
        filterImageView.addGestureRecognizer(tapGesture)
    }

    private func setupCollectionView() {
        studentsCollectionView.delegate = self
        studentsCollectionView.dataSource = self

        let layout = UICollectionViewFlowLayout()
        layout.sectionInset = UIEdgeInsets(top: 10, left: 16, bottom: 10, right: 16)
        layout.minimumLineSpacing = 12
        layout.itemSize = CGSize(width: view.frame.width - 32, height: 100)
        studentsCollectionView.collectionViewLayout = layout
    }

    // MARK: - Enhanced Search Bar
    private func setupSearchBar() {
        searchBar.delegate = self
        searchBar.placeholder = "Search by name or phone number"

      
        searchBar.searchTextField.backgroundColor = UIColor.systemGray6
        searchBar.searchTextField.layer.cornerRadius = 12
        searchBar.searchTextField.layer.masksToBounds = true

        // Add subtle shadow
        searchBar.layer.shadowColor = UIColor.black.cgColor
        searchBar.layer.shadowOpacity = 0.15
        searchBar.layer.shadowOffset = CGSize(width: 0, height: 2)
        searchBar.layer.shadowRadius = 4

        // Adjust text appearance
        searchBar.searchTextField.textColor = .label
        searchBar.searchTextField.tintColor = .systemBlue
        searchBar.searchTextField.font = UIFont.systemFont(ofSize: 15)
        searchBar.tintColor = .systemBlue

        // Add padding between search bar and collection
        searchBar.layer.borderWidth = 0.3
        searchBar.layer.borderColor = UIColor.systemGray4.cgColor
    }
}

// MARK: - Core Data Fetch
extension StudentsListViewController {
    private func fetchStudents() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let context = appDelegate.persistentContainer.viewContext

        let request: NSFetchRequest<StudentEntity> = StudentEntity.fetchRequest()
        do {
            allStudents = try context.fetch(request)
            filteredStudents = allStudents
            studentsCollectionView.reloadData()
        } catch {
            showAlert(title: "Error", message: "Failed to load students.")
        }
    }
}

// MARK: - Filter Handling
extension StudentsListViewController {
    @objc private func filterIconTapped() {
        guard !allStudents.isEmpty else {
            showAlert(title: "No Data", message: "No students available to filter.")
            return
        }

        let alert = UIAlertController(title: "Filter Students",
                                      message: "Choose a filter option",
                                      preferredStyle: .actionSheet)

        let options = ["All", "Fresher", "Experienced", "Placement Assistance"] +
            Array(Set(allStudents.compactMap { $0.courseName })).sorted()

        for option in options {
            alert.addAction(UIAlertAction(title: option, style: .default) { _ in
                self.applyFilter(option)
            })
        }

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    private func applyFilter(_ option: String) {
        selectedFilter = option
        switch option {
        case "All":
            filteredStudents = allStudents
        case "Fresher":
            filteredStudents = allStudents.filter { !$0.isExperienced }
        case "Experienced":
            filteredStudents = allStudents.filter { $0.isExperienced }
        case "Placement Assistance":
            filteredStudents = allStudents.filter { $0.placementAssistance }
        default:
            filteredStudents = allStudents.filter { $0.courseName == option }
        }
        studentsCollectionView.reloadData()
    }
}


// MARK: - Search Bar Delegate
extension StudentsListViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        guard !searchText.isEmpty else {
            filteredStudents = allStudents
            studentsCollectionView.reloadData()
            return
        }
        let lower = searchText.lowercased()
        filteredStudents = allStudents.filter {
            ($0.name?.lowercased().contains(lower) ?? false) ||
            ($0.phone?.contains(lower) ?? false)
        }
        studentsCollectionView.reloadData()
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}

// MARK: - CollectionView DataSource + Delegate
extension StudentsListViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if filteredStudents.isEmpty {
            let label = UILabel()
            label.text = "No students found"
            label.textAlignment = .center
            label.textColor = .gray
            collectionView.backgroundView = label
        } else {
            collectionView.backgroundView = nil
        }
        return filteredStudents.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "StudentCell", for: indexPath) as? StudentCollectionViewCell else {
            return UICollectionViewCell()
        }

        let student = filteredStudents[indexPath.row]
        cell.configure(with: student)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let selectedStudent = filteredStudents[indexPath.row]
        let storyboard = UIStoryboard(name: "Main", bundle: nil)

        guard let detailVC = storyboard.instantiateViewController(withIdentifier: "StudentDetailViewController") as? StudentDetailViewController else {
            print("⚠️ StudentDetailViewController not found in storyboard")
            return
        }

        detailVC.student = selectedStudent
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

// MARK: - Helpers
extension StudentsListViewController {
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
