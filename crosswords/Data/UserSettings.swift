//
//  UserSettings.swift
//  crosswords
//
//  Created by Rohan Narayan on 1/10/26.
//  Copyright © 2026 Rohan Narayan. All rights reserved.
//

import FirebaseAuth
import SwiftUI

class UserSettings: ObservableObject {
    @Published var showSolved: Bool {
        didSet {
            UserDefaults.standard.set(showSolved, forKey: "showSolved")
        }
    }

    @Published var daysToWaitBeforeDeleting: String {
        didSet {
            UserDefaults.standard.set(daysToWaitBeforeDeleting, forKey: "daysToWaitBeforeDeleting")
        }
    }

    func getDaysAgoToDelete() -> Int {
        if daysToWaitBeforeDeleting == "Never" {
            return -1
        } else {
            return Int(daysToWaitBeforeDeleting)!
        }
    }

    @Published var subscriptions: [String] {
        didSet {
            UserDefaults.standard.set(subscriptions, forKey: "subscriptions")
        }
    }

    @Published var skipCompletedCells: Bool {
        didSet {
            UserDefaults.standard.set(skipCompletedCells, forKey: "skipCompletedCells")
        }
    }

    @Published var defaultErrorTracking: Bool {
        didSet {
            UserDefaults.standard.set(defaultErrorTracking, forKey: "defaultErrorTracking")
        }
    }

    @Published var showTimer: Bool {
        didSet {
            UserDefaults.standard.set(showTimer, forKey: "showTimer")
        }
    }

    @Published var spaceTogglesDirection: Bool {
        didSet {
            UserDefaults.standard.set(spaceTogglesDirection, forKey: "spaceTogglesDirection")
        }
    }

    @Published var enableHapticFeedback: Bool {
        didSet {
            UserDefaults.standard.set(enableHapticFeedback, forKey: "enableHapticFeedback")
        }
    }

    @Published var shouldTryGameCenterLogin: Bool {
        didSet {
            UserDefaults.standard.set(shouldTryGameCenterLogin, forKey: "shouldTryGameCenterLogin")
        }
    }

    @Published var lastAlertId: Int {
        didSet {
            UserDefaults.standard.set(lastAlertId, forKey: "lastAlertId")
        }
    }

    @Published var loopBackInsideUncompletedWord: Bool {
        didSet {
            UserDefaults.standard.set(loopBackInsideUncompletedWord, forKey: "loopBackInsideUncompletedWord")
        }
    }

    @Published var clueSize: Int {
        didSet {
            UserDefaults.standard.set(clueSize, forKey: "clueSize")
        }
    }

    @Published var lastRefreshTime: Double {
        didSet {
            UserDefaults.standard.set(lastRefreshTime, forKey: "lastRefreshTime")
        }
    }

    @Published var useEmailAddressKeyboard: Bool {
        didSet {
            UserDefaults.standard.set(useEmailAddressKeyboard, forKey: "useEmailAddressKeyboard")
        }
    }

    @Published var clueCyclePlacement: Int {
        didSet {
            UserDefaults.standard.set(clueCyclePlacement, forKey: "clueCyclePlacement")
        }
    }

    @Published var zoomMagnificationLevel: Float {
        didSet {
            UserDefaults.standard.set(zoomMagnificationLevel, forKey: "zoomMagnificationLevel")
        }
    }

    @Published var showHelpIndicators: Bool {
        didSet {
            UserDefaults.standard.set(showHelpIndicators, forKey: "showHelpIndicators")
        }
    }

    @Published var tapClueTitleBehavior: Int {
        didSet {
            UserDefaults.standard.set(tapClueTitleBehavior, forKey: "tapClueTitleBehavior")
        }
    }

    @Published var pictureInPictureMode: Bool {
        didSet {
            UserDefaults.standard.set(pictureInPictureMode, forKey: "pictureInPictureMode")
        }
    }

    @Published var actionButtonsInToolbar: Bool {
        didSet {
            UserDefaults.standard.set(actionButtonsInToolbar, forKey: "actionButtonsInToolbar")
        }
    }

    @Published var speakClueButton: Bool {
        didSet {
            UserDefaults.standard.set(speakClueButton, forKey: "speakClueButton")
        }
    }

    @Published var resizePuzzleToFit: Bool {
        didSet {
            UserDefaults.standard.set(resizePuzzleToFit, forKey: "resizePuzzleToFit")
        }
    }

    @Published var user: User?
    @Published var useLocalMode: Bool

    init() {
        let useLocalMode = DevOverridesUtils.getLocalMode()
        self.useLocalMode = useLocalMode
        self.user = useLocalMode ? nil : FirebaseUtils.getFirebaseUser()
        self.showSolved = UserDefaults.standard.object(forKey: "showSolved") as? Bool ?? true
        self.skipCompletedCells =
            UserDefaults.standard.object(forKey: "skipCompletedCells")
            as? Bool ?? true
        self.defaultErrorTracking = UserDefaults.standard.bool(forKey: "defaultErrorTracking")
        self.daysToWaitBeforeDeleting =
            UserDefaults.standard.object(
                forKey: "daysToWaitBeforeDeleting") as? String ?? "14"
        self.subscriptions =
            UserDefaults.standard.object(forKey: "subscriptions")
            as? [String] ?? Constants.allSubscriptions
        self.showTimer = UserDefaults.standard.object(forKey: "showTimer") as? Bool ?? true
        self.spaceTogglesDirection = UserDefaults.standard.bool(forKey: "spaceTogglesDirection")
        self.enableHapticFeedback = UserDefaults.standard.bool(forKey: "enableHapticFeedback")
        self.shouldTryGameCenterLogin = UserDefaults.standard.bool(forKey: "shouldTryGameCenterLogin")
        self.lastAlertId = UserDefaults.standard.integer(forKey: "lastAlertId")
        self.loopBackInsideUncompletedWord = UserDefaults.standard.bool(
            forKey: "loopBackInsideUncompletedWord")
        self.lastRefreshTime = UserDefaults.standard.double(forKey: "lastRefreshTime")
        self.clueSize = UserDefaults.standard.object(forKey: "clueSize") as? Int ?? 14
        self.useEmailAddressKeyboard = UserDefaults.standard.bool(forKey: "useEmailAddressKeyboard")
        self.clueCyclePlacement = UserDefaults.standard.integer(forKey: "clueCyclePlacement")
        self.zoomMagnificationLevel =
            UserDefaults.standard.object(forKey: "zoomMagnificationLevel")
            as? Float ?? 2.0
        self.showHelpIndicators =
            UserDefaults.standard.object(forKey: "showHelpIndicators")
            as? Bool ?? true
        self.tapClueTitleBehavior = UserDefaults.standard.integer(forKey: "tapClueTitleBehavior")
        self.pictureInPictureMode = UserDefaults.standard.bool(forKey: "pictureInPictureMode")
        self.actionButtonsInToolbar = UserDefaults.standard.bool(forKey: "actionButtonsInToolbar")
        self.speakClueButton = UserDefaults.standard.bool(forKey: "speakClueButton")
        self.resizePuzzleToFit = UserDefaults.standard.bool(forKey: "resizePuzzleToFit")
    }
}
