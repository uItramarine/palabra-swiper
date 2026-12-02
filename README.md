# Palabra

Palabra is an offline Spanish–Ukrainian flashcard app for iPhone, built with SwiftUI.

## Run

Open `Palabra.xcodeproj` in Xcode, select an iPhone simulator running iOS 16 or later, and press **⌘R**.

## Practice

Choose a round size and a starting language. Swipe right for a word you know or left to review it later. Each card appears once in the round.

In review, each missed card shows its translation and a Ukrainian pronunciation guide for the Spanish word. Swipe right to continue or left to revisit the previous card.

## Vocabulary

Edit `Words.swift` to add cards. Each entry contains the Spanish expression, Ukrainian translation, pronunciation guide, and lesson number. The guide approximates Latin American Spanish and marks the stressed vowel.

## Lint

Run `xcrun swift-format lint --strict *.swift` from the project directory.
