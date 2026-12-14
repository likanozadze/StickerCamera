//
//  MessagesViewController.swift
//  StickerMessages
//
//  Created by Lika Nozadze on 14/12/2026.
//

import Messages
import UIKit

/// Shows your stickers inside Messages. Tap one to send it, or drag it onto a message.
class MessagesViewController: MSMessagesAppViewController, MSStickerBrowserViewDataSource {
    private let browser = MSStickerBrowserView(frame: .zero, stickerSize: .regular)
    private let emptyLabel = UILabel()
    private var stickers: [MSSticker] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        browser.dataSource = self
        emptyLabel.text = "No stickers yet.\nTake a photo of a dog in StickerCamera to make one."
        emptyLabel.textColor = .secondaryLabel
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0

        for item in [browser, emptyLabel] {
            item.frame = view.bounds
            item.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            view.addSubview(item)
        }
    }

    /// Outside Messages, such as in the emoji keyboard, there is no conversation, so load the stickers here too.
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadStickers()
    }

    /// Messages calls this each time you open the stickers, so new ones appear.
    override func willBecomeActive(with conversation: MSConversation) {
        super.willBecomeActive(with: conversation)
        loadStickers()
    }

    private func loadStickers() {
        stickers = MessagesFolder.files().compactMap {
            try? MSSticker(contentsOfFileURL: $0, localizedDescription: "Dog sticker")
        }
        emptyLabel.isHidden = !stickers.isEmpty
        browser.reloadData()
    }

    func numberOfStickers(in stickerBrowserView: MSStickerBrowserView) -> Int {
        stickers.count
    }

    func stickerBrowserView(_ stickerBrowserView: MSStickerBrowserView, stickerAt index: Int) -> MSSticker {
        stickers[index]
    }
}
