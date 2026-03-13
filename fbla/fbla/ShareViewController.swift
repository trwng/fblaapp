//
//  ShareViewController.swift
//  fbla
//
//  Created by Tara Wang on 3/13/26.
//

import UIKit
import UniformTypeIdentifiers
import PhotosUI

final class ShareViewController: UIViewController {

    // MARK: State
    private var sharedURL: URL?
    private var selectedThumbnail: UIImage?
    private var selectedCategory: String?

    // MARK: Categories
    private let categories = [
        "Chapter Update",
        "Accomplishment",
        "Conference",
        "Competition",
        "Community Service",
        "Leadership",
        "Opportunity",
        "Question",
        "Resource"
    ]

    // MARK: UI
    private let urlLabel = UILabel()
    private let captionField = UITextField()
    private let statusLabel = UILabel()

    private let thumbnailImageView = UIImageView()
    private let chooseThumbButton = UIButton(type: .system)

    private let categoryButton = UIButton(type: .system)

    private let cancelButton = UIButton(type: .system)
    private let publishButton = UIButton(type: .system)

    // MARK: Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        setupUI()
        handleShare()
    }

    // MARK: UI Setup
    private func setupUI() {

        let titleLabel = UILabel()
        titleLabel.text = "Share to FBLA"
        titleLabel.font = .boldSystemFont(ofSize: 20)

        let helperLabel = UILabel()
        helperLabel.text = "Choose a thumbnail, category, and caption."
        helperLabel.font = .systemFont(ofSize: 12)
        helperLabel.textColor = .secondaryLabel
        helperLabel.numberOfLines = 0

        cancelButton.setTitle("Cancel", for: .normal)
        cancelButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)

        publishButton.setTitle("Publish", for: .normal)
        publishButton.titleLabel?.font = .boldSystemFont(ofSize: 17)
        publishButton.addTarget(self, action: #selector(publishTapped), for: .touchUpInside)

        let buttonRow = UIStackView(arrangedSubviews: [cancelButton, UIView(), publishButton])
        buttonRow.axis = .horizontal
        buttonRow.alignment = .center

        thumbnailImageView.contentMode = .scaleAspectFill
        thumbnailImageView.clipsToBounds = true
        thumbnailImageView.layer.cornerRadius = 14
        thumbnailImageView.heightAnchor.constraint(equalToConstant: 160).isActive = true

        applyFallbackThumbnail(domainText: "Loading…", systemIcon: "link")

        chooseThumbButton.setTitle("Choose Thumbnail", for: .normal)
        chooseThumbButton.addTarget(self, action: #selector(chooseThumbnailTapped), for: .touchUpInside)

        urlLabel.numberOfLines = 2
        urlLabel.font = .systemFont(ofSize: 12)
        urlLabel.textColor = .secondaryLabel
        urlLabel.text = "Loading link…"

        captionField.placeholder = "Add a caption (optional)"
        captionField.borderStyle = .roundedRect

        // Category dropdown

        categoryButton.setTitle("Select Category", for: .normal)
        categoryButton.contentHorizontalAlignment = .left
        categoryButton.layer.borderWidth = 1
        categoryButton.layer.cornerRadius = 8
        categoryButton.layer.borderColor = UIColor.systemGray4.cgColor
        categoryButton.contentEdgeInsets = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)

        let actions = categories.map { category in
            UIAction(title: category) { [weak self] _ in
                self?.selectedCategory = category
                self?.categoryButton.setTitle(category, for: .normal)
            }
        }

        categoryButton.menu = UIMenu(title: "Choose Category", children: actions)
        categoryButton.showsMenuAsPrimaryAction = true

        statusLabel.font = .systemFont(ofSize: 12)
        statusLabel.textColor = .secondaryLabel

        let stack = UIStackView(arrangedSubviews: [
            buttonRow,
            titleLabel,
            helperLabel,
            thumbnailImageView,
            chooseThumbButton,
            urlLabel,
            categoryButton,
            captionField,
            statusLabel
        ])

        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16)
        ])
    }

    // MARK: Share Handling
    private func handleShare() {

        guard let items = extensionContext?.inputItems as? [NSExtensionItem] else {
            statusLabel.text = "Could not read shared content."
            return
        }

        for item in items {
            for provider in item.attachments ?? [] {

                if provider.hasItemConformingToTypeIdentifier(UTType.url.identifier) {

                    provider.loadItem(forTypeIdentifier: UTType.url.identifier, options: nil) { [weak self] data, _ in

                        guard let self else { return }

                        if let url = data as? URL {
                            self.setSharedURL(url)
                        }
                    }

                    return
                }
            }
        }
    }

    private func setSharedURL(_ url: URL) {

        sharedURL = url

        DispatchQueue.main.async {
            self.urlLabel.text = url.absoluteString

            if self.selectedThumbnail == nil {
                let domain = url.host ?? "link"
                self.applyFallbackThumbnail(domainText: domain, systemIcon: "link")
            }
        }
    }

    // MARK: Thumbnail
    @objc private func chooseThumbnailTapped() {

        var config = PHPickerConfiguration(photoLibrary: .shared())
        config.filter = .images
        config.selectionLimit = 1

        let picker = PHPickerViewController(configuration: config)
        picker.delegate = self
        present(picker, animated: true)
    }

    // MARK: Fallback Thumbnail
    private func applyFallbackThumbnail(domainText: String, systemIcon: String) {

        let size = CGSize(width: 1200, height: 700)

        let renderer = UIGraphicsImageRenderer(size: size)

        let image = renderer.image { ctx in

            UIColor.secondarySystemBackground.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
        }

        thumbnailImageView.image = image
    }

    // MARK: Publish
    @objc private func publishTapped() {

        guard let url = sharedURL else {
            statusLabel.text = "No link to publish."
            return
        }

        let trimmed = captionField.text?.trimmingCharacters(in: .whitespacesAndNewlines)
        let caption = (trimmed?.isEmpty == false) ? trimmed : nil

        let thumbnailFilename = selectedThumbnail.flatMap {
            SharedPostStore.saveThumbnailImage($0)
        }

        let post = SharedPost(
            url: url.absoluteString,
            caption: caption,
            thumbnailFilename: thumbnailFilename,
            category: selectedCategory
        )

        SharedPostStore.prepend(post)

        complete()
    }

    @objc private func cancelTapped() {
        extensionContext?.cancelRequest(withError: NSError(domain: "user_cancelled", code: 0))
    }

    private func complete() {

        DispatchQueue.main.async {
            self.extensionContext?.completeRequest(returningItems: nil)
        }
    }
}

// MARK: Picker
extension ShareViewController: PHPickerViewControllerDelegate {

    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {

        picker.dismiss(animated: true)

        guard
            let provider = results.first?.itemProvider,
            provider.canLoadObject(ofClass: UIImage.self)
        else { return }

        provider.loadObject(ofClass: UIImage.self) { [weak self] object, _ in

            guard let self, let image = object as? UIImage else { return }

            self.selectedThumbnail = image

            DispatchQueue.main.async {
                self.thumbnailImageView.image = image
            }
        }
    }
}
