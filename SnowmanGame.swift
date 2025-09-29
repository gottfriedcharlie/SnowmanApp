//
//  SnowmanGame.swift
//  common snowman program
//
//  Created by clare morriss on 9/28/25.
//

import SwiftUI

// This is our main game screen
struct SnowmanGame: View {
    // These are our game variables - Swift will watch them and update the screen when they change
    @State private var currentWord = ""           // The word to guess
    @State private var guessedLetters: [String] = []  // Letters we've guessed
    @State private var wrongGuesses: [String] = []    // Wrong letters
    @State private var rightGuesses: [String] = []    // Correct letters
    @State private var userInput = ""             // What the user types
    @State private var message = ""               // Message to show user
    @State private var gameStarted = false        // Has the game started?
    @State private var gameWon = false           // Did we win?
    @State private var gameLost = false          // Did we lose?
    
    let words: [String] = {
        if let fileURL = Bundle.main.url(forResource: "dictionary", withExtension: "txt") {
            do {
                let fileContents = try String(contentsOf: fileURL, encoding: .utf8)
                return fileContents.components(separatedBy: .newlines).filter { !$0.isEmpty }
            } catch {
                print("Error loading dictionary.txt: \(error)")
            }
        }
        // Fallback if file can't be loaded
        return ["swift", "apple", "phone", "computer", "game", "snow", "winter", "fun", "code", "easy"]
    }()

