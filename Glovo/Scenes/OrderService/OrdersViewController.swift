//
//  OrdersViewController.swift
//  Glovo
//
//  --- BEFORE REFACTORING ---
//  Glovo iOS Live Coding Interview - Legacy starting point (~150+ lines)
//  Task: Refactor to MVVM, extract OrderService, add DI, make testable.
//

import UIKit

private class SubtitleTableViewCell: UITableViewCell {
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .subtitle, reuseIdentifier: reuseIdentifier)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

class OrdersViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var loadingIndicator: UIActivityIndicatorView!
    
    var refreshControl = UIRefreshControl()

    var orders: [Order] = []
    var viewModel: OrdersViewModel
    
    init() {
        viewModel = OrdersViewModel(service: OrderService())
        super.init(nibName: nil, bundle: nil)
        
    }
    
    required init?(coder: NSCoder) {
        viewModel = OrdersViewModel(service: OrderService())
        super.init(coder: coder)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        refreshControl.attributedTitle = NSAttributedString("Pull to Refresh")
        refreshControl.addTarget(self, action: #selector(self.refresh(_:)), for: .valueChanged)
        viewModel.delegate = self
        tableView.addSubview(refreshControl)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(SubtitleTableViewCell.self, forCellReuseIdentifier: "cell")
        fetchOrders()
        setupSearchBar()
    }
    
    @objc func refresh(_ sender: AnyObject) {
        fetchOrders()
        refreshControl.endRefreshing()
    }

    func fetchOrders() {
        loadingIndicator.startAnimating()
        viewModel.fetchOrders()
    }

    func filterOrders(by searchText: String) {
        viewModel.filterOrder(filterValue: searchText)
    }

    func showAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    func setupSearchBar() {
        let searchController = UISearchController(searchResultsController: nil)
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search orders..."
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        definesPresentationContext = true
    }
}

extension OrdersViewController: OrdersViewModelDelegate {
    func orderDataUpdated(data: [Order]) {
        print("Order Data fetched and Updated Successfully")
        self.orders = data
        Task {
            tableView.reloadData()
            refreshControl.endRefreshing()
        }
        
    }
    
    func orderDataError(error: String) {
        print("Order Data Fetching Failed")
        self.orders = []
        self.showAlert(message: error)
    }
    
    func updateState(state: OrderViewState) {
        switch state {
        case .loading:
            print("Add View that show state: Loading")
            loadingIndicator.isHidden = false
            loadingIndicator.startAnimating()
        case .failed:
            print("Add View that show state: Failed")
            loadingIndicator.isHidden = true
            loadingIndicator.stopAnimating()
        case .success:
            print("Add View that show state: Success")
            loadingIndicator.isHidden = true
            loadingIndicator.stopAnimating()
        }
        
    }
    
    
}

// MARK: - UITableViewDataSource

extension OrdersViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return orders.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        let order = orders[indexPath.row]
        cell.textLabel?.text = "Order #\(order.id) - \(order.customerName) - \(order.priority)"
        cell.detailTextLabel?.text = order.status
        return cell
    }
}

// MARK: - UITableViewDelegate

extension OrdersViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 56
    }
}

// MARK: - UISearchResultsUpdating

extension OrdersViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        let searchText = searchController.searchBar.text ?? ""
        filterOrders(by: searchText)
    }
}
