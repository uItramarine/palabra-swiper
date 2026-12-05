# Palabra

Palabra is an offline Spanish–Ukrainian flashcard app for iPhone, built with SwiftUI.

## Run

Open `Palabra.xcodeproj` in Xcode, select an iPhone simulator running iOS 16 or later, and press **⌘R**.

## Practice

Choose a round size and a starting language. Swipe right for a word you know or left to review it later. Each card appears once in the round.

In review, each missed card shows its translation and a Ukrainian pronunciation guide for the Spanish word. When a plural is available, use the switch to see it on the same card. Hold a question mark for help with stress or plural formation. Swipe right to continue or left to revisit the previous card. At the end, choose **Повторити** to practise only the words missed on the last attempt.

## Vocabulary

Edit `Words.swift` to add cards. Each entry has a lesson number and an optional plural form. Each form includes the Spanish expression, Ukrainian translation, and pronunciation guide. The guide approximates Latin American Spanish and marks the stressed vowel.

## Tests

Select an iPhone simulator in the Palabra scheme and press **⌘U** to run the round and appearance tests.

## Lint

Run `xcrun swift-format lint --strict *.swift Tests/*.swift` from the project directory.
