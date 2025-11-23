//
//  ChatViewController.swift
//  MiraAI
//
//  Created by Gautam on 01/10/25.
//

import UIKit
import Vision
import VisionKit
import UniformTypeIdentifiers
import Speech
import AVFoundation
import SwiftUI

class ChatViewController: UIViewController {

    //MARK: - VARIABLES
    private var tableView = UITableView()
    private var messages: [Message] = []
    
    // Speech-to-text
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    
    // Input
    private var inputViewCustom = ChatInputAccessoryView()
    override var inputAccessoryView: UIView? { return inputViewCustom }
    override var canBecomeFirstResponder: Bool { true }

    // Keyboard height tracking
    private var keyboardHeight: CGFloat = 0
    private var randomSessionID: String = ""
    private let sideMenuWidth: CGFloat = 250
    private var dimView: UIView!
    private var menuView: UIView!
    private var isSideMenuOpened: Bool = false
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupHandlers()
        setupPermissions()
        setupKeyboardObservers()
        setupNavigationBar()
        let randomSessionID = String(format: "%03d", Int.random(in: 0...999))
        self.randomSessionID = randomSessionID
        self.setupSideMenu()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateTableViewInsets()
    }

    private func updateTableViewInsets() {
        // Input accessory height + keyboard height
//        let accessoryHeight = inputViewCustom.intrinsicContentSize.height
        let bottomInset = keyboardHeight
        tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: bottomInset, right: 0)
        tableView.scrollIndicatorInsets = tableView.contentInset
    }
    
    private func setupNavigationBar() {
        navigationItem.leftBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "line.3.horizontal"), style: .plain, target: self, action: #selector(openCloseSideMenu))
        navigationItem.leftBarButtonItem?.tintColor = .white
    }
    
    private func setupSideMenu() {
        // Dimmed background
        dimView = UIView(frame: view.bounds)
        dimView.backgroundColor = UIColor.lightGray
        dimView.isHidden = true
        view.addSubview(dimView)

//        let tap = UITapGestureRecognizer(target: self, action: #selector(closeSideMenu))
        let tap = UITapGestureRecognizer(target: self, action: #selector(openCloseSideMenu))
        dimView.addGestureRecognizer(tap)

        // Menu container
        menuView = UIView(frame: CGRect(x: -sideMenuWidth, y: 0, width: sideMenuWidth, height: view.frame.height))
        menuView.backgroundColor = .lightGray
        view.addSubview(menuView)

        // Menu buttons
        let profileBtn = makeMenuButton(title: "Profile", action: #selector(openProfile))
        let settingsBtn = makeMenuButton(title: "Settings", action: #selector(openSettings))
        let logoutBtn = makeMenuButton(title: "Logout", action: #selector(logoutButtonTapped))
        let feedbackBtn = makeMenuButton(title: "Feedback", action: #selector(openCandidateFeedbackList))

        let stack = UIStackView(arrangedSubviews: [profileBtn, settingsBtn, logoutBtn])
        stack.axis = .vertical
        stack.spacing = 10
        stack.alignment = .fill     // use fill, not leading
        stack.translatesAutoresizingMaskIntoConstraints = false

        menuView.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: menuView.safeAreaLayoutGuide.topAnchor, constant: 40),
            stack.leadingAnchor.constraint(equalTo: menuView.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: menuView.trailingAnchor, constant: -20)
        ])
    }

    
    @objc private func openCloseSideMenu() {
        if isSideMenuOpened {
            UIView.animate(withDuration: 0.3) {
                self.menuView.frame.origin.x = -self.sideMenuWidth
                self.dimView.backgroundColor = UIColor.black.withAlphaComponent(0.0)
            } completion: { _ in
                self.dimView.isHidden = true
            }
        } else {
            dimView.isHidden = false
            UIView.animate(withDuration: 0.3) {
                self.menuView.frame.origin.x = 0
                self.dimView.backgroundColor = UIColor.black.withAlphaComponent(0.4)
            }
        }
        self.isSideMenuOpened.toggle()
    }

    @objc private func closeSideMenu() {
        dimView.isHidden = false
        UIView.animate(withDuration: 0.3) {
            self.menuView.frame.origin.x = 0
            self.dimView.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        }
    }
    
    private func makeMenuButton(title: String, action: Selector) -> UIButton {
        let btn = UIButton(type: .custom)        // IMPORTANT: .custom removes system padding
        btn.setTitle(title, for: .normal)
        btn.setTitleColor(.label, for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        btn.contentHorizontalAlignment = .left

        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.heightAnchor.constraint(equalToConstant: 44).isActive = true  // FIXED HEIGHT (equal spacing)

        btn.addTarget(self, action: action, for: .touchUpInside)
        return btn
    }


    // MARK: - LOGOUT ACTION
    @objc func openProfile() {
        print("Profile tapped")
        // Navigate to profile screen
    }

    @objc func openSettings() {
        print("Settings tapped")
        // Navigate to settings screen
    }
    
    private func handleLogout() {
        // Clear authentication token or session
        AuthTokenStorage.clear()
        print("User logged out")
        
        // Create Login screen
        let loginVC = AppStoryboard.main.viewController(LoginViewController.self)
        let navController = UINavigationController(rootViewController: loginVC)
        
        // Replace root view controller with animation
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.rootViewController = navController
            UIView.transition(with: window, duration: 0.3, options: .transitionFlipFromLeft, animations: nil)
        }
    }
    
    @objc private func logoutButtonTapped() {
        let alert = UIAlertController(
            title: "Logout",
            message: "Are you sure you want to logout?",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
        alert.addAction(UIAlertAction(title: "OK", style: .destructive, handler: { _ in
            self.handleLogout()
        }))
        present(alert, animated: true)
    }
    
    @objc func openCandidateFeedbackList() {
        self.openCloseSideMenu()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: {
            let swiftUIView = CandidateFeedbackListView()
            let hostingVC = UIHostingController(rootView: swiftUIView)
            self.navigationController?.pushViewController(hostingVC, animated: true)})
    }
}

// MARK: - Setup
extension ChatViewController {
    private func setupUI() {
            view.backgroundColor = .black
            title = "AI Chat"

            tableView.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(tableView)

            tableView.dataSource = self
            tableView.delegate = self
            tableView.backgroundColor = .clear
            tableView.separatorStyle = .none
            tableView.keyboardDismissMode = .interactive
            tableView.estimatedRowHeight = 100
            tableView.rowHeight = UITableView.automaticDimension
            tableView.register(MessageCell.self, forCellReuseIdentifier: MessageCell.reuseIdentifier)

            NSLayoutConstraint.activate([
                tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
                tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor) // ✅ no need to pin to input bar
            ])

            // Example welcome message
            messages.append(Message(
                id: UUID(),
                role: .assistant,
                text: """
                👋 Hello, this is Mira, your AI Assistant from 360 Degree Cloud.
                I’m here to help you schedule an interview.
                To proceed, please provide the following details in the format below:

                - Job Profile: e.g. AI Engineer
                - Job Description: e.g. We need an engineer having experience in AWS
                - Experience Required: Fresher / 5 years
                - Number of Questions to Ask: 5
                - List of Contacts: 987654321, 1324567980
                """,
                date: Date()
            ))

            tableView.reloadData()
            scrollToBottom(animated: false)
        }

    private func setupHandlers() {
        inputViewCustom.sendButton.addTarget(self, action: #selector(sendTapped), for: .touchUpInside)
        inputViewCustom.attachButton.addTarget(self, action: #selector(attachTapped), for: .touchUpInside)
        inputViewCustom.micButton.addTarget(self, action: #selector(micTapped), for: .touchUpInside)
        inputViewCustom.textView.delegate = self

        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        tableView.addGestureRecognizer(tap)
    }

    private func setupPermissions() {
        SFSpeechRecognizer.requestAuthorization { status in
            print("Speech auth: \(status.rawValue)")
        }
        AVAudioSession.sharedInstance().requestRecordPermission { granted in
            print("Mic granted: \(granted)")
        }
    }
    
    private func setupKeyboardObservers() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillChangeFrame(_:)), name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    @objc private func keyboardWillChangeFrame(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let endFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
              let duration = userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double,
              let curve = userInfo[UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt else { return }

        let keyboardFrameInView = view.convert(endFrame, from: nil)
        let overlapHeight = max(view.bounds.height - keyboardFrameInView.origin.y, 0)
        keyboardHeight = overlapHeight
        
        UIView.animate(withDuration: duration, delay: 0, options: UIView.AnimationOptions(rawValue: curve << 16)) {
            self.updateTableViewInsets()
            self.scrollToBottom(animated: false)
        }
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        keyboardHeight = 0
        UIView.animate(withDuration: 0.25) {
            self.updateTableViewInsets()
        }
    }
}

// MARK: - Actions
extension ChatViewController {
    @objc private func sendTapped() {
        let text = inputViewCustom.textView.text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty else { return }
            
            // 1️⃣ Add user message immediately
            let userMsg = Message(id: UUID(), role: .user, text: text, date: Date(), isSending: false)
            messages.append(userMsg)
            inputViewCustom.textView.text = ""
            inputViewCustom.adjustTextViewHeight()
            tableView.insertRows(at: [IndexPath(row: messages.count - 1, section: 0)], with: .automatic)
            scrollToBottom(animated: true)
            
            // 2️⃣ Add temporary assistant placeholder
            let assistantPlaceholder = Message(id: UUID(), role: .assistant, text: "⏳ Thinking...", date: Date(), isSending: true)
            messages.append(assistantPlaceholder)
            let aiIndexPath = IndexPath(row: messages.count - 1, section: 0)
            tableView.insertRows(at: [aiIndexPath], with: .automatic)
            scrollToBottom(animated: true)
            
            // 3️⃣ Hit the API asynchronously
            Task {
                do {
                    let endpoint = AuthEndpoint.initiateCall(sessionId: randomSessionID, message: text)
                    let response: InitiateCallResponse = try await APIClient.shared.request(endpoint, responseType: InitiateCallResponse.self)
                    
                    // 4️⃣ Update UI
                    await MainActor.run {
                        if let aiIndex = self.messages.lastIndex(where: { $0.role == .assistant && $0.isSending }) {
                            self.messages[aiIndex].text = response.reply ?? ""
                            self.messages[aiIndex].isSending = false
                            let indexPath = IndexPath(row: aiIndex, section: 0)
                            UIView.performWithoutAnimation {
                                self.tableView.reloadRows(at: [indexPath], with: .none)
                            }
                            self.scrollToBottomIfNeeded()
                        }
                    }
                } catch {
                    await MainActor.run {
                        if let aiIndex = self.messages.lastIndex(where: { $0.role == .assistant && $0.isSending }) {
                            self.messages[aiIndex].text = "❌ Error: \(error)"
                            self.messages[aiIndex].isSending = false
                            let indexPath = IndexPath(row: aiIndex, section: 0)
                            UIView.performWithoutAnimation {
                                self.tableView.reloadRows(at: [indexPath], with: .none)
                            }
                            self.scrollToBottomIfNeeded()
                        }
                    }
                    print("❌ API Error:", error)
                }
            }
        }



    private func scrollToBottomIfNeeded() {
        let offsetThreshold: CGFloat = 100
        let bottomOffset = tableView.contentSize.height - tableView.frame.size.height - tableView.contentOffset.y
        if bottomOffset < offsetThreshold {
            scrollToBottom(animated: true)
        }
    }

    func scrollToBottom(animated: Bool) {
        guard messages.count > 0 else { return }
        let lastIndex = IndexPath(row: messages.count - 1, section: 0)
        DispatchQueue.main.async {
            self.tableView.scrollToRow(at: lastIndex, at: .bottom, animated: animated)
        }
    }

    @objc private func attachTapped() {
        let sheet = UIAlertController(title: "Attach", message: nil, preferredStyle: .actionSheet)
        sheet.addAction(UIAlertAction(title: "Camera", style: .default) { _ in self.presentImagePicker(source: .camera) })
        sheet.addAction(UIAlertAction(title: "Photo Library", style: .default) { _ in self.presentImagePicker(source: .photoLibrary) })
        sheet.addAction(UIAlertAction(title: "Files", style: .default) { _ in self.presentDocumentPicker() })
        sheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(sheet, animated: true)
    }

    @objc private func micTapped() {
        if audioEngine.isRunning {
            stopRecording()
            inputViewCustom.micButton.setTitle("🎤", for: .normal)
        } else {
            startRecording()
            inputViewCustom.micButton.setTitle("⏹", for: .normal)
        }
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
}

// MARK: - Speech Recognition
extension ChatViewController {
    private func startRecording() {
        recognitionTask?.cancel()
        recognitionTask = nil

        let audioSession = AVAudioSession.sharedInstance()
        try? audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
        try? audioSession.setActive(true, options: .notifyOthersOnDeactivation)

        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest = recognitionRequest else { return }
        recognitionRequest.shouldReportPartialResults = true

        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            recognitionRequest.append(buffer)
        }

        audioEngine.prepare()
        try? audioEngine.start()

        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self = self else { return }
            if let result = result {
                DispatchQueue.main.async {
                    self.inputViewCustom.textView.text = result.bestTranscription.formattedString
                }
                if result.isFinal { self.stopRecording() }
            }
            if error != nil { self.stopRecording() }
        }
    }

    private func stopRecording() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        recognitionTask = nil
    }
}

// MARK: - Attachments
extension ChatViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate, UIDocumentPickerDelegate {
    private func presentImagePicker(source: UIImagePickerController.SourceType) {
        guard UIImagePickerController.isSourceTypeAvailable(source) else { return }
        let picker = UIImagePickerController()
        picker.sourceType = source
        picker.delegate = self
        present(picker, animated: true)
    }

    private func presentDocumentPicker() {
        let types = [UTType.image, UTType.pdf]
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: true)
        picker.delegate = self
        present(picker, animated: true)
    }

    private func processPickedImage(_ image: UIImage) {
        let msg = Message(id: UUID(), role: .user, text: "[📷 Image Attached]", date: Date())
        messages.append(msg)
        tableView.insertRows(at: [IndexPath(row: messages.count - 1, section: 0)], with: .automatic)
        scrollToBottom(animated: true)

        guard let cgImage = image.cgImage else { return }
        let request = VNRecognizeTextRequest { [weak self] req, _ in
            guard let self = self else { return }
            if let observations = req.results as? [VNRecognizedTextObservation] {
                let recognized = observations.compactMap { $0.topCandidates(1).first?.string }.joined(separator: " ")
                DispatchQueue.main.async {
                    let text = recognized.isEmpty ? "❌ No readable text found in image." : "📝 Text found in image:\n\(recognized)"
                    let ocrMsg = Message(id: UUID(), role: .assistant, text: text, date: Date())
                    self.messages.append(ocrMsg)
                    self.tableView.insertRows(at: [IndexPath(row: self.messages.count - 1, section: 0)], with: .automatic)
                    self.scrollToBottom(animated: true)
                }
            }
        }
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        DispatchQueue.global(qos: .userInitiated).async {
            try? VNImageRequestHandler(cgImage: cgImage, options: [:]).perform([request])
        }
    }

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true)
        if let image = info[.originalImage] as? UIImage { processPickedImage(image) }
    }

    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let url = urls.first, url.startAccessingSecurityScopedResource() else { return }
        defer { url.stopAccessingSecurityScopedResource() }
        if let image = UIImage(contentsOfFile: url.path) { processPickedImage(image) }
    }
}

// MARK: - UITableView Delegate Methods
extension ChatViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { messages.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: MessageCell.reuseIdentifier, for: indexPath) as? MessageCell else {
            return UITableViewCell()
        }
        cell.configure(with: messages[indexPath.row])
        return cell
    }
}

// MARK: - UITextViewDelegate
extension ChatViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        inputViewCustom.adjustTextViewHeight()
        updateTableViewInsets()
        scrollToBottom(animated: true)
    }
}



