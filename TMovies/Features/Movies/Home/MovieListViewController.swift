//
//  MovieListViewController.swift
//  TMovies
//
//  Created by Mustafa yıldiz on 2026-04-20.
//

import UIKit

final class MovieListViewController: UIViewController {

    private let messageLabel = UILabel()
    private let retryButton = UIButton(type: .system)
    
    private let refreshControl = UIRefreshControl()

    private let tableView = UITableView()
    private let activityIndicator = UIActivityIndicatorView(style: .large)

    private let viewModel: MovieListViewModel
    private var movies: [Movie] = []

    var onMovieSelected: ((Movie) -> Void)?

    init(service: MovieServiceProtocol = MovieService(apiClient: APIClient())) {
        self.viewModel = MovieListViewModel(service: service)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        navigationItem.title = "Benedict Movies"

        setupNavigationBarButtons()
        setupTableView()
        setupLoadingIndicator()
        setupFeedbackUI()
        bindViewModel()
        viewModel.fetchMovies()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        navigationController?.setNavigationBarHidden(false, animated: false)
        navigationController?.navigationBar.prefersLargeTitles = false
        navigationItem.title = "Benedict Movies"
    }

    private func setupNavigationBarButtons() {
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: "Sort",
            style: .plain,
            target: self,
            action: #selector(didTapSort)
        )

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Filter",
            style: .plain,
            target: self,
            action: #selector(didTapFilter)
        )
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)

        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 106
        tableView.tableFooterView = UIView()
        tableView.register(MovieTableViewCell.self, forCellReuseIdentifier: MovieTableViewCell.reuseIdentifier)

        refreshControl.addTarget(self, action: #selector(didPullToRefresh), for: .valueChanged)
        refreshControl.tintColor = .systemGray
        tableView.refreshControl = refreshControl

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    @objc private func didPullToRefresh() {
        viewModel.refreshFromScratch()
    }

    private func setupLoadingIndicator() {
        activityIndicator.isHidden = true
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(activityIndicator)

        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func setupFeedbackUI() {
        messageLabel.accessibilityLabel = "Status message"
        retryButton.accessibilityLabel = "Retry loading movies"
        tableView.accessibilityLabel = "Movie list"

        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        retryButton.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(messageLabel)
        view.addSubview(retryButton)

        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        messageLabel.textColor = .secondaryLabel
        messageLabel.isHidden = true

        retryButton.setTitle("Retry", for: .normal)
        retryButton.isHidden = true
        retryButton.addTarget(self, action: #selector(didTapRetry), for: .touchUpInside)

        NSLayoutConstraint.activate([
            messageLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            messageLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            messageLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 24),
            messageLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -24),

            retryButton.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 12),
            retryButton.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    @objc private func didTapRetry() {
        viewModel.fetchMovies()
    }

    @objc private func didTapSort() {
        let alert = UIAlertController(title: "Sort Movies", message: nil, preferredStyle: .actionSheet)

        alert.addAction(UIAlertAction(title: "Title A–Z", style: .default) { [weak self] _ in
            self?.viewModel.updateSort(.titleAZ)
        })

        alert.addAction(UIAlertAction(title: "Rating ↓", style: .default) { [weak self] _ in
            self?.viewModel.updateSort(.ratingHighToLow)
        })

        alert.addAction(UIAlertAction(title: "Newest", style: .default) { [weak self] _ in
            self?.viewModel.updateSort(.newestFirst)
        })

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        if let popover = alert.popoverPresentationController {
            popover.barButtonItem = navigationItem.leftBarButtonItem
        }

        present(alert, animated: true)
    }

    @objc private func didTapFilter() {
        let alert = UIAlertController(title: "Filter Movies", message: nil, preferredStyle: .actionSheet)

        alert.addAction(UIAlertAction(title: "All Movies", style: .default) { [weak self] _ in
            self?.viewModel.clearAllFilters()
        })

        alert.addAction(UIAlertAction(title: "Rating 7+", style: .default) { [weak self] _ in
            self?.viewModel.updateMinimumRating(7.0)
        })

        alert.addAction(UIAlertAction(title: "Action Only", style: .default) { [weak self] _ in
            self?.viewModel.updateGenre(28)
        })

        alert.addAction(UIAlertAction(title: "Drama Only", style: .default) { [weak self] _ in
            self?.viewModel.updateGenre(18)
        })

        alert.addAction(UIAlertAction(title: "Clear Genre Filter", style: .default) { [weak self] _ in
            self?.viewModel.updateGenre(nil)
        })

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        if let popover = alert.popoverPresentationController {
            popover.barButtonItem = navigationItem.rightBarButtonItem
        }

        present(alert, animated: true)
    }

    private func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            DispatchQueue.main.async {
                self?.render(state: state)
            }
        }
    }

    private func render(state: MovieListViewModel.State) {
        if refreshControl.isRefreshing,
           !matchesLoadingState(state) {
            refreshControl.endRefreshing()
        }

        switch state {

        case .idle:
            break

        case .loading:
            if !refreshControl.isRefreshing {
                activityIndicator.startAnimating()
                activityIndicator.isHidden = false
                tableView.isHidden = true
            }
            messageLabel.isHidden = true
            retryButton.isHidden = true

        case .loaded(let movies):
            activityIndicator.stopAnimating()
            activityIndicator.isHidden = true
            self.movies = movies
            tableView.isHidden = false
            messageLabel.isHidden = true
            retryButton.isHidden = true
            tableView.reloadData()

        case .loadingMore(let movies):
            activityIndicator.stopAnimating()
            activityIndicator.isHidden = true
            self.movies = movies
            tableView.isHidden = false
            messageLabel.isHidden = true
            retryButton.isHidden = true
            tableView.reloadData()

        case .empty:
            activityIndicator.stopAnimating()
            activityIndicator.isHidden = true
            self.movies = []
            tableView.isHidden = true
            messageLabel.isHidden = false
            retryButton.isHidden = true
            messageLabel.text = "No movies found."

        case .error(let message):
            activityIndicator.stopAnimating()
            activityIndicator.isHidden = true
            self.movies = []
            tableView.isHidden = true
            messageLabel.isHidden = false
            retryButton.isHidden = false
            messageLabel.text = message
        }
    }
    
    private func matchesLoadingState(_ state: MovieListViewModel.State) -> Bool {
        switch state {
        case .loading, .loadingMore:
            return true
        default:
            return false
        }
    }
}

extension MovieListViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        movies.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: MovieTableViewCell.reuseIdentifier,
            for: indexPath
        ) as? MovieTableViewCell else {
            return UITableViewCell()
        }

        let movie = movies[indexPath.row]
        cell.configure(with: movie)

        viewModel.loadNextPageIfNeeded(currentIndex: indexPath.row)

        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let movie = movies[indexPath.row]
        onMovieSelected?(movie)
    }
}