    var body: some View {
        VStack(spacing: 20) {
            // Title
            Text("❄️ Snowman Game ❄️")
                .font(.largeTitle)
                .bold()
            
            if !gameStarted {
                // Start screen
                startScreen
            } else {
                // Game screen
                gameScreen
            }
        }
        .padding()
    }
        // Start screen - shows before game begins
        var startScreen: some View {
            VStack(spacing: 30) {
                Text("Welcome to Snowman!")
                    .font(.title2)
                
                Text("Guess letters to find the hidden word.\nYou have 6 wrong guesses before the snowman is built!")
                    .multilineTextAlignment(.center)
                
                Button("Start Game") {
                    startNewGame()
                }
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
        }
        
        // Main game screen
        var gameScreen: some View {
            VStack(spacing: 20) {
                // Show the word with blanks
                showWordWithBlanks()
                
                // Show the snowman
                showSnowman()
                
                // Show our guesses
                showGuesses()
                
                // Input area (only show if game is still going)
                if !gameWon && !gameLost {
                    inputArea()
                }
                
                // Show win/lose message
                if gameWon || gameLost {
                    gameEndMessage()
                }
                
                // New game button
                Button("New Game") {
                    startNewGame()
                }
                .padding()
                .background(Color.green)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
        }
        
        // Shows the word with blanks for unguessed letters
        func showWordWithBlanks() -> some View {
            HStack {
                ForEach(Array(currentWord), id: \.self) { letter in
                    let letterString = String(letter)
                    if rightGuesses.contains(letterString) {
                        Text(letterString.uppercased())
                            .font(.title)
                            .bold()
                    } else {
                        Text("_")
                            .font(.title)
                            .bold()
                    }
                }
            }
            .padding()
        }
        
        // Shows the snowman being built
        func showSnowman() -> some View {
            VStack {
                Text("Snowman Progress")
                    .font(.headline)
                
                VStack {
                    // Show snowman parts in correct order: bottom, middle, top, hat, arm1, arm2
                    if wrongGuesses.count >= 4 { Text("🎩") } // 4th: Hat
                    if wrongGuesses.count >= 3 { Text("⛄") } // 3rd: Top circle (head)
                    HStack {
                        if wrongGuesses.count >= 5 { Text("🪵   ") } // 5th: Left arm
                        if wrongGuesses.count >= 6 { Text("🪵") } // 6th: Right arm
                    }
                    if wrongGuesses.count >= 2 { Text("⚪") } // 2nd: Middle circle
                    if wrongGuesses.count >= 1 { Text("⚪") } // 1st: Bottom circle
                }
                .font(.largeTitle)
                .frame(height: 200)
                
                Text("Wrong guesses: \(wrongGuesses.count)/6")
            }
            .padding()
            .background(Color.blue.opacity(0.1))
            .cornerRadius(10)
        }
        
        // Shows what we've guessed
        func showGuesses() -> some View {
            VStack {
                if !rightGuesses.isEmpty {
                    Text("✅ Correct: \(rightGuesses.joined(separator: ", "))")
                        .foregroundColor(.green)
                }
                
                if !wrongGuesses.isEmpty {
                    Text("❌ Wrong: \(wrongGuesses.joined(separator: ", "))")
                        .foregroundColor(.red)
                }
            }
        }
        
        // Where user types their guess
        func inputArea() -> some View {
            VStack {
                Text("Enter a letter:")
                    .font(.headline)
                
                HStack {
                    TextField("Type letter here", text: $userInput)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(width: 100)
                    
                    Button("Guess") {
                        makeGuess()
                    }
                    .padding()
                    .background(Color.orange)
                    .foregroundColor(.white)
                    .cornerRadius(5)
                }
                
                if !message.isEmpty {
                    Text(message)
                        .foregroundColor(.blue)
                }
            }
        }
        
        // Win/lose message
        func gameEndMessage() -> some View {
            VStack {
                if gameWon {
                    Text("🎉 YOU WON! 🎉")
                        .font(.title)
                        .foregroundColor(.green)
                    Text("You saved the snowman!")
                } else if gameLost {
                    Text("GAME OVER")
                        .font(.title)
                        .foregroundColor(.red)
                    Text("The word was: \(currentWord.uppercased())")
                }
            }
        }
        
        // Start a new game
        func startNewGame() {
            // Pick a random word
            currentWord = words.randomElement() ?? "swift"
            
            // Reset everything
            guessedLetters = []
            wrongGuesses = []
            rightGuesses = []
            userInput = ""
            message = ""
            gameStarted = true
            gameWon = false
            gameLost = false
        }
        
        // Handle the user's guess
        func makeGuess() {
            // Get the letter they typed (make it lowercase)
            let guess = userInput.lowercased().trimmingCharacters(in: .whitespaces)
            
            // Clear the input box
            userInput = ""
            
            // Check if it's a valid guess
            if guess.isEmpty {
                message = "Please type a letter!"
                return
            }
            
            if guess.count > 1 {
                message = "Please type only ONE letter!"
                return
            }
            
            // Check if they already guessed this letter
            if guessedLetters.contains(guess) {
                message = "You already guessed '\(guess)'!"
                return
            }
            
            // Add to our list of guesses
            guessedLetters.append(guess)
            
            // Check if the letter is in the word
            if currentWord.contains(guess) {
                // Correct guess!
                rightGuesses.append(guess)
                message = "Good job! '\(guess)' is in the word!"
                
                // Check if they won (guessed all letters)
                checkIfWon()
            } else {
                // Wrong guess!
                wrongGuesses.append(guess)
                message = "Sorry, '\(guess)' is not in the word."
                
                // Check if they lost (6 wrong guesses)
                if wrongGuesses.count >= 6 {
                    gameLost = true
                    message = "Game over! The snowman is complete!"
                }
            }
        }
        
        // Check if the player won
        func checkIfWon() {
            // Go through each letter in the word
            for letter in currentWord {
                let letterString = String(letter)
                // If we haven't guessed this letter yet, game isn't won
                if !rightGuesses.contains(letterString) {
                    return
                }
            }
            // If we get here, we guessed all letters!
            gameWon = true
            message = "Congratulations! You won!"
        }
    }
    
    // This is required for SwiftUI
    struct SnowmanGame_Previews: PreviewProvider {
        static var previews: some View {
            SnowmanGame()
    }
}

// hi guys
